# Stateful containers require a mount point separate from the root disk.

mock_provider "proxmox" {}

variables {
  domain            = "example.test"
  environment       = "test"
  default_datastore = "local-zfs"
  containers        = {}
}

run "stateful_container_with_mount_point_is_valid" {
  command = plan

  variables {
    containers = {
      stateful = {
        vm_id            = 903
        node_name        = "node-a"
        hostname         = "stateful"
        template_file_id = "local:vztmpl/debian.tar.zst"
        stateful         = true
        mount_points = [{
          volume = "local-zfs"
          size   = "10G"
          path   = "/var/lib/example"
        }]
      }
    }
  }

  assert {
    condition     = proxmox_virtual_environment_container.containers["stateful"].mount_point[0].path == "/var/lib/example"
    error_message = "A stateful container must plan its declared data mount point."
  }
}

run "stateful_container_without_mount_point_is_rejected" {
  command = plan

  variables {
    containers = {
      stateful = {
        vm_id            = 904
        node_name        = "node-a"
        hostname         = "stateful"
        template_file_id = "local:vztmpl/debian.tar.zst"
        stateful         = true
      }
    }
  }

  expect_failures = [var.containers]
}
