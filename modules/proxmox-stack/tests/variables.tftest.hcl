# Tests for variables.tf - input validation rules
#
# Uses expect_failures to verify validation blocks reject bad input.
# All runs use mock providers (no real infrastructure needed).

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
# aws is only used by the S3 inventory publish (inventory_publish.tf);
# mock it so tests need no AWS credentials in CI or locally.
mock_provider "aws" {}
mock_provider "null" {}

# Override data sources and modules that require real provider connections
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
    name        = "splunk-vm"
    ip_address  = "192.168.40.200"
    mac_address = "BC:24:11:00:00:C8"
    tiered_disks = {
      fast = { datastore_id = "fast-splunk", interface = "virtio2", size = 1024, backup = true }
      bulk = { datastore_id = "bulk-splunk", interface = "virtio3", size = 2048, backup = false }
    }
  }
}

override_module {
  target = module.firewall
  outputs = {
    cluster_firewall_enabled            = true
    vm_firewall_enabled                 = true
    container_firewall_enabled          = true
    pipeline_container_firewall_enabled = true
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

# Shared valid defaults for all runs
variables {
  vm_ssh_public_key       = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAITestKeyData test@test"
  proxmox_user            = "root"
  proxmox_ssh_private_key = "-----BEGIN TEST SAMPLE-----\ntest\n-----END TEST SAMPLE-----"
  # vlan_ids uses its variable default (single source of truth); network_cidrs is
  # derived from it as 192.168.<vlan_id>.0/24 — no duplicated VLAN/CIDR list.
  network_cidrs = { for name, id in var.vlan_ids : name => "192.168.${id}.0/24" }
}

# --- Positive test: valid inputs pass ---

run "valid_inputs_pass" {
  command = plan
}

# --- Negative tests: invalid inputs rejected ---

run "invalid_network_cidrs_rejected" {
  command = plan

  variables {
    network_cidrs = {
      siem    = "not-a-cidr"
      compute = "192.168.10.0/24"
    }
  }

  expect_failures = [
    var.network_cidrs,
  ]
}

run "splunk_vm_id_out_of_range_rejected" {
  command = plan

  variables {
    splunk_vm_id = 99999
  }

  expect_failures = [
    var.splunk_vm_id,
  ]
}

run "youtrack_oci_reference_must_be_version_tag" {
  command = plan

  variables {
    youtrack_oci_reference = "jetbrains/youtrack:latest"
  }

  expect_failures = [
    var.youtrack_oci_reference,
  ]
}

run "vm_with_invalid_vga_type_rejected" {
  command = plan

  variables {
    vms = {
      test = {
        vm_id     = 100
        group     = "proxmox"
        node_name = "proxmox-1"
        name      = "test-vm"
        vlan      = "apps"
        vga_type  = "invalid-vga"
      }
    }
  }

  expect_failures = [
    var.vms,
  ]
}

run "vm_with_disk_image_and_clone_template_rejected" {
  command = plan

  variables {
    vms = {
      test = {
        vm_id     = 100
        group     = "proxmox"
        node_name = "proxmox-1"
        name      = "test-vm"
        vlan      = "apps"
        clone_template = {
          template_id = 9210
        }
        disk_image = {
          url       = "https://example.test/appliance.qcow2"
          file_name = "appliance.qcow2"
        }
      }
    }
  }

  expect_failures = [
    var.vms,
  ]
}

run "vm_with_disk_image_xz_decompression_rejected" {
  command = plan

  variables {
    vms = {
      test = {
        vm_id     = 100
        group     = "proxmox"
        node_name = "proxmox-1"
        name      = "test-vm"
        vlan      = "apps"
        disk_image = {
          url                     = "https://example.test/appliance.qcow2.xz"
          file_name               = "appliance.qcow2"
          decompression_algorithm = "xz"
        }
      }
    }
  }

  expect_failures = [
    var.vms,
  ]
}

run "vm_with_id_below_minimum_rejected" {
  command = plan

  variables {
    vms = {
      test = {
        vm_id     = 1
        group     = "proxmox"
        node_name = "proxmox-1"
        name      = "test-vm"
        vlan      = "apps"
      }
    }
  }

  expect_failures = [
    var.vms,
  ]
}

run "container_with_id_below_minimum_rejected" {
  command = plan

  variables {
    containers = {
      test = {
        vm_id     = 1
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "test"
        vlan      = "apps"
      }
    }
  }

  expect_failures = [
    var.containers,
  ]
}

run "container_with_excessive_cpu_rejected" {
  command = plan

  variables {
    containers = {
      test = {
        vm_id     = 100
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "test"
        vlan      = "apps"
        cpu_cores = 64
      }
    }
  }

  expect_failures = [
    var.containers,
  ]
}

run "container_with_memory_below_minimum_rejected" {
  command = plan

  variables {
    containers = {
      test = {
        vm_id            = 100
        group            = "proxmox"
        node_name        = "proxmox-1"
        hostname         = "test"
        vlan             = "apps"
        memory_dedicated = 0
      }
    }
  }

  expect_failures = [
    var.containers,
  ]
}

run "llm_router_below_memory_requirement_rejected" {
  command = plan

  variables {
    containers = {
      test = {
        vm_id            = 100
        group            = "proxmox"
        node_name        = "proxmox-1"
        hostname         = "test"
        vlan             = "apps"
        dhcp             = true
        tags             = ["llm-router"]
        memory_dedicated = 2048
      }
    }
  }

  expect_failures = [
    var.containers,
  ]
}

run "llm_router_at_memory_requirement_accepted" {
  command = plan

  variables {
    containers = {
      test = {
        vm_id            = 100
        group            = "proxmox"
        node_name        = "proxmox-1"
        hostname         = "test"
        vlan             = "apps"
        dhcp             = true
        tags             = ["llm-router"]
        memory_dedicated = 4096
      }
    }
  }
}

run "template_id_out_of_range_rejected" {
  command = plan

  variables {
    template_id = 10000
  }

  expect_failures = [
    var.template_id,
  ]
}

run "empty_datastore_id_rejected" {
  command = plan

  variables {
    datastore_id = ""
  }

  expect_failures = [
    var.datastore_id,
  ]
}

run "empty_bridge_rejected" {
  command = plan

  variables {
    bridge = ""
  }

  expect_failures = [
    var.bridge,
  ]
}

run "invalid_ssh_public_key_prefix_rejected" {
  command = plan

  variables {
    ssh_public_key = "not-a-valid-key"
  }

  expect_failures = [
    var.ssh_public_key,
  ]
}

run "invalid_proxmox_ssh_private_key_rejected" {
  command = plan

  variables {
    proxmox_ssh_private_key = "relative/path/no-slash-or-tilde"
  }

  expect_failures = [
    var.proxmox_ssh_private_key,
  ]
}

run "vm_with_excessive_cpu_cores_rejected" {
  command = plan

  variables {
    vms = {
      test = {
        vm_id     = 100
        group     = "proxmox"
        node_name = "proxmox-1"
        name      = "test-vm"
        vlan      = "apps"
        cpu_cores = 64
      }
    }
  }

  expect_failures = [
    var.vms,
  ]
}

run "vm_with_memory_above_maximum_rejected" {
  command = plan

  variables {
    vms = {
      test = {
        vm_id            = 100
        group            = "proxmox"
        node_name        = "proxmox-1"
        name             = "test-vm"
        vlan             = "apps"
        memory_dedicated = 131072
      }
    }
  }

  expect_failures = [
    var.vms,
  ]
}

run "vm_ssh_public_key_invalid_content_rejected" {
  command = plan

  variables {
    vm_ssh_public_key = "/home/user/.ssh/id_ed25519.pub"
  }

  expect_failures = [
    var.vm_ssh_public_key,
  ]
}

run "ansible_cloud_init_file_wrong_directory_rejected" {
  command = plan

  variables {
    ansible_cloud_init_file = "config/wrong-dir.yml"
  }

  expect_failures = [
    var.ansible_cloud_init_file,
  ]
}

run "splunk_vm_name_too_long_rejected" {
  command = plan

  variables {
    splunk_vm_name = "this-splunk-vm-name-is-way-too-long-exceeding-63-character-limit"
  }

  expect_failures = [
    var.splunk_vm_name,
  ]
}

run "splunk_boot_disk_size_out_of_range_rejected" {
  command = plan

  variables {
    splunk_boot_disk_size = 1001
  }

  expect_failures = [
    var.splunk_boot_disk_size,
  ]
}

run "splunk_data_disk_size_out_of_range_rejected" {
  command = plan

  variables {
    splunk_data_disk_size = 1001
  }

  expect_failures = [
    var.splunk_data_disk_size,
  ]
}

run "splunk_cpu_cores_out_of_range_rejected" {
  command = plan

  variables {
    splunk_cpu_cores = 64
  }

  expect_failures = [
    var.splunk_cpu_cores,
  ]
}

run "splunk_memory_out_of_range_rejected" {
  command = plan

  variables {
    splunk_memory = 65537
  }

  expect_failures = [
    var.splunk_memory,
  ]
}

run "acme_account_invalid_email_rejected" {
  command = plan

  variables {
    acme_accounts = {
      test = {
        email     = "not-an-email"
        directory = "https://acme-v02.api.letsencrypt.org/directory"
        tos       = "https://letsencrypt.org/documents/LE-SA-v1.4-April-3-2024.pdf"
      }
    }
  }

  expect_failures = [
    var.acme_accounts,
  ]
}

run "acme_account_non_https_directory_rejected" {
  command = plan

  variables {
    acme_accounts = {
      test = {
        email     = "admin@example.com"
        directory = "http://insecure.acme.org/directory"
        tos       = "https://letsencrypt.org/documents/LE-SA-v1.4-April-3-2024.pdf"
      }
    }
  }

  expect_failures = [
    var.acme_accounts,
  ]
}

run "acme_certificates_invalid_destination_kind_rejected" {
  command = plan

  variables {
    acme_certificates = {
      bad = {
        node_name     = "proxmox-1"
        domain        = "proxmox-1.example.com"
        account_id    = "default"
        dns_plugin_id = "AWS"
        destinations = [{
          kind        = "container"
          target_id   = 175
          bundle_path = "/etc/ssl/private/x.pem"
        }]
      }
    }
  }

  expect_failures = [
    var.acme_certificates,
  ]
}

run "acme_certificates_vm_missing_target_ip_rejected" {
  command = plan

  variables {
    acme_certificates = {
      bad = {
        node_name     = "proxmox-1"
        domain        = "proxmox-1.example.com"
        account_id    = "default"
        dns_plugin_id = "AWS"
        destinations = [{
          kind        = "vm"
          target_id   = 200
          bundle_path = "/etc/ssl/private/x.pem"
        }]
      }
    }
  }

  expect_failures = [
    var.acme_certificates,
  ]
}

run "acme_certificates_missing_path_combo_rejected" {
  command = plan

  variables {
    acme_certificates = {
      bad = {
        node_name     = "proxmox-1"
        domain        = "proxmox-1.example.com"
        account_id    = "default"
        dns_plugin_id = "AWS"
        destinations = [{
          kind      = "lxc"
          target_id = 175
          # No bundle_path, no cert_path/key_path — must be rejected.
        }]
      }
    }
  }

  expect_failures = [
    var.acme_certificates,
  ]
}

# An ai-runner guest with a misspelled egress-profile tag would match no
# firewall profile map and come up unfirewalled — the validation must catch it.
run "ai_runner_with_unknown_profile_tag_rejected" {
  command = plan

  variables {
    containers = {
      agent-1 = {
        vm_id     = 500101
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "agent-1"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "ai", "ai-runner", "ai-proxeed"]
      }
    }
  }

  expect_failures = [
    var.containers,
  ]
}

run "ai_runner_with_no_profile_tag_rejected" {
  command = plan

  variables {
    containers = {
      agent-1 = {
        vm_id     = 500101
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "agent-1"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "ai", "ai-runner"]
      }
    }
  }

  expect_failures = [
    var.containers,
  ]
}

