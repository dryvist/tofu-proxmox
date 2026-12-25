# The per-guest ceiling of the node headroom law: a node that declares
# `guest_max` accepts no guest above that many cores or MiB. A node that
# declares nothing is not judged. Sanitized sizes: node-a is 16 cores / 32 GiB,
# so its ceiling (half the node) is 8 cores / 16 GiB.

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
  containers = {
    small = { vm_id = 101, group = "proxmox", node_name = "node-a", vlan = "data", cpu_cores = 4, memory_dedicated = 8192 }
  }
  vms = {}
}

run "guest_over_half_the_cores_fails" {
  command = plan
  plan_options { target = [terraform_data.node_headroom_guard] }
  variables {
    containers = {
      wide = { vm_id = 102, group = "proxmox", node_name = "node-a", vlan = "data", cpu_cores = 12, memory_dedicated = 4096 }
    }
  }
  expect_failures = [terraform_data.node_headroom_guard]
}

run "guest_over_half_the_ram_fails" {
  command = plan
  plan_options { target = [terraform_data.node_headroom_guard] }
  variables {
    vms = {
      big = { vm_id = 103, group = "proxmox", node_name = "node-a", vlan = "data", cpu_cores = 4, memory_dedicated = 20480 }
    }
  }
  expect_failures = [terraform_data.node_headroom_guard]
}

# A VM keyed "splunk" is judged beside the standalone Splunk guest, not replaced by it.
run "vm_named_splunk_is_still_judged" {
  command = plan
  plan_options { target = [terraform_data.node_headroom_guard] }
  variables {
    vms = {
      splunk = { vm_id = 104, group = "proxmox", node_name = "node-a", vlan = "data", cpu_cores = 4, memory_dedicated = 20480 }
    }
  }
  expect_failures = [terraform_data.node_headroom_guard]
}

# The ceiling is the guest's CPU cap, not its core count.
run "cpu_limit_below_the_ceiling_passes" {
  command = plan
  plan_options { target = [terraform_data.node_headroom_guard] }
  variables {
    containers = {
      wide = { vm_id = 102, group = "proxmox", node_name = "node-a", vlan = "data", cpu_cores = 12, cpu_limit = 8, memory_dedicated = 4096 }
    }
  }
  assert {
    condition     = length(local.headroom_oversized_guests) == 0
    error_message = "A guest whose cpu_limit is within half the node's cores must pass."
  }
}

run "guest_at_exactly_half_passes" {
  command = plan
  plan_options { target = [terraform_data.node_headroom_guard] }
  variables {
    containers = {
      half = { vm_id = 102, group = "proxmox", node_name = "node-a", vlan = "data", cpu_cores = 8, memory_dedicated = 16384 }
    }
  }
  assert {
    condition     = length(local.headroom_oversized_guests) == 0
    error_message = "Exactly half of the node is allowed."
  }
}

run "undeclared_node_is_not_judged" {
  command = plan
  plan_options { target = [terraform_data.node_headroom_guard] }
  variables {
    containers = {
      huge = { vm_id = 107, group = "proxmox", node_name = "node-c", vlan = "data", cpu_cores = 32, memory_dedicated = 65536 }
    }
  }
  assert {
    condition     = length(local.headroom_oversized_guests) == 0
    error_message = "A node without guest_max must stay unchecked."
  }
}

run "fractional_ceiling_is_rejected" {
  command = plan
  plan_options { target = [terraform_data.node_headroom_guard] }
  variables {
    nodes = { node-a = { role = "compute", guest_max = { cpu_cores = 8.5, memory_mb = 16384 } } }
  }
  expect_failures = [var.nodes]
}

run "tiny_ceiling_is_rejected" {
  command = plan
  plan_options { target = [terraform_data.node_headroom_guard] }
  variables {
    nodes = { node-a = { role = "compute", guest_max = { cpu_cores = 8, memory_mb = 64 } } }
  }
  expect_failures = [var.nodes]
}

run "critical_one_core_container_exceeds_one_core_headroom_floor" {
  command = plan
  plan_options { target = [terraform_data.node_headroom_guard] }
  variables {
    nodes = {
      node-a = { role = "compute", guest_max = { cpu_cores = 1, memory_mb = 16384 } }
      node-b = { role = "server", guest_max = { cpu_cores = 32, memory_mb = 65536 } }
      node-c = { role = "legacy" }
    }
    containers = {
      critical = {
        vm_id            = 108
        group            = "proxmox"
        node_name        = "node-a"
        vlan             = "data"
        cpu_cores        = 1
        cpu_profile      = "critical"
        memory_dedicated = 4096
      }
    }
  }

  expect_failures = [terraform_data.node_headroom_guard]
}
