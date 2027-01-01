# The scope changes only the guests whose resources this module creates.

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
mock_provider "vault" {}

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
      group             = "media"
      node_name         = "proxmox-1"
      vlan              = "apps"
      ha                = true
      ha_affinity_group = "media"
    }
    "media-b" = {
      vm_id             = 181
      group             = "media"
      node_name         = "proxmox-1"
      vlan              = "apps"
      ha                = true
      ha_affinity_group = "media"
    }
    "logging-a" = {
      vm_id             = 182
      group             = "observability"
      node_name         = "proxmox-1"
      vlan              = "apps"
      ha                = true
      ha_affinity_group = "logging"
    }
    "vikunja" = {
      vm_id     = 183
      group     = "productivity"
      node_name = "proxmox-1"
      vlan      = "apps"
      ha        = true
    }
    "node-tool" = {
      vm_id     = 184
      group     = "proxmox"
      node_name = "proxmox-1"
      vlan      = "apps"
    }
  }
  vms = {
    "apps-vm" = {
      vm_id     = 185
      group     = "productivity"
      node_name = "proxmox-1"
      vlan      = "apps"
    }
    "legacy-vm" = {
      vm_id     = 186
      group     = "proxmox"
      node_name = "proxmox-1"
      vlan      = "apps"
    }
  }
}

run "defaults_keep_all_fixture_guests_and_shared_resources" {
  command = plan

  assert {
    condition     = length(output.containers) == 5 && length(output.vms) == 2
    error_message = "Default scope must keep every guest, of every group."
  }

  assert {
    condition     = join(",", sort(keys(output.ansible_inventory.containers))) == "logging-a,media-a,media-b,node-tool,vikunja" && join(",", sort(keys(output.ansible_inventory.vms))) == "apps-vm,legacy-vm"
    error_message = "Default published inventory must retain every fixture container and VM."
  }

  assert {
    condition     = length(proxmox_download_file.debian_cloudimg) == 1
    error_message = "With manage_shared = true, the shared Debian cloud image download must exist."
  }

  assert {
    condition     = alltrue([for k, v in merge(var.containers, var.vms) : contains(merge(module.containers[0].container_details, module.vms.vm_details)[k].tags, "group-${v.group}")])
    error_message = "Every container and VM must carry the tag of its group."
  }
}

run "an_excluded_group_leaves_everything_else" {
  command = plan

  variables {
    excluded_guest_groups = ["productivity"]
  }

  override_data {
    target = data.vault_kv_secret_v2.inventory_part["productivity"]
    values = { data = { json = "{\"containers\":{\"vikunja\":{\"id\":183,\"node_name\":\"proxmox-1\",\"description\":\"\",\"tags\":[],\"pool_id\":null,\"mac_address\":null}},\"vms\":{\"apps-vm\":{\"id\":185,\"name\":\"apps-vm\",\"node_name\":\"proxmox-1\",\"description\":\"\",\"tags\":[],\"pool_id\":null,\"mac_address\":null,\"disks\":[]}},\"splunk_vms\":{}}" } }
  }

  assert {
    condition     = join(",", sort(keys(output.containers))) == "logging-a,media-a,media-b,node-tool" && join(",", keys(output.vms)) == "legacy-vm"
    error_message = "The exclusion must drop only the containers and VMs of the named group."
  }

  assert {
    condition     = length(proxmox_download_file.debian_cloudimg) == 1 && length(module.splunk_vm) == 1 && length(module.pools) == 1
    error_message = "Excluding a group must preserve shared infrastructure."
  }

  assert {
    condition     = !contains(keys(proxmox_haresource.containers), "vikunja") && contains(keys(local.container_ipv4), "vikunja") && contains(keys(local.vm_ipv4), "apps-vm")
    error_message = "An excluded group must leave the HA resources while full guest addressing remains available for references."
  }

  assert {
    condition     = one([for route in output.ansible_inventory.ingress : route.ip if route.name == "vikunja"]) == local.container_address["vikunja"]
    error_message = "Shared published ingress must retain the backend address of an excluded guest."
  }
}

run "a_scope_is_exclusive" {
  command = plan

  variables {
    guest_groups  = ["productivity"]
    manage_shared = false
  }

  assert {
    condition     = join(",", keys(output.containers)) == "vikunja" && join(",", keys(output.vms)) == "apps-vm" && keys(proxmox_haresource.containers) == ["vikunja"]
    error_message = "A scope must own only the containers, VMs and HA resources of its group."
  }

  assert {
    condition     = aws_s3_object.ansible_inventory == null && vault_kv_secret_v2.ansible_inventory == null
    error_message = "A scoped instance must not publish an inventory that holds only its own guests."
  }

  assert {
    condition     = length(proxmox_download_file.debian_cloudimg) == 0 && length(module.splunk_vm) == 0 && length(module.pools) == 0
    error_message = "A scope must leave shared infrastructure to its existing owner."
  }
}

run "empty_exclusion_keeps_every_guest" {
  command = plan

  variables {
    excluded_guest_groups = []
  }

  assert {
    condition     = length(output.containers) == 5 && length(output.vms) == 2
    error_message = "An empty exclusion list must not remove any guest."
  }
}

