# One inventory for guests of several instances (inventory_parts.tf).
#
# The files in fixtures/ are the yardstick: a scoped instance must write exactly
# them, and the publishing instance is fed exactly them.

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
    disks       = [{ datastore = "fast-splunk", path = "vm-200-disk-1", interface = "virtio2" }]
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

run "one_instance_publishes_every_guest" {
  command = apply

  override_module {
    target = module.containers
    outputs = {
      container_details = {
        "media-a" = {
          id          = 180
          node_name   = "proxmox-1"
          description = ""
          tags        = ["group-media"]
          pool_id     = null
          mac_address = "00:00:5e:00:53:50"
        }
        "media-b" = {
          id          = 181
          node_name   = "proxmox-1"
          description = ""
          tags        = ["group-media"]
          pool_id     = null
          mac_address = "00:00:5e:00:53:51"
        }
        "logging-a" = {
          id          = 182
          node_name   = "proxmox-1"
          description = ""
          tags        = ["group-observability"]
          pool_id     = null
          mac_address = "00:00:5e:00:53:52"
        }
        vikunja = {
          id          = 183
          node_name   = "proxmox-1"
          description = ""
          tags        = ["group-productivity"]
          pool_id     = null
          mac_address = "00:00:5e:00:53:53"
        }
        "node-tool" = {
          id          = 184
          node_name   = "proxmox-1"
          description = ""
          tags        = ["group-proxmox"]
          pool_id     = null
          mac_address = "00:00:5e:00:53:54"
        }
      }
      container_network_interfaces = {}
    }
  }

  override_module {
    target = module.vms
    outputs = {
      vm_details = {
        "apps-vm" = {
          id          = 185
          name        = "apps-vm"
          node_name   = "proxmox-1"
          description = ""
          tags        = ["docker", "group-productivity"]
          pool_id     = null
          mac_address = "00:00:5e:00:53:55"
          disks       = [{ datastore = "local-lvm", path = "vm-185-disk-1", interface = "scsi0" }]
        }
        "legacy-vm" = {
          id          = 186
          name        = "legacy-vm"
          node_name   = "proxmox-1"
          description = ""
          tags        = ["docker", "group-proxmox"]
          pool_id     = null
          mac_address = "00:00:5e:00:53:56"
          disks       = [{ datastore = "local-lvm", path = "vm-186-disk-1", interface = "scsi0" }]
        }
      }
    }
  }

  assert {
    condition     = length(vault_kv_secret_v2.inventory_part) == 0 && length(output.inventory_parts) == 0
    error_message = "An instance that owns every group must neither write nor read a part."
  }
}

run "the_productivity_instance_writes_its_part" {
  command = plan

  variables {
    guest_groups  = ["productivity"]
    manage_shared = false
  }

  override_module {
    target = module.containers
    outputs = {
      container_details = {
        vikunja = {
          id          = 183
          node_name   = "proxmox-1"
          description = ""
          tags        = ["group-productivity"]
          pool_id     = null
          mac_address = "00:00:5e:00:53:53"
        }
      }
      container_network_interfaces = {}
    }
  }

  override_module {
    target = module.vms
    outputs = {
      vm_details = {
        "apps-vm" = {
          id          = 185
          name        = "apps-vm"
          node_name   = "proxmox-1"
          description = ""
          tags        = ["docker", "group-productivity"]
          pool_id     = null
          mac_address = "00:00:5e:00:53:55"
          disks       = [{ datastore = "local-lvm", path = "vm-185-disk-1", interface = "scsi0" }]
        }
      }
    }
  }

  assert {
    condition     = keys(vault_kv_secret_v2.inventory_part) == ["productivity"] && vault_kv_secret_v2.inventory_part["productivity"].name == "${var.inventory_kv_name}/productivity"
    error_message = "A scoped instance must write one part, under the name of its group."
  }

  assert {
    condition     = jsonencode(jsondecode(jsondecode(vault_kv_secret_v2.inventory_part["productivity"].data_json).json)) == jsonencode(jsondecode(file("tests/fixtures/inventory-part-productivity.json")))
    error_message = "The part must hold exactly the live facts of the group's guests."
  }
}

run "the_observability_instance_writes_its_part" {
  command = plan

  variables {
    guest_groups  = ["observability"]
    manage_shared = false
  }

  override_module {
    target = module.containers
    outputs = {
      container_details = {
        "logging-a" = {
          id          = 182
          node_name   = "proxmox-1"
          description = ""
          tags        = ["group-observability"]
          pool_id     = null
          mac_address = "00:00:5e:00:53:52"
        }
      }
      container_network_interfaces = {}
    }
  }

  override_module {
    target = module.vms
    outputs = {
      vm_details = {}
    }
  }

  assert {
    condition     = keys(vault_kv_secret_v2.inventory_part) == ["observability"] && vault_kv_secret_v2.inventory_part["observability"].name == "${var.inventory_kv_name}/observability"
    error_message = "A scoped instance must write one part, under the name of its group."
  }

  assert {
    condition     = jsonencode(jsondecode(jsondecode(vault_kv_secret_v2.inventory_part["observability"].data_json).json)) == jsonencode(jsondecode(file("tests/fixtures/inventory-part-observability.json")))
    error_message = "The part must hold exactly the live facts of the group's guests."
  }
}

