# Critical CPU weight is capped per node and separately by guest kind.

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
    name        = "splunk-aio"
    ip_address  = "192.0.2.200"
    mac_address = null
    tiered_disks = {
      fast = { datastore_id = "fast-splunk", interface = "virtio2", size = 1024, backup = true }
      bulk = { datastore_id = "bulk-splunk", interface = "virtio3", size = 2048, backup = false }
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
  vm_ssh_public_key       = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAITestKeyData test@test"
  proxmox_user            = "root"
  proxmox_ssh_private_key = "placeholder-not-a-key"
  network_cidrs           = { for name, id in var.vlan_ids : name => "192.168.${id}.0/24" }
  splunk_node_name        = "node-b"
  splunk_memory           = 4096
  nodes = {
    node-a = { role = "compute", guest_max = { cpu_cores = 8, memory_mb = 16384 } }
    node-b = { role = "server", guest_max = { cpu_cores = 32, memory_mb = 65536 } }
    node-c = { role = "legacy" }
  }
  containers = {}
  vms        = {}
}

run "critical_containers_at_forty_percent_plan" {
  command = plan
  plan_options { target = [terraform_data.cpu_profile_guard] }
  variables {
    containers = {
      critical = { vm_id = 101, group = "proxmox", node_name = "node-a", vlan = "data", cpu_profile = "critical" }
      standard = { vm_id = 102, group = "proxmox", node_name = "node-a", vlan = "data", cpu_units = 300 }
    }
  }

  assert {
    condition     = length(local.cpu_profile_violations) == 0
    error_message = "Critical containers at 40% of their node's CPU weight must pass the guard."
  }
}

run "critical_containers_at_sixty_percent_fail" {
  command = plan
  plan_options { target = [terraform_data.cpu_profile_guard] }
  variables {
    containers = {
      critical_a = { vm_id = 101, group = "proxmox", node_name = "node-a", vlan = "data", cpu_profile = "critical" }
      critical_b = { vm_id = 102, group = "proxmox", node_name = "node-a", vlan = "data", cpu_profile = "critical" }
      critical_c = { vm_id = 103, group = "proxmox", node_name = "node-a", vlan = "data", cpu_profile = "critical" }
      standard   = { vm_id = 104, group = "proxmox", node_name = "node-a", vlan = "data", cpu_units = 400 }
    }
  }
  expect_failures = [terraform_data.cpu_profile_guard]
}

run "critical_vms_at_fifty_percent_pass" {
  command = plan
  plan_options { target = [terraform_data.cpu_profile_guard] }
  variables {
    vms = {
      critical = { vm_id = 105, group = "proxmox", node_name = "node-a", vlan = "data", cpu_profile = "critical" }
      standard = { vm_id = 106, group = "proxmox", node_name = "node-a", vlan = "data", cpu_units = 200 }
    }
  }

  assert {
    condition     = length(local.cpu_profile_violations) == 0
    error_message = "Critical VMs at half of their node's CPU weight must pass the guard."
  }
}

run "critical_vms_above_fifty_percent_fail" {
  command = plan
  plan_options { target = [terraform_data.cpu_profile_guard] }
  variables {
    vms = {
      critical = { vm_id = 107, group = "proxmox", node_name = "node-a", vlan = "data", cpu_profile = "critical" }
      standard = { vm_id = 108, group = "proxmox", node_name = "node-a", vlan = "data", cpu_units = 100 }
    }
  }

  expect_failures = [terraform_data.cpu_profile_guard]
}
