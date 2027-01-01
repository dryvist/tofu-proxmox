# The shared firewall can belong to an instance of its own.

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
    name        = "splunk-example"
    ip_address  = "192.0.2.200"
    mac_address = null
    tiered_disks = {
      fast = { datastore_id = "fast-example", interface = "virtio2", size = 1024, backup = true }
      bulk = { datastore_id = "bulk-example", interface = "virtio3", size = 2048, backup = false }
    }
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
  vm_ssh_public_key       = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAITestKeyData test@example.test"
  proxmox_user            = "root"
  proxmox_ssh_private_key = "-----BEGIN TEST SAMPLE-----\ntest\n-----END TEST SAMPLE-----"
  network_cidrs           = { for name, id in var.vlan_ids : name => "10.0.${id}.0/24" }
  domain                  = "example.test"
  nodes                   = { node-example = { role = "node-1" } }
  containers = {
    icons = { vm_id = 101, group = "productivity", node_name = "node-example", vlan = "apps", tags = ["icons"] }
  }
}

run "the_firewall_instance_owns_nothing_else" {
  command = plan

  variables {
    guest_groups    = []
    manage_shared   = false
    manage_firewall = true
  }

  assert {
    condition     = module.firewall.cluster_firewall_enabled != null
    error_message = "The firewall instance must own the cluster firewall."
  }

  assert {
    condition     = length(module.pools) == 0 && length(module.containers) == 0 && length(output.vms) == 0 && length(module.splunk_vm) == 0
    error_message = "The firewall instance must own no guest and no other shared resource."
  }
}

run "the_shared_instance_can_leave_the_firewall_out" {
  command = plan

  variables {
    manage_firewall = false
  }

  assert {
    condition     = module.firewall.cluster_firewall_enabled == null && length(module.pools) == 1
    error_message = "Only the shared firewall may leave the shared instance."
  }
}