run "ai_runner_with_two_profile_tags_rejected" {
  command = plan

  variables {
    containers = {
      agent-1 = {
        vm_id     = 500101
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "agent-1"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "ai", "ai-runner", "ai-proxied", "ai-full-net"]
      }
    }
  }

  expect_failures = [
    var.containers,
  ]
}

# Positive: the agent pool + its Squid chokepoint is accepted as-is.
run "agent_pool_with_squid_accepted" {
  command = plan

  variables {
    containers = {
      agent-1 = {
        vm_id     = 500101
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "agent-1"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "ai", "ai-runner", "ai-proxied"]
      }
      agent-2 = {
        vm_id     = 500102
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "agent-2"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "ai", "ai-runner", "ai-proxied"]
      }
      squid = {
        vm_id     = 500110
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "squid"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "ai", "squid"]
      }
    }
  }

  assert {
    condition     = length(local.ai_proxied_container_ids) == 2
    error_message = "both ai-proxied guests must select the pooled-agent profile, got ${length(local.ai_proxied_container_ids)}"
  }

  assert {
    condition     = length(local.squid_proxy_container_ids) == 1
    error_message = "the squid-tagged guest must select the proxy profile, got ${length(local.squid_proxy_container_ids)}"
  }
}

# hermes-donna has no firewall map of its own — it relies on the hermes-agent
# tag to be picked up by hermes_agent_container_ids. A hermes-donna guest
# missing the hermes-agent tag would silently come up with no firewall.
run "hermes_donna_without_hermes_agent_tag_rejected" {
  command = plan

  variables {
    containers = {
      donna = {
        vm_id     = 500101
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "donna"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "hermes-donna"]
      }
    }
  }

  expect_failures = [
    var.containers,
  ]
}

