# Tier ownership changes only the guests whose resources this module creates.
# The fixture covers explicit ownership and legacy guests without a tier.

mock_provider "proxmox" {
  mock_data "proxmox_virtual_environment_datastores" {
    defaults = {
      datastores = [
        { id = "local", type = "dir", content_types = ["iso", "vztmpl", "backup"] },
        { id = "local-zfs", type = "zfspool", content_types = ["images", "rootdir"] },
      ]
    }
  }
}
mock_provider "tls" {}
mock_provider "random" {}
mock_provider "aws" {}
mock_provider "null" {}

override_module {
  target = module.storage
  outputs = {
    cloud_init_file_id   = null
    datastores_available = {}
    storage_validated    = true
  }
}

override_module {
  target = module.splunk_vm
  outputs = {
    vm_id       = 200
    name        = "splunk-vm"
    ip_address  = "192.168.40.200"
    mac_address = "00:00:5E:00:53:C8"
    tiered_disks = {
      fast = { datastore_id = "fast-splunk", interface = "virtio2", size = 1024, backup = true }
      bulk = { datastore_id = "bulk-splunk", interface = "virtio3", size = 2048, backup = false }
    }
  }
}

override_module {
  target = module.firewall
  outputs = {
    cluster_firewall_enabled            = true
    vm_firewall_enabled                 = true
    container_firewall_enabled          = true
    pipeline_container_firewall_enabled = true
  }
}

override_module {
  target = module.acme_certificates
  outputs = {
    acme_accounts = {}
    dns_plugins   = {}
    certificates  = {}
  }
}

variables {
  vm_ssh_public_key       = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAITestKeyData test@test"
  proxmox_user            = "root"
  proxmox_ssh_private_key = "-----BEGIN TEST SAMPLE-----\ntest\n-----END TEST SAMPLE-----"
  network_cidrs           = { for name, id in var.vlan_ids : name => "192.168.${id}.0/24" }
  containers = {
    "media-a" = {
      vm_id             = 180
      node_name         = "proxmox-1"
      vlan              = "apps"
      tier              = "media"
      ha                = true
      ha_affinity_group = "media"
    }
    "media-b" = {
      vm_id             = 181
      node_name         = "proxmox-1"
      vlan              = "apps"
      tier              = "media"
      ha                = true
      ha_affinity_group = "media"
    }
    "logging-a" = {
      vm_id             = 182
      node_name         = "proxmox-1"
      vlan              = "apps"
      tier              = "logging"
      ha                = true
      ha_affinity_group = "logging"
    }
    "vikunja" = {
      vm_id     = 183
      node_name = "proxmox-1"
      vlan      = "apps"
      tier      = "apps"
      ha        = true
    }
    "unclassified" = {
      vm_id     = 184
      node_name = "proxmox-1"
      vlan      = "apps"
    }
    "hermes-legacy" = {
      vm_id     = 999998
      node_name = "example-node"
      vlan      = "ai"
      tier      = "ai"
      dhcp      = true
      tags      = ["hermes-agent"]
    }
    "hermes-hub" = {
      vm_id        = 999999
      node_name    = "example-node"
      vlan         = "ai"
      tier         = "hermes"
      dhcp         = true
      unprivileged = true
      tags         = ["hermes-agent"]
    }
  }
  vms = {
    "apps-vm" = {
      vm_id     = 185
      node_name = "proxmox-1"
      vlan      = "apps"
      tier      = "apps"
    }
    "legacy-vm" = {
      vm_id     = 186
      node_name = "proxmox-1"
      vlan      = "apps"
    }
  }
}

run "defaults_keep_all_fixture_guests_and_shared_resources" {
  command = plan

  assert {
    condition     = length(output.containers) == 7 && length(output.vms) == 2
    error_message = "Default scope must keep every guest, including apps and unclassified guests."
  }

  assert {
    condition     = join(",", sort(keys(output.ansible_inventory.containers))) == "hermes-hub,hermes-legacy,logging-a,media-a,media-b,unclassified,vikunja" && join(",", sort(keys(output.ansible_inventory.vms))) == "apps-vm,legacy-vm"
    error_message = "Default published inventory must retain every fixture container and VM, including unclassified guests."
  }

  assert {
    condition     = length(proxmox_download_file.debian_cloudimg) == 1
    error_message = "With manage_shared = true, the shared Debian cloud image download must exist."
  }
}

