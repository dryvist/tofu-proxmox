# Critical VMs take the critical CPU weight and meet the profile's core floor.
# Read both values from the planned VM resource so these assertions exercise
# the module's wiring and profile handling.

mock_provider "proxmox" {}

variables {
  domain                  = "example.test"
  environment             = "test"
  default_datastore       = "local-zfs"
  proxmox_user            = "root"
  proxmox_ssh_private_key = "not-a-real-key"
  vms                     = {}
}

run "critical_profile_sets_weight_and_minimum_cores" {
  command = plan

  variables {
    vms = {
      critical = {
        vm_id        = 280
        name         = "critical"
        node_name    = "node-a"
        cpu_cores    = 1
        cpu_profile  = "critical"
        user_account = { username = "test", password = "test", keys = [] }
      }
    }
  }

  assert {
    condition = (
      proxmox_virtual_environment_vm.vms["critical"].cpu[0].units == 200 &&
      proxmox_virtual_environment_vm.vms["critical"].cpu[0].cores >= 2
    )
    error_message = "A one-core critical VM must plan the critical weight of 200 and at least two cores."
  }
}

run "invalid_cpu_profile_is_rejected" {
  command = plan

  variables {
    vms = {
      invalid = {
        vm_id        = 281
        name         = "invalid"
        node_name    = "node-a"
        cpu_profile  = "turbo"
        user_account = { username = "test", password = "test", keys = [] }
      }
    }
  }

  expect_failures = [var.vms]
}