run "hermes_donna_with_hermes_agent_tag_accepted" {
  command = plan

  variables {
    containers = {
      donna = {
        vm_id     = 500101
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "donna"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "hermes-agent", "hermes-donna", "chromium", "hindsight-client", "firecrawl-client"]
      }
    }
  }

  assert {
    condition     = keys(local.hermes_agent_container_ids) == ["donna"]
    error_message = "hermes-donna with the hermes-agent tag must be picked up by the existing hermes-agent firewall map"
  }
}

# The identity rule is a pattern, not a name list: hermes-jarvis appears in no
# validation literal, yet it must follow hermes-donna's rule — an identity tag
# without hermes-agent selects no firewall resources.
run "hermes_jarvis_without_hermes_agent_tag_rejected" {
  command = plan

  variables {
    containers = {
      jarvis = {
        vm_id     = 500103
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "jarvis"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "hermes-jarvis"]
      }
    }
  }

  expect_failures = [
    var.containers,
  ]
}

run "hermes_jarvis_with_hermes_agent_tag_accepted" {
  command = plan

  variables {
    containers = {
      jarvis = {
        vm_id     = 500103
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "jarvis"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "hermes-agent", "hermes-jarvis", "chromium", "hindsight-client", "firecrawl-client"]
      }
    }
  }

  assert {
    condition     = keys(local.hermes_agent_container_ids) == ["jarvis"]
    error_message = "hermes-jarvis with the hermes-agent tag must be picked up by the existing hermes-agent firewall map"
  }
}