run "default_root_excludes_apps_and_hermes_and_keeps_shared" {
  command = plan

  variables {
    excluded_guests_tiers = ["apps", "hermes"]
    agents = {
      "hermes-hub" = {
        name           = "hermes-hub"
        display        = "Example Hermes"
        purpose        = "Example web page"
        webapp_enabled = true
      }
    }
  }

  assert {
    condition     = join(",", sort(keys(output.containers))) == "hermes-legacy,logging-a,media-a,media-b,unclassified" && join(",", keys(output.vms)) == "legacy-vm" && output.guest_tiers["hermes-legacy"] == "ai"
    error_message = "The default root must exclude apps and Hermes guests while retaining legacy guests."
  }

  assert {
    condition     = join(",", sort(keys(output.ansible_inventory.containers))) == "hermes-legacy,logging-a,media-a,media-b,unclassified" && join(",", keys(output.ansible_inventory.vms)) == "legacy-vm" && join(",", keys(output.ansible_inventory.splunk_vm)) == "splunk"
    error_message = "Default published inventory must exclude apps and Hermes guest records while preserving unclassified and shared guests."
  }

  assert {
    condition     = length(proxmox_download_file.debian_cloudimg) == 1 && length(module.splunk_vm) == 1 && length(module.pools) == 1
    error_message = "Excluding apps must preserve shared infrastructure."
  }

  assert {
    condition     = !contains(keys(proxmox_haresource.containers), "vikunja") && contains(keys(local.container_ipv4), "vikunja") && contains(keys(local.vm_ipv4), "apps-vm")
    error_message = "Apps ownership must be excluded from HA resources while full guest addressing remains available for references."
  }

  assert {
    condition     = one([for route in output.ansible_inventory.ingress : route.ip if route.name == "vikunja"]) == local.container_address["vikunja"]
    error_message = "Shared published ingress must retain the backend address of an apps-owned guest."
  }

  assert {
    condition = (
      sort(keys(output.ansible_inventory.hermes_agents)) == ["hermes-hub", "hermes-legacy"] &&
      one([for route in output.ansible_inventory.ingress : route if route.name == "hermes-hub"]).port == local.pipeline_constants.service_ports.hermes_webapp &&
      one([for route in output.ansible_inventory.ingress : route if route.name == "hermes-hub"]).sso == false
    )
    error_message = "The shared inventory must retain Hermes agent inventory and the Webapp route for an excluded Hermes guest."
  }
}

run "apps_scope_is_exclusive" {
  command = plan

  variables {
    guests_tiers  = ["apps"]
    inventory_key = "ansible_inventory/apps.json"
    manage_shared = false
  }

  assert {
    condition     = join(",", keys(output.containers)) == "vikunja" && join(",", keys(output.vms)) == "apps-vm" && keys(proxmox_haresource.containers) == ["vikunja"]
    error_message = "Apps scope must own only explicitly apps-assigned containers, VMs and HA resources."
  }

  assert {
    condition     = join(",", keys(output.ansible_inventory.containers)) == "vikunja" && join(",", keys(output.ansible_inventory.vms)) == "apps-vm" && length(output.ansible_inventory.splunk_vm) == 0 && aws_s3_object.ansible_inventory.key == "ansible_inventory/apps.json"
    error_message = "Apps published inventory must contain only apps-owned guest records and use its dedicated object key."
  }

  assert {
    condition     = length(proxmox_download_file.debian_cloudimg) == 0 && length(module.splunk_vm) == 0 && length(module.pools) == 0
    error_message = "Apps scope must leave shared infrastructure to its existing owner."
  }
}

run "hermes_scope_creates_only_hermes_guests_without_shared_resources" {
  command = plan

  variables {
    guests_tiers  = ["hermes"]
    inventory_key = "ansible_inventory/hermes.json"
    manage_shared = false
    agents = {
      "hermes-hub" = {
        name           = "hermes-hub"
        display        = "Example Hermes"
        purpose        = "Example web page"
        webapp_enabled = true
      }
    }
  }

  assert {
    condition = (
      keys(module.containers[0].container_details) == ["hermes-hub"] &&
      keys(output.containers) == ["hermes-hub"] &&
      length(output.vms) == 0 &&
      output.guest_tiers["hermes-hub"] == "hermes" &&
      output.guest_tiers["hermes-legacy"] == "ai"
    )
    error_message = "Hermes scope must create only the new Hermes guest and preserve the existing agent tier."
  }

  assert {
    condition = (
      keys(output.ansible_inventory.containers) == ["hermes-hub"] &&
      length(output.ansible_inventory.vms) == 0 &&
      aws_s3_object.ansible_inventory.key == "ansible_inventory/hermes.json"
    )
    error_message = "The Hermes inventory object must publish only its scoped guest records."
  }

  assert {
    condition = (
      length(proxmox_download_file.debian_cloudimg) == 0 &&
      length(module.splunk_vm) == 0 &&
      length(module.pools) == 0 &&
      length(module.storage) == 0
    )
    error_message = "The Hermes root must not create shared resources."
  }
}

