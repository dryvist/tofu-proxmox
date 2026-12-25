# OCI templates are staged once per commissioned node, with stable current
# archives and separate versioned archives for upgrade and rollback.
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
    name        = "splunk-example"
    ip_address  = "192.0.2.200"
    mac_address = "00:00:5E:00:53:C9"
    tiered_disks = {
      fast = { datastore_id = "fast-example", interface = "virtio2", size = 1024, backup = true }
      bulk = { datastore_id = "bulk-example", interface = "virtio3", size = 2048, backup = false }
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

variables {
  vm_ssh_public_key       = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAITestKeyData test@example.test"
  proxmox_user            = "root"
  proxmox_ssh_private_key = "-----BEGIN TEST SAMPLE-----\ntest\n-----END TEST SAMPLE-----"
  network_cidrs           = { for name in keys(var.vlan_ids) : name => "192.0.2.0/24" }
  domain                  = "example.test"
  nodes = {
    "proxmox-1" = { role = "node-1" }
    "proxmox-2" = { role = "node-2" }
  }
  containers = {
    youtrack = {
      node_name   = "proxmox-1"
      vm_id       = 604000
      group       = "proxmox"
      hostname    = "youtrack"
      vlan        = "apps"
      dhcp        = true
      ct_template = "youtrack-oci.tar"
      os_type     = "unmanaged"
    }
  }
}

run "current_pin_is_versioned_on_each_commissioned_node" {
  command = plan

  variables {
    youtrack_oci_reference = "jetbrains/youtrack:2026.3.22141"
  }

  assert {
    condition = toset(keys(proxmox_oci_image.oci_ct_template_versioned)) == toset([
      "proxmox-1/youtrack-oci-2026.3.22141.tar",
      "proxmox-2/youtrack-oci-2026.3.22141.tar",
    ])
    error_message = "The current OCI pin must have one versioned archive per commissioned node."
  }

  assert {
    condition = alltrue([
      for key, image in proxmox_oci_image.oci_ct_template_versioned :
      image.reference == "jetbrains/youtrack:2026.3.22141" &&
      image.file_name == split("/", key)[1] &&
      image.node_name == split("/", key)[0] &&
      image.datastore_id == "local"
    ])
    error_message = "Each versioned OCI archive must expose its pinned reference, file name, node and datastore."
  }

  assert {
    condition = toset(keys(proxmox_oci_image.oci_ct_template)) == toset([
      "proxmox-1/youtrack-oci.tar",
      "proxmox-2/youtrack-oci.tar",
    ])
    error_message = "Stable OCI template resource keys must remain unchanged."
  }
}

run "retained_reference_is_staged_and_exported_by_volid" {
  command = plan

  variables {
    youtrack_oci_reference = "jetbrains/youtrack:2026.3.22141"
    oci_retained_references = {
      youtrack = ["2026.2.19728"]
    }
  }

  assert {
    condition = toset(keys(proxmox_oci_image.oci_ct_template_versioned)) == toset([
      "proxmox-1/youtrack-oci-2026.2.19728.tar",
      "proxmox-1/youtrack-oci-2026.3.22141.tar",
      "proxmox-2/youtrack-oci-2026.2.19728.tar",
      "proxmox-2/youtrack-oci-2026.3.22141.tar",
    ])
    error_message = "The current and retained OCI references must each have an archive per commissioned node."
  }

  assert {
    condition = (
      toset(keys(output.oci_template_volids["youtrack"].versioned)) == toset([
        "2026.2.19728",
        "2026.3.22141",
      ]) &&
      output.oci_template_volids["youtrack"].versioned["2026.2.19728"] == "local:vztmpl/youtrack-oci-2026.2.19728.tar" &&
      output.oci_template_volids["youtrack"].versioned["2026.3.22141"] == "local:vztmpl/youtrack-oci-2026.3.22141.tar"
    )
    error_message = "The output must expose exact versioned OCI template volume IDs by tag."
  }

  assert {
    condition     = output.oci_template_volids["youtrack"].current == "local:vztmpl/youtrack-oci.tar"
    error_message = "The output must preserve the stable OCI template volume ID."
  }
}

run "retained_reference_must_be_version_tag" {
  command = plan

  variables {
    oci_retained_references = {
      youtrack = ["latest"]
    }
  }

  expect_failures = [var.oci_retained_references]
}

run "uncommissioned_nodes_are_excluded_from_versioned_archives" {
  command = plan

  variables {
    nodes = {
      "proxmox-1" = { role = "node-1", commissioned = true }
      "proxmox-2" = { role = "node-2", commissioned = false }
    }
  }

  assert {
    condition = toset(keys(proxmox_oci_image.oci_ct_template_versioned)) == toset([
      "proxmox-1/youtrack-oci-2026.3.22141.tar",
    ])
    error_message = "Only commissioned nodes may stage versioned OCI archives."
  }
}

run "retained_current_pin_is_deduplicated" {
  command = plan

  variables {
    youtrack_oci_reference = "jetbrains/youtrack:2026.3.22141"
    oci_retained_references = {
      youtrack = ["2026.3.22141"]
    }
  }

  assert {
    condition = toset(keys(proxmox_oci_image.oci_ct_template_versioned)) == toset([
      "proxmox-1/youtrack-oci-2026.3.22141.tar",
      "proxmox-2/youtrack-oci-2026.3.22141.tar",
    ])
    error_message = "A retained tag equal to the current pin must produce only one archive per commissioned node."
  }
}

run "retained_reference_rejects_unknown_app" {
  command = plan

  variables {
    oci_retained_references = {
      unknown = ["2026.2.19728"]
    }
  }

  expect_failures = [var.oci_retained_references]
}

run "versioned_volids_are_empty_when_shared_resources_are_disabled" {
  command = plan

  variables {
    manage_shared = false
  }

  assert {
    condition     = length(proxmox_oci_image.oci_ct_template_versioned) == 0
    error_message = "Disabling shared resource management must stage no versioned OCI archives."
  }

  assert {
    condition     = length(output.oci_template_volids["youtrack"].versioned) == 0
    error_message = "Versioned OCI volume IDs must be empty when shared resource management is disabled."
  }
}