run "the_parts_complete_the_inventory" {
  command = apply

  variables {
    excluded_guest_groups = ["observability", "productivity"]
    whole_inventory       = run.one_instance_publishes_every_guest.ansible_inventory
  }

  override_module {
    target = module.containers
    outputs = {
      container_details = {
        "media-a" = {
          id          = 180
          node_name   = "proxmox-1"
          description = ""
          tags        = ["group-media"]
          pool_id     = null
          mac_address = "00:00:5e:00:53:50"
        }
        "media-b" = {
          id          = 181
          node_name   = "proxmox-1"
          description = ""
          tags        = ["group-media"]
          pool_id     = null
          mac_address = "00:00:5e:00:53:51"
        }
        "node-tool" = {
          id          = 184
          node_name   = "proxmox-1"
          description = ""
          tags        = ["group-proxmox"]
          pool_id     = null
          mac_address = "00:00:5e:00:53:54"
        }
      }
      container_network_interfaces = {}
    }
  }

  override_module {
    target = module.vms
    outputs = {
      vm_details = {
        "legacy-vm" = {
          id          = 186
          name        = "legacy-vm"
          node_name   = "proxmox-1"
          description = ""
          tags        = ["docker", "group-proxmox"]
          pool_id     = null
          mac_address = "00:00:5e:00:53:56"
          disks       = [{ datastore = "local-lvm", path = "vm-186-disk-1", interface = "scsi0" }]
        }
      }
    }
  }

  override_data {
    target = data.vault_kv_secret_v2.inventory_part["observability"]
    values = {
      created_time = "2026-01-02T03:04:05Z"
      data         = { json = "{\"containers\":{\"logging-a\":{\"description\":\"\",\"id\":182,\"mac_address\":\"00:00:5e:00:53:52\",\"node_name\":\"proxmox-1\",\"pool_id\":null,\"tags\":[\"group-observability\"]}},\"splunk_vms\":{\"splunk\":{\"disks\":[{\"datastore\":\"fast-splunk\",\"interface\":\"virtio2\",\"path\":\"vm-200-disk-1\"}],\"ip_address\":\"192.168.40.200\",\"name\":\"splunk-vm\",\"vm_id\":200}},\"vms\":{}}" }
    }
  }

  override_data {
    target = data.vault_kv_secret_v2.inventory_part["productivity"]
    values = {
      created_time = "2026-01-02T03:04:05Z"
      data         = { json = "{\"containers\":{\"vikunja\":{\"description\":\"\",\"id\":183,\"mac_address\":\"00:00:5e:00:53:53\",\"node_name\":\"proxmox-1\",\"pool_id\":null,\"tags\":[\"group-productivity\"]}},\"splunk_vms\":{},\"vms\":{\"apps-vm\":{\"description\":\"\",\"disks\":[{\"datastore\":\"local-lvm\",\"interface\":\"scsi0\",\"path\":\"vm-185-disk-1\"}],\"id\":185,\"mac_address\":\"00:00:5e:00:53:55\",\"name\":\"apps-vm\",\"node_name\":\"proxmox-1\",\"pool_id\":null,\"tags\":[\"docker\",\"group-productivity\"]}}}" }
    }
  }

  assert {
    condition = alltrue([
      for group, part in data.vault_kv_secret_v2.inventory_part :
      jsonencode(jsondecode(part.data["json"])) == jsonencode(jsondecode(file("tests/fixtures/inventory-part-${group}.json")))
    ])
    error_message = "This run must read exactly the parts that the scoped instances write."
  }

  assert {
    condition     = join(",", sort(keys(output.containers))) == "media-a,media-b,node-tool" && length(module.splunk_vm) == 0
    error_message = "The publishing instance must not own the guests whose parts it reads."
  }

  assert {
    condition = keys(output.ansible_inventory) == keys(var.whole_inventory) && alltrue([
      for field, value in var.whole_inventory :
      jsonencode(output.ansible_inventory[field]) == jsonencode(value)
    ])
    error_message = format("The inventory must equal the one a single instance publishes. Fields that differ: %s.", join(", ", [
      for field, value in var.whole_inventory : field
      if jsonencode(try(output.ansible_inventory[field], null)) != jsonencode(value)
    ]))
  }

  assert {
    condition     = output.inventory_parts == { observability = "2026-01-02T03:04:05Z", productivity = "2026-01-02T03:04:05Z" }
    error_message = "The age of every part must be visible."
  }
}

# The mocked read returns no document, as for a part nobody has written.
run "a_missing_part_stops_the_plan" {
  command = plan

  variables {
    excluded_guest_groups = ["productivity"]
  }

  expect_failures = [data.vault_kv_secret_v2.inventory_part]
}

run "a_part_without_one_of_its_guests_stops_the_plan" {
  command = plan

  variables {
    excluded_guest_groups = ["productivity"]
  }

  override_data {
    target = data.vault_kv_secret_v2.inventory_part["productivity"]
    values = {
      data = { json = "{\"containers\":{},\"vms\":{\"apps-vm\":{}},\"splunk_vms\":{}}" }
    }
  }

  expect_failures = [data.vault_kv_secret_v2.inventory_part]
}
