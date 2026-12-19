# Every container is CPU-capped: an unset CPU cap takes the module default. The NIC
# cap is opt-in: unset leaves the NIC uncapped. An explicit cap reaches the
# resource, and a value that would remove a cap is rejected.
#
# Assertions read the attribute ON THE RESOURCE, not the variable: a test against
# `var.containers[...]` would still pass with the wiring removed from main.tf.

mock_provider "proxmox" {}

variables {
  domain            = "example.test"
  environment       = "test"
  default_datastore = "local-zfs"

  containers = {
    plain = {
      vm_id            = 701
      node_name        = "proxmox-1"
      hostname         = "plain"
      template_file_id = "local:vztmpl/example.tar.zst"
      cpu_cores        = 4
    }
    tuned = {
      vm_id              = 702
      node_name          = "proxmox-1"
      hostname           = "tuned"
      template_file_id   = "local:vztmpl/example.tar.zst"
      cpu_cores          = 4
      cpu_limit          = 1.5
      cpu_units          = 800
      network_rate_limit = 20
    }
    engine = {
      vm_id                   = 703
      node_name               = "proxmox-1"
      hostname                = "engine"
      template_file_id        = "local:vztmpl/example.tar.zst"
      cpu_cores               = 4
      llm_gpu_engine_identity = "llama_cpp"
    }
  }
}

# The GPU engine pair is a separate resource block, so it needs its own wiring.
run "engine_containers_are_capped" {
  command = plan

  assert {
    condition = (
      proxmox_virtual_environment_container.engine_containers["engine"].cpu[0].limit == 4 &&
      proxmox_virtual_environment_container.engine_containers["engine"].cpu[0].units == 100 &&
      proxmox_virtual_environment_container.engine_containers["engine"].network_interface[0].rate_limit == 0
    )
    error_message = "An engine container must carry the default CPU limit and weight, and no NIC cap."
  }
}

run "unset_caps_take_the_defaults" {
  command = plan

  assert {
    condition     = proxmox_virtual_environment_container.containers["plain"].cpu[0].limit == 4
    error_message = "A container without cpu_limit must be limited to its own cpu_cores."
  }

  assert {
    condition     = proxmox_virtual_environment_container.containers["plain"].cpu[0].units == 100
    error_message = "A container without cpu_units must take the default weight of 100."
  }

  assert {
    condition     = proxmox_virtual_environment_container.containers["plain"].network_interface[0].rate_limit == 0
    error_message = "A container without network_rate_limit must leave its NIC uncapped, so a plan never reboots it."
  }
}

run "critical_profile_raises_a_one_core_container" {
  command = plan

  variables {
    containers = {
      critical = {
        vm_id            = 704
        node_name        = "proxmox-1"
        hostname         = "critical"
        template_file_id = "local:vztmpl/example.tar.zst"
        cpu_cores        = 1
        cpu_profile      = "critical"
      }
    }
  }

  assert {
    condition = (
      proxmox_virtual_environment_container.containers["critical"].cpu[0].cores == 2 &&
      proxmox_virtual_environment_container.containers["critical"].cpu[0].limit == 2 &&
      proxmox_virtual_environment_container.containers["critical"].cpu[0].units == 200 &&
      contains(proxmox_virtual_environment_container.containers["critical"].tags, "cpu-critical")
    )
    error_message = "A one-core critical container must plan two cores, a two-core limit, weight 200, and the cpu-critical tag."
  }
}

run "explicit_caps_reach_the_resource" {
  command = plan

  assert {
    condition     = proxmox_virtual_environment_container.containers["tuned"].cpu[0].limit == 1.5
    error_message = "cpu_limit did not reach the cpu block."
  }

  assert {
    condition     = proxmox_virtual_environment_container.containers["tuned"].cpu[0].units == 800
    error_message = "cpu_units did not reach the cpu block."
  }

  assert {
    condition     = proxmox_virtual_environment_container.containers["tuned"].network_interface[0].rate_limit == 20
    error_message = "network_rate_limit did not reach the network interface."
  }
}

# 0 means "unlimited" to Proxmox, so an uncapped guest cannot be declared.
run "zero_cpu_limit_is_rejected" {
  command = plan

  variables {
    containers = {
      bad = {
        vm_id            = 703
        node_name        = "proxmox-1"
        hostname         = "bad"
        template_file_id = "local:vztmpl/example.tar.zst"
        cpu_limit        = 0
      }
    }
  }

  expect_failures = [var.containers]
}

run "cpu_limit_above_cores_is_rejected" {
  command = plan

  variables {
    containers = {
      bad = {
        vm_id            = 704
        node_name        = "proxmox-1"
        hostname         = "bad"
        template_file_id = "local:vztmpl/example.tar.zst"
        cpu_cores        = 2
        cpu_limit        = 3
      }
    }
  }

  expect_failures = [var.containers]
}

run "zero_network_rate_limit_is_rejected" {
  command = plan

  variables {
    containers = {
      bad = {
        vm_id              = 705
        node_name          = "proxmox-1"
        hostname           = "bad"
        template_file_id   = "local:vztmpl/example.tar.zst"
        network_rate_limit = 0
      }
    }
  }

  expect_failures = [var.containers]
}

run "out_of_range_cpu_units_is_rejected" {
  command = plan

  variables {
    containers = {
      bad = {
        vm_id            = 706
        node_name        = "proxmox-1"
        hostname         = "bad"
        template_file_id = "local:vztmpl/example.tar.zst"
        cpu_units        = 10001
      }
    }
  }

  expect_failures = [var.containers]
}