# App-dependency tags on the agent guests. Unlike the firewall-map tags these
# do not gate a security group — they are the inventory record of what the
# guest's converge installs or calls. An agent guest without 'chromium' comes
# up with a browser tool surface that cannot render, which is invisible in a
# plan diff and surfaces far downstream as an agent describing pages it never
# read.
run "hermes_agent_without_dependency_tags_rejected" {
  command = plan

  variables {
    containers = {
      agent = {
        vm_id     = 517000
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "agent"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "hermes-agent"]
      }
    }
  }

  expect_failures = [
    var.containers,
  ]
}

# A PARTIAL set must fail too. Checking only "is chromium present" would let a
# guest through that names the browser and silently omits the two services the
# agent depends on off-container.
run "hermes_agent_with_partial_dependency_tags_rejected" {
  command = plan

  variables {
    containers = {
      agent = {
        vm_id     = 517000
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "agent"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "hermes-agent", "chromium"]
      }
    }
  }

  expect_failures = [
    var.containers,
  ]
}

run "hermes_agent_with_dependency_tags_accepted" {
  command = plan

  variables {
    containers = {
      agent = {
        vm_id     = 517000
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "agent"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "hermes-agent", "chromium", "hindsight-client", "firecrawl-client"]
      }
    }
  }

  assert {
    condition     = keys(local.hermes_agent_container_ids) == ["agent"]
    error_message = "a fully-tagged agent guest must still be picked up by the hermes-agent firewall map"
  }
}

