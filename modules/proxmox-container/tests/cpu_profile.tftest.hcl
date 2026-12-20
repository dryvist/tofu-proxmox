# An unsupported CPU profile must fail the module's container variable
# validation before its profile lookup reaches resource planning.

mock_provider "proxmox" {}

variables {
  domain            = "example.test"
  environment       = "test"
  default_datastore = "local-zfs"
  containers        = {}
}

run "invalid_cpu_profile_is_rejected" {
  command = plan

  variables {
    containers = {
      invalid = {
        vm_id            = 707
        node_name        = "proxmox-1"
        hostname         = "invalid"
        template_file_id = "local:vztmpl/example.tar.zst"
        cpu_profile      = "turbo"
      }
    }
  }

  expect_failures = [var.containers]
}
