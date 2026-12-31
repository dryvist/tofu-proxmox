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
    mac_address = null
    tiered_disks = {
      fast = { datastore_id = "fast-example", interface = "virtio2", size = 1024, backup = true }
      bulk = { datastore_id = "bulk-example", interface = "virtio3", size = 2048, backup = false }
    }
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
  network_cidrs           = { for name, id in var.vlan_ids : name => "10.0.${id}.0/24" }
  domain                  = "example.test"
  nodes                   = { node-example = { role = "node-1" } }
}

run "icons_is_private_and_accepts_only_ingress" {
  command = plan

  variables {
    public_ingress = { domain = "public.example" }
    containers = {
      edge-a = { vm_id = 101, group = "proxmox", node_name = "node-example", vlan = "mgmt", tags = ["ingress"] }
      edge-b = { vm_id = 102, group = "proxmox", node_name = "node-example", vlan = "mgmt", tags = ["ingress"] }
      icons  = { vm_id = 605100, group = "productivity", node_name = "node-example", vlan = "apps", hostname = "icons", dhcp = true, tags = ["icons"] }
    }
  }

  assert {
    condition = length([
      for r in output.ansible_inventory.ingress : r if
      r.name == "icons" && r.hostname == "icons" && r.ip == local.container_address["icons"] &&
      r.port == 3000 && !r.sso && !r.ui && !r.public && r.public_fqdn == null
    ]) == 1
    error_message = "Icons must route privately to the Iconify API without SSO or a dashboard tile."
  }

  assert {
    condition = (
      local.icons_container_ids["icons"] == 605100 &&
      length(module.firewall.icons_ingress_rules) == 1 &&
      alltrue([for rule in module.firewall.icons_ingress_rules :
        rule.type == "in" && rule.action == "ACCEPT" && rule.proto == "tcp" && rule.dport == "3000" &&
        rule.source == join(",", [local.container_address["edge-a"], local.container_address["edge-b"]])
      ])
    )
    error_message = "Only the ingress guests may reach TCP 3000."
  }
}