# The -client suffixes are load-bearing. An agent guest carrying the bare
# service tags would land in those services' own firewall maps and be treated
# as a server instance — the opposite of what the tag is recording.
run "agent_dependency_tags_do_not_join_service_maps" {
  command = plan

  variables {
    containers = {
      agent = {
        vm_id     = 517000
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "agent"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "hermes-agent", "chromium", "hindsight-client", "firecrawl-client"]
      }
      "firecrawl-30" = {
        vm_id     = 519000
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "firecrawl-30"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "ai", "firecrawl", "docker"]
      }
    }
  }

  assert {
    condition     = keys(local.firecrawl_container_ids) == ["firecrawl-30"]
    error_message = "only the firecrawl-tagged SERVER guest may appear in firecrawl_container_ids; a firecrawl-client agent guest must not"
  }

  assert {
    condition     = keys(local.hindsight_container_ids) == []
    error_message = "a hindsight-client agent guest must not appear in the hindsight SERVER map"
  }
}

run "two_gpu_serving_containers_on_one_node_rejected" {
  command = plan

  variables {
    nodes = {
      gpu1 = { role = "gpu1", tags = ["nvidia-gpu"], commissioned = null }
    }
    containers = {
      ada = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-ada-lovelace-6X-16GB-embed"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough"]
      }
      blackwell = {
        vm_id     = 503030
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-blackwell-7-96GB-medium"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough"]
      }
    }
  }

  plan_options {
    target = [terraform_data.gpu_passthrough_guard]
  }

  expect_failures = [terraform_data.gpu_passthrough_guard]
}

run "commissioned_gpu_node_without_gpu_container_rejected" {
  command = plan

  variables {
    nodes = {
      gpu1 = { role = "gpu1", tags = ["nvidia-gpu"], commissioned = null }
    }
  }

  plan_options {
    target = [terraform_data.gpu_passthrough_guard]
  }

  expect_failures = [terraform_data.gpu_passthrough_guard]
}

run "gpu_passthrough_container_on_non_gpu_node_rejected" {
  command = plan

  variables {
    nodes = {
      cpu1 = { role = "cpu1", tags = [] }
    }
    containers = {
      ada = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "cpu1"
        hostname  = "llm-ada-lovelace-6X-16GB-embed"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough"]
      }
    }
  }

  plan_options {
    target = [terraform_data.gpu_passthrough_guard]
  }

  expect_failures = [terraform_data.gpu_passthrough_guard]
}

run "untagged_nvidia_kfd_device_rejected" {
  command = plan

  variables {
    containers = {
      gpu = {
        vm_id              = 503020
        group              = "proxmox"
        node_name          = "cpu1"
        hostname           = "gpu-invalid"
        vlan               = "ai"
        dhcp               = true
        device_passthrough = [{ path = "/dev/kfd" }]
      }
    }
  }

  plan_options {
    target = [terraform_data.gpu_passthrough_guard]
  }

  expect_failures = [terraform_data.gpu_passthrough_guard]
}

run "untagged_dri_bind_mount_rejected" {
  command = plan

  variables {
    containers = {
      gpu = {
        vm_id        = 503020
        group        = "proxmox"
        node_name    = "cpu1"
        hostname     = "gpu-invalid"
        vlan         = "ai"
        dhcp         = true
        mount_points = [{ volume = "/dev/dri", path = "/dev/dri" }]
      }
    }
  }

  plan_options {
    target = [terraform_data.gpu_passthrough_guard]
  }

  expect_failures = [terraform_data.gpu_passthrough_guard]
}

run "gpu_passthrough_bad_name_without_pattern_rejected" {
  command = plan

  variables {
    nodes = {
      gpu1 = { role = "gpu1", tags = ["nvidia-gpu"] }
    }
    containers = {
      gpu = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-invalid"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough"]
      }
    }
  }

  plan_options {
    target = [terraform_data.gpu_passthrough_guard]
  }

  expect_failures = [terraform_data.gpu_passthrough_guard]
}