run "excluding_all_guests_keeps_shared_and_reference_maps" {
  command = plan

  variables {
    excluded_guest_groups = ["productivity"]
    containers = {
      "apps-only" = {
        vm_id     = 183
        group     = "productivity"
        node_name = "proxmox-1"
        vlan      = "apps"
      }
    }
    vms = {}
  }

  override_data {
    target = data.vault_kv_secret_v2.inventory_part["productivity"]
    values = { data = { json = "{\"containers\":{\"apps-only\":{\"id\":183,\"node_name\":\"proxmox-1\",\"description\":\"\",\"tags\":[],\"pool_id\":null,\"mac_address\":null}},\"vms\":{},\"splunk_vms\":{}}" } }
  }

  assert {
    condition     = length(module.containers) == 0 && length(output.containers) == 0 && length(output.vms) == 0 && length(module.splunk_vm) == 1 && contains(keys(local.container_ipv4), "apps-only")
    error_message = "Excluding every guest must leave empty guest outputs while preserving shared resources and reference maps."
  }
}

run "an_unknown_excluded_group_is_refused" {
  command = plan

  variables {
    excluded_guest_groups = ["bogus"]
  }

  expect_failures = [output.guest_groups]
}

run "exclusion_cannot_split_an_ha_group" {
  command = plan

  variables {
    excluded_guest_groups = ["productivity"]
    containers = {
      "apps-member" = {
        vm_id             = 183
        group             = "productivity"
        node_name         = "proxmox-1"
        vlan              = "apps"
        ha                = true
        ha_affinity_group = "shared"
      }
      "legacy-member" = {
        vm_id             = 184
        group             = "proxmox"
        node_name         = "proxmox-1"
        vlan              = "apps"
        ha                = true
        ha_affinity_group = "shared"
      }
    }
  }

  override_data {
    target = data.vault_kv_secret_v2.inventory_part["productivity"]
    values = { data = { json = "{\"containers\":{\"apps-member\":{\"id\":183,\"node_name\":\"proxmox-1\",\"description\":\"\",\"tags\":[],\"pool_id\":null,\"mac_address\":null}},\"vms\":{\"apps-vm\":{\"id\":185,\"name\":\"apps-vm\",\"node_name\":\"proxmox-1\",\"description\":\"\",\"tags\":[],\"pool_id\":null,\"mac_address\":null,\"disks\":[]}},\"splunk_vms\":{}}" } }
  }

  expect_failures = [output.guest_groups]
}

run "media_scope_creates_only_media_guests_and_ha" {
  command = plan

  variables {
    guest_groups  = ["media"]
    manage_shared = false
  }

  assert {
    condition     = join(",", sort(keys(module.containers[0].container_details))) == "media-a,media-b"
    error_message = "The media scope must create only media-a and media-b."
  }

  assert {
    condition     = length(proxmox_download_file.debian_cloudimg) == 0
    error_message = "A scoped run with manage_shared = false must not create the shared Debian cloud image download."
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

run "a_scope_uses_the_shared_ssh_trust_file" {
  command = plan

  variables {
    guest_groups                 = ["media"]
    manage_shared                = false
    ssh_ca_trust_rollout_enabled = true
  }

  assert {
    condition = (
      length(proxmox_virtual_environment_file.ssh_ca_trust_vendor_data) == 0 &&
      length(data.vault_generic_secret.ssh_ca_config) == 0 &&
      length(local.ssh_ca_vendor_data_file_ids) > 0 &&
      alltrue([for id in values(local.ssh_ca_vendor_data_file_ids) : id == "local:snippets/ssh-ca-trust-vendor-data.yml"])
    )
    error_message = "A scope must name the SSH trust file of the shared instance, and neither own one nor read the CA."
  }
}

run "an_unknown_group_is_refused" {
  command = plan

  variables {
    guest_groups = ["bogus"]
  }

  expect_failures = [output.guest_groups]
}

run "scope_without_guests_plans_cleanly" {
  command = plan

  variables {
    guest_groups  = ["agents"]
    manage_shared = false
  }

  assert {
    condition     = length(module.containers) == 0 && length(output.containers) == 0
    error_message = "A scope that selects no containers must create none and publish an empty container map."
  }
}

run "split_ha_group_fails" {
  command = plan

  variables {
    guest_groups  = ["media"]
    manage_shared = false
    containers = {
      "media-a" = {
        vm_id             = 180
        group             = "media"
        node_name         = "proxmox-1"
        vlan              = "apps"
        ha                = true
        ha_affinity_group = "shared"
      }
      "logging-a" = {
        vm_id             = 182
        group             = "observability"
        node_name         = "proxmox-1"
        vlan              = "apps"
        ha                = true
        ha_affinity_group = "shared"
      }
    }
  }

  expect_failures = [output.guest_groups]
}

run "the_splunk_vm_follows_its_group" {
  command = plan

  variables {
    guest_groups  = ["observability"]
    manage_shared = false
  }

  assert {
    condition     = length(module.splunk_vm) == 1 && join(",", keys(output.containers)) == "logging-a" && length(module.pools) == 0
    error_message = "The observability scope must own the Splunk VM and its containers, and no shared infrastructure."
  }
}

run "excluding_observability_releases_the_splunk_vm" {
  command = plan

  variables {
    excluded_guest_groups = ["observability"]
  }

  override_data {
    target = data.vault_kv_secret_v2.inventory_part["observability"]
    values = { data = { json = "{\"containers\":{\"logging-a\":{\"id\":182,\"node_name\":\"proxmox-1\",\"description\":\"\",\"tags\":[],\"pool_id\":null,\"mac_address\":null}},\"vms\":{},\"splunk_vms\":{\"splunk\":{\"vm_id\":200,\"name\":\"splunk-vm\",\"ip_address\":\"192.168.40.200\",\"disks\":[]}}}" } }
  }

  assert {
    condition     = length(module.splunk_vm) == 0 && length(module.pools) == 1 && !contains(keys(output.containers), "logging-a")
    error_message = "Excluding observability must release the Splunk VM and keep shared infrastructure."
  }
}
