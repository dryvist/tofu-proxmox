# ingress-public.tf: every route is published on the public domain behind
# Access unless its row opts out, admin planes and source-limited rows stay
# private, and the two unsafe combinations fail the plan.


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

variables {
  network_cidrs           = { for name, id in var.vlan_ids : name => "192.168.${id}.0/24" }
  vm_ssh_public_key       = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAITestKeyData test@test"
  proxmox_user            = "root"
  proxmox_ssh_private_key = "-----BEGIN OPENSSH PRIVATE KEY-----\ntest\n-----END OPENSSH PRIVATE KEY-----"
  domain                  = "example.com"
  containers = {
    authelia = {
      vm_id     = 998
      node_name = "test"
      vlan      = keys(var.vlan_ids)[0]
      dhcp      = true
      tags      = ["authelia"]
    }
  }
}

run "unset_publishes_nothing" {
  command = plan

  assert {
    condition     = output.public_routes == [] && alltrue([for r in output.ansible_inventory.ingress : r.public_fqdn == null])
    error_message = "Without public_ingress no route gets a public name."
  }
}

run "every_route_public_by_default" {
  command = plan
  variables {
    public_ingress = { domain = "pub.example" }
    containers = {
      authelia = { vm_id = 998, node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["authelia"] }
      homebox  = { vm_id = 999, node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["homebox"] }
    }
    nodes = { test = { role = "node-1" } }
    external_ingress = {
      nas    = { address = "nas.example.com", port = 5000, public = false }
      photos = { address = "photos.example.com", port = 2342 }
    }
  }

  assert {
    condition     = one([for r in output.public_routes : r if r.name == "homebox"]) == { name = "homebox", public_fqdn = "homebox.pub.example", path_prefix = null, access = true }
    error_message = "A table row is public on its internal hostname, behind Access, with no per-service setting."
  }

  assert {
    condition     = one([for r in output.ansible_inventory.ingress : r if r.name == "photos"]).public_fqdn == "photos.pub.example"
    error_message = "An external row is public by default too."
  }

  assert {
    condition     = length([for r in output.public_routes : r if contains(["nas", "authelia", "proxmox"], r.name)]) == 0
    error_message = "public = false and the admin-plane list keep a row off the public domain."
  }

  assert {
    condition     = output.ansible_inventory.public_ingress == { domain = "pub.example", origin_port = 8480 }
    error_message = "The inventory publishes the domain and the loopback port the tunnel forwards to."
  }

  assert {
    condition     = !issensitive(output.public_routes)
    error_message = "The Cloudflare module iterates these rows, so they must not be sensitive."
  }
}

run "access_off_needs_the_apps_own_login" {
  command = plan
  variables {
    public_ingress = { domain = "pub.example" }
    containers = {
      authelia = { vm_id = 998, node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["authelia"] }
    }
    external_ingress = {
      photos = { address = "photos.example.com", port = 2342, access = false }
    }
  }

  expect_failures = [output.public_routes]
}