run "gpu_passthrough_lowercase_x_rejected" {
  command = plan

  variables {
    nodes = {
      gpu1 = { role = "gpu1", tags = ["nvidia-gpu"] }
    }
    containers = {
      gpu = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-ada-lovelace-6x-16GB-embed"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough"]
      }
    }
  }

  plan_options {
    target = [terraform_data.gpu_passthrough_guard]
  }

  expect_failures = [terraform_data.gpu_passthrough_guard]
}

run "gpu_passthrough_small_role_name_mismatch_rejected" {
  command = plan

  variables {
    nodes = {
      gpu1 = { role = "gpu1", tags = ["nvidia-gpu"] }
    }
    containers = {
      gpu = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-blackwell-7-96GB-medium"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough", "llm-gpu-small"]
      }
    }
  }

  plan_options {
    target = [terraform_data.gpu_passthrough_guard]
  }

  expect_failures = [terraform_data.gpu_passthrough_guard]
}

run "two_small_gpu_roles_on_one_node_rejected" {
  command = plan

  variables {
    nodes = {
      gpu1 = { role = "gpu1", tags = ["nvidia-gpu"], commissioned = null }
    }
    containers = {
      ada = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-ada-lovelace-6X-16GB-small"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough", "llm-gpu-small"]
      }
      blackwell = {
        vm_id     = 503030
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-blackwell-7-96GB-small"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough", "llm-gpu-small"]
      }
    }
  }

  plan_options {
    target = [terraform_data.gpu_passthrough_guard]
  }

  expect_failures = [terraform_data.gpu_passthrough_guard]
}

run "gpu_serving_and_classify_roles_on_one_node_pass" {
  command = plan

  variables {
    nodes = {
      gpu1 = { role = "gpu1", tags = ["nvidia-gpu"] }
    }
    containers = {
      serving = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-ada-lovelace-6X-16GB-embed"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough"]
      }
      classify = {
        vm_id     = 503030
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-ada-lovelace-6X-16GB-classify"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough", "llm-gpu-classify"]
      }
    }
  }

}

run "gpu_small_router_embed_guest_passes_without_small_role_count" {
  command = plan

  variables {
    nodes = {
      gpu1 = { role = "gpu1", tags = ["nvidia-gpu"] }
    }
    containers = {
      embed = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-ada-lovelace-6X-16GB-embed"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough", "llm-gpu-small-router"]
      }
    }
  }

  plan_options {
    target = [terraform_data.gpu_passthrough_guard]
  }

  assert {
    condition = (
      keys(local.llm_gpu_router_role_containers) == ["embed"] &&
      length(local.llm_gpu_small_role_containers) == 0
    )
    error_message = "The embed guest must select the small-router firewall role without becoming an llm-gpu-small role."
  }
}

run "gpu_small_router_role_requires_gpu_passthrough" {
  command = plan

  variables {
    nodes = {
      gpu1 = { role = "gpu1", tags = ["nvidia-gpu"] }
    }
    containers = {
      serving = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-blackwell-7-96GB-medium"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough"]
      }
      embed = {
        vm_id         = 503030
        group         = "proxmox"
        node_name     = "gpu1"
        hostname      = "llm-ada-lovelace-6X-16GB-embed"
        vlan          = "ai"
        dhcp          = true
        started       = false
        start_on_boot = false
        tags          = ["llm-gpu-small-router"]
      }
    }
  }

  plan_options {
    target = [terraform_data.gpu_passthrough_guard]
  }

  expect_failures = [terraform_data.gpu_passthrough_guard]
}

run "gpu_serving_small_and_classify_roles_on_one_node_pass" {
  command = plan

  variables {
    nodes = {
      gpu1 = { role = "gpu1", tags = ["nvidia-gpu"] }
    }
    containers = {
      serving = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-ada-lovelace-6X-16GB-embed"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough"]
      }
      small = {
        vm_id     = 503030
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-ada-lovelace-6X-16GB-small"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough", "llm-gpu-small"]
      }
      classify = {
        vm_id     = 503040
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-ada-lovelace-6X-16GB-classify"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough", "llm-gpu-classify"]
      }
    }
  }

}

