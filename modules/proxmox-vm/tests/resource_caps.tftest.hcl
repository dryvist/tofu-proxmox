# Every VM is capped: an unset cap takes the module default on the CPU, every
# disk and every NIC; an explicit cap reaches the resource; a value that would
# remove a cap is rejected.
#
# Assertions read the attribute ON THE RESOURCE, not the variable: a test against
# `var.vms[...]` would still pass with the wiring removed from main.tf.

mock_provider "proxmox" {}

variables {
  domain                  = "example.test"
  environment             = "test"
  default_datastore       = "local-zfs"
  proxmox_user            = "root"
  proxmox_ssh_private_key = "not-a-real-key"

  vms = {
    plain = {
      vm_id     = 771
      name      = "plain"
      node_name = "proxmox-1"
      cpu_cores = 4
      additional_disks = [
        { datastore_id = "local-zfs", interface = "scsi1", size = 10 },
      ]
      user_account = { username = "test", password = "test", keys = [] }
    }
    tuned = {
      vm_id              = 772
      name               = "tuned"
      node_name          = "proxmox-1"
      cpu_cores          = 4
      cpu_limit          = 2
      cpu_units          = 800
      network_rate_limit = 20
      disk_iops          = 3000
      disk_mbps          = 80
      user_account       = { username = "test", password = "test", keys = [] }
    }
  }
}

run "unset_caps_take_the_defaults" {
  command = plan

  assert {
    condition     = proxmox_virtual_environment_vm.vms["plain"].cpu[0].limit == 4
    error_message = "A VM without cpu_limit must be limited to its own cpu_cores."
  }

  assert {
    condition     = proxmox_virtual_environment_vm.vms["plain"].cpu[0].units == 100
    error_message = "A VM without cpu_units must take the default weight of 100."
  }

  assert {
    condition     = proxmox_virtual_environment_vm.vms["plain"].network_device[0].rate_limit == 100
    error_message = "A VM without network_rate_limit must take the default NIC cap of 100 MB/s."
  }

  assert {
    condition = alltrue([
      for d in proxmox_virtual_environment_vm.vms["plain"].disk :
      d.speed[0].iops_read == 15000 && d.speed[0].iops_write == 15000 && d.speed[0].read == 250 && d.speed[0].write == 250
    ]) && length(proxmox_virtual_environment_vm.vms["plain"].disk) == 2
    error_message = "Every disk, boot and additional, must carry the default 15000 IOPS and 250 MB/s caps in both directions."
  }
}

run "explicit_caps_reach_the_resource" {
  command = plan

  assert {
    condition     = proxmox_virtual_environment_vm.vms["tuned"].cpu[0].limit == 2 && proxmox_virtual_environment_vm.vms["tuned"].cpu[0].units == 800
    error_message = "cpu_limit and cpu_units did not reach the cpu block."
  }

  assert {
    condition     = proxmox_virtual_environment_vm.vms["tuned"].network_device[0].rate_limit == 20
    error_message = "network_rate_limit did not reach the network device."
  }

  assert {
    condition = (
      proxmox_virtual_environment_vm.vms["tuned"].disk[0].speed[0].iops_read == 3000 &&
      proxmox_virtual_environment_vm.vms["tuned"].disk[0].speed[0].iops_write == 3000 &&
      proxmox_virtual_environment_vm.vms["tuned"].disk[0].speed[0].read == 80 &&
      proxmox_virtual_environment_vm.vms["tuned"].disk[0].speed[0].write == 80
    )
    error_message = "disk_iops and disk_mbps did not reach the disk speed block."
  }
}

# 0 means "unlimited" to Proxmox, so an uncapped guest cannot be declared.
run "zero_cpu_limit_is_rejected" {
  command = plan

  variables {
    vms = {
      bad = {
        vm_id        = 773
        name         = "bad"
        node_name    = "proxmox-1"
        cpu_limit    = 0
        user_account = { username = "test", password = "test", keys = [] }
      }
    }
  }

  expect_failures = [var.vms]
}

run "cpu_limit_above_cores_is_rejected" {
  command = plan

  variables {
    vms = {
      bad = {
        vm_id        = 774
        name         = "bad"
        node_name    = "proxmox-1"
        cpu_cores    = 2
        cpu_limit    = 3
        user_account = { username = "test", password = "test", keys = [] }
      }
    }
  }

  expect_failures = [var.vms]
}

run "zero_disk_or_network_cap_is_rejected" {
  command = plan

  variables {
    vms = {
      bad = {
        vm_id        = 775
        name         = "bad"
        node_name    = "proxmox-1"
        disk_iops    = 0
        user_account = { username = "test", password = "test", keys = [] }
      }
    }
  }

  expect_failures = [var.vms]
}
