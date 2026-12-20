# Critical VMs take the critical CPU weight, meet the profile's core floor,
# and carry the critical tag. Read each value from the planned VM resource so
# the assertions exercise the module's wiring and profile handling.

mock_provider "proxmox" {}

variables {
  domain                  = "example.test"
  environment             = "test"
  default_datastore       = "local-zfs"
  proxmox_user            = "root"
  proxmox_ssh_private_key = "not-a-real-key"
  vms                     = {}
}

run "critical_profile_sets_weight_minimum_cores_and_tag" {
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
    condition     = proxmox_virtual_environment_vm.vms["critical"].cpu[0].units == 200
    error_message = "A critical VM plans the critical weight of 200."
  }

  assert {
    condition     = proxmox_virtual_environment_vm.vms["critical"].cpu[0].cores >= 2
    error_message = "A one-core critical VM must plan at least the critical profile's two-core minimum."
  }

  assert {
    condition     = contains(proxmox_virtual_environment_vm.vms["critical"].tags, "cpu-critical")
    error_message = "A critical VM carries the cpu-critical tag."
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