run "two_classify_gpu_roles_on_one_node_rejected" {
  command = plan

  variables {
    nodes = {
      gpu1 = { role = "gpu1", tags = ["nvidia-gpu"] }
    }
    containers = {
      classify_a = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-ada-lovelace-6X-16GB-classify"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough", "llm-gpu-classify"]
      }
      classify_b = {
        vm_id     = 503030
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-blackwell-7-96GB-classify"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough", "llm-gpu-classify"]
      }
      serving = {
        vm_id     = 503040
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-blackwell-7-96GB-medium"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough"]
      }
    }
  }

  expect_failures = [terraform_data.gpu_passthrough_guard]
}

run "classify_gpu_hostname_without_role_tag_rejected" {
  command = plan

  variables {
    nodes = {
      gpu1 = { role = "gpu1", tags = ["nvidia-gpu"] }
    }
    containers = {
      serving = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-blackwell-7-96GB-medium"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough"]
      }
      classify = {
        vm_id     = 503030
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-ada-lovelace-6X-16GB-classify"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough"]
      }
    }
  }

  expect_failures = [terraform_data.gpu_passthrough_guard]
}

run "classify_gpu_role_tag_without_hostname_suffix_rejected" {
  command = plan

  variables {
    nodes = {
      gpu1 = { role = "gpu1", tags = ["nvidia-gpu"] }
    }
    containers = {
      serving = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-blackwell-7-96GB-medium"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough"]
      }
      classify = {
        vm_id     = 503030
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-ada-lovelace-6X-16GB-embed"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough", "llm-gpu-classify"]
      }
    }
  }

  expect_failures = [terraform_data.gpu_passthrough_guard]
}

run "classify_gpu_role_without_serving_guest_rejected" {
  command = plan

  variables {
    nodes = {
      gpu1 = { role = "gpu1", tags = ["nvidia-gpu"] }
    }
    containers = {
      classify = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-ada-lovelace-6X-16GB-classify"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough", "llm-gpu-classify"]
      }
    }
  }

  expect_failures = [terraform_data.gpu_passthrough_guard]
}

run "small_gpu_role_without_serving_guest_rejected" {
  command = plan

  variables {
    nodes = {
      gpu1 = { role = "gpu1", tags = ["nvidia-gpu"] }
    }
    containers = {
      small = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-ada-lovelace-6X-16GB-small"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough", "llm-gpu-small"]
      }
    }
  }

  expect_failures = [terraform_data.gpu_passthrough_guard]
}

run "two_llm_serving_containers_on_one_node_rejected" {
  command = plan

  variables {
    nodes = {
      cpu1 = { role = "cpu1" }
    }
    containers = {
      model_a = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "cpu1"
        hostname  = "llm-model-a"
        vlan      = "ai"
        dhcp      = true
      }
      model_b = {
        vm_id     = 503030
        group     = "proxmox"
        node_name = "cpu1"
        hostname  = "llm-model-b"
        vlan      = "ai"
        dhcp      = true
      }
    }
  }

  plan_options {
    target = [terraform_data.gpu_passthrough_guard]
  }

  expect_failures = [terraform_data.gpu_passthrough_guard]
}

run "llm_router_redis_and_one_gpu_serving_container_on_one_node_pass" {
  command = plan

  plan_options {
    target = [terraform_data.gpu_passthrough_guard]
  }

  variables {
    nodes = {
      gpu1 = { role = "gpu1", tags = ["nvidia-gpu"], commissioned = null }
    }
    containers = {
      "llm-router-1" = {
        vm_id            = 512001
        group            = "proxmox"
        node_name        = "gpu1"
        hostname         = "llm-router-1"
        vlan             = "ai"
        dhcp             = true
        memory_dedicated = 4096
        tags             = ["llm-router"]
      }
      "llm-redis-1" = {
        vm_id     = 512002
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-redis-1"
        vlan      = "ai"
        dhcp      = true
        tags      = ["llm-redis"]
      }
      gpu = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "gpu1"
        hostname  = "llm-ada-lovelace-6X-16GB-embed"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough"]
      }
    }
  }
}
