# Both inventory publishers validate the same content and stay in sync.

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
mock_provider "vault" {}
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
    mac_address = "00:00:5E:00:53:C8"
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
  proxmox_ssh_private_key = "-----BEGIN OPENSSH PRIVATE KEY-----\ntest\n-----END OPENSSH PRIVATE KEY-----"
  # Keep every fixture VLAN distinct inside the documentation ranges. Splunk
  # uses host 200, so its siem subnet remains the full /24.
  network_cidrs = {
    for index, name in sort(keys(var.vlan_ids)) : name => name == "siem" ? "192.0.2.0/24" : cidrsubnet("198.51.100.0/24", 4, index)
  }
}

run "inventory_published_to_openbao_kv" {
  command = plan

  assert {
    condition     = vault_kv_secret_v2.ansible_inventory.mount == "config"
    error_message = "The inventory KV secret must use the default config mount."
  }

  assert {
    condition     = vault_kv_secret_v2.ansible_inventory.name == "iac/proxmox"
    error_message = "The inventory KV secret must use the default iac/proxmox name."
  }

  assert {
    condition     = jsondecode(vault_kv_secret_v2.ansible_inventory.data_json).json == aws_s3_object.ansible_inventory.content
    error_message = "OpenBao KV must contain the same encoded JSON inventory as the RustFS object."
  }

  assert {
    condition     = length(toset(values(var.network_cidrs))) == length(var.network_cidrs)
    error_message = "Each fixture VLAN must use a distinct documentation CIDR."
  }
}

run "targeted_s3_publish_includes_openbao_gate" {
  command = plan
  plan_options { target = [aws_s3_object.ansible_inventory] }

  variables {
    proxmox_ct_template_debian = ""
  }

  # OpenTofu reports the failed lifecycle condition on its owner, not on a
  # dependent resource. Targeting S3 proves its graph includes this KV gate.
  expect_failures = [vault_kv_secret_v2.ansible_inventory]
}