run "empty_exclusion_keeps_every_guest" {
  command = plan

  variables {
    excluded_guests_tiers = []
  }

  assert {
    condition     = length(output.containers) == 7 && length(output.vms) == 2
    error_message = "An empty exclusion list must not remove any guest."
  }
}

run "excluding_all_guests_keeps_shared_and_reference_maps" {
  command = plan

  variables {
    excluded_guests_tiers = ["apps"]
    containers = {
      "apps-only" = {
        vm_id     = 183
        node_name = "proxmox-1"
        vlan      = "apps"
        tier      = "apps"
      }
    }
    vms = {}
  }

  assert {
    condition     = length(module.containers) == 0 && length(output.containers) == 0 && length(output.vms) == 0 && length(module.splunk_vm) == 1 && contains(keys(local.container_ipv4), "apps-only")
    error_message = "Excluding every guest must leave empty guest outputs while preserving shared resources and reference maps."
  }
}

run "invalid_excluded_tier_fails_validation" {
  command = plan

  variables {
    excluded_guests_tiers = ["bogus"]
  }

  expect_failures = [var.excluded_guests_tiers]
}

run "exclusion_cannot_split_an_ha_group" {
  command = plan

  variables {
    excluded_guests_tiers = ["apps"]
    containers = {
      "apps-member" = {
        vm_id             = 183
        node_name         = "proxmox-1"
        vlan              = "apps"
        tier              = "apps"
        ha                = true
        ha_affinity_group = "shared"
      }
      "legacy-member" = {
        vm_id             = 184
        node_name         = "proxmox-1"
        vlan              = "apps"
        ha                = true
        ha_affinity_group = "shared"
      }
    }
  }

  expect_failures = [output.guest_tiers]
}

run "media_scope_creates_only_media_guests_and_ha" {
  command = plan

  variables {
    guests_tiers  = ["media"]
    inventory_key = "ansible_inventory/media.json"
    manage_shared = false
  }

  assert {
    condition     = join(",", sort(keys(module.containers[0].container_details))) == "media-a,media-b"
    error_message = "The media tier must create only media-a and media-b."
  }

  assert {
    condition     = length(proxmox_download_file.debian_cloudimg) == 0
    error_message = "A tier run with manage_shared = false must not create the shared Debian cloud image download."
  }

  assert {
    condition     = join(",", sort(keys(proxmox_haresource.containers))) == "media-a,media-b"
    error_message = "HA resources must be limited to in-scope media containers."
  }

  assert {
    condition     = keys(proxmox_harule.container_anti_affinity) == ["media"]
    error_message = "Only the in-scope media HA affinity group must produce a rule."
  }
}

run "invalid_tier_fails_validation" {
  command = plan

  variables {
    guests_tiers = ["bogus"]
  }

  expect_failures = [var.guests_tiers]
}

run "scope_without_guests_plans_cleanly" {
  command = plan

  variables {
    guests_tiers  = ["ai"]
    inventory_key = "ansible_inventory/ai.json"
    manage_shared = false
  }

  assert {
    condition     = length(module.containers) == 0 && length(output.containers) == 0
    error_message = "A scope that selects no containers must create none and publish an empty container map."
  }
}

run "scoped_instance_needs_its_own_inventory_key" {
  command = plan

  variables {
    guests_tiers = ["media"]
  }

  expect_failures = [output.guest_tiers]
}

run "split_ha_group_fails" {
  command = plan

  variables {
    guests_tiers  = ["media"]
    inventory_key = "ansible_inventory/media.json"
    manage_shared = false
    containers = {
      "media-a" = {
        vm_id             = 180
        node_name         = "proxmox-1"
        vlan              = "apps"
        tier              = "media"
        ha                = true
        ha_affinity_group = "shared"
      }
      "logging-a" = {
        vm_id             = 182
        node_name         = "proxmox-1"
        vlan              = "apps"
        tier              = "logging"
        ha                = true
        ha_affinity_group = "shared"
      }
    }
  }

  expect_failures = [output.guest_tiers]
}
