# Tier ownership changes only the guests whose resources this module creates.
# The fixture explicitly labels every guest so the null and media filters have
# a stable, reviewable membership contract.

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
  proxmox_ssh_private_key = "-----BEGIN OPENSSH PRIVATE KEY-----\ntest\n-----END OPENSSH PRIVATE KEY-----"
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
  }
}

run "defaults_keep_all_fixture_guests_and_shared_resources" {
  command = plan

  assert {
    condition     = length(module.containers[0].container_details) == 3
    error_message = "With guests_tiers = null, all three fixture containers must be created."
  }

  assert {
    condition     = length(proxmox_download_file.debian_cloudimg) == 1
    error_message = "With manage_shared = true, the shared Debian cloud image download must exist."
  }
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

run "scoped_tier_unit_needs_its_own_inventory_key" {
  command = plan

  variables {
    guests_tiers  = ["media"]
    manage_shared = false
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

run "scoped_shared_instance_keeps_the_base_inventory_key" {
  command = plan

  variables {
    guests_tiers = ["media"]
  }

  assert {
    condition     = join(",", sort(keys(module.containers[0].container_details))) == "media-a,media-b"
    error_message = "The shared instance scoped to media should create only the media guests."
  }
}
