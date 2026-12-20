# Stateful VMs require a disk separate from the boot disk.

mock_provider "proxmox" {}

variables {
  domain                  = "example.test"
  environment             = "test"
  default_datastore       = "local-zfs"
  proxmox_user            = "root"
  proxmox_ssh_private_key = "not-a-real-key"
  vms                     = {}
}

run "stateful_vm_with_data_disk_is_valid" {
  command = plan

  variables {
    vms = {
      stateful = {
        vm_id     = 901
        name      = "stateful"
        node_name = "node-a"
        stateful  = true
        additional_disks = [{
          datastore_id = "local-zfs"
          interface    = "scsi1"
          size         = 64
        }]
        user_account = { username = "test", password = "test", keys = [] }
      }
    }
  }

  assert {
    condition     = length(proxmox_virtual_environment_vm.vms["stateful"].disk) == 2
    error_message = "A stateful VM with one additional disk must plan its boot disk and data disk."
  }
}

run "stateful_vm_without_data_disk_is_rejected" {
  command = plan

  variables {
    vms = {
      stateful = {
        vm_id        = 902
        name         = "stateful"
        node_name    = "node-a"
        stateful     = true
        user_account = { username = "test", password = "test", keys = [] }
      }
    }
  }

  expect_failures = [var.vms]
}
