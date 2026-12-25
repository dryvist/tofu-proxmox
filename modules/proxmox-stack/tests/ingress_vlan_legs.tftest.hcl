# Per-VLAN ingress legs, VIP inventory, and router source/backend metadata.
# Every run plans with mocked providers and fixture-only network values.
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
  network_cidrs           = { for name, id in var.vlan_ids : name => "192.168.${id}.0/24" }
  domain                  = "example.test"
  nodes                   = { node-example = { role = "node-1" } }
}

run "two_ingress_nodes_publish_vlan_legs_and_local_first_router" {
  command = plan

  variables {
    containers = {
      "traefik-10" = {
        vm_id     = 101
        group     = "proxmox"
        node_name = "node-example"
        vlan      = "mgmt"
        tags      = ["terraform", "container", "ingress"]
        network_interfaces = [
          { name = "eth0" },
          { name = "eth1", vlan = "apps" },
        ]
      }
      "traefik-30" = {
        vm_id     = 107
        group     = "proxmox"
        node_name = "node-example"
        vlan      = "mgmt"
        tags      = ["terraform", "container", "ingress"]
        network_interfaces = [
          { name = "eth0" },
          { name = "eth1", vlan = "apps" },
        ]
      }
      "llm-router-fixture" = {
        vm_id            = 145
        group            = "proxmox"
        node_name        = "node-example"
        vlan             = "ai"
        memory_dedicated = 4096
        tags             = ["terraform", "container", "llm-router"]
      }
    }
  }

  assert {
    condition = (
      local.container_network_interfaces["traefik-10"][1].vlan_id == var.vlan_ids["apps"] &&
      local.container_network_interfaces["traefik-30"][1].vlan_id == var.vlan_ids["apps"] &&
      local.container_network_interfaces["traefik-10"][1].mac_address == null &&
      local.container_network_interfaces["traefik-30"][1].mac_address == null &&
      local.container_ip_configs["traefik-10"][1].ipv4_address == "${cidrhost("192.168.60.0/24", 7)}/24" &&
      local.container_ip_configs["traefik-10"][1].ipv4_gateway == null &&
      local.container_ip_configs["traefik-30"][1].ipv4_address == "${cidrhost("192.168.60.0/24", 8)}/24" &&
      local.container_ip_configs["traefik-30"][1].ipv4_gateway == null
    )
    error_message = "Extra ingress NICs must use their VLAN tag, have no MAC override or gateway, and receive sorted host 7/8 addresses."
  }

  assert {
    condition = output.ansible_inventory.ingress_vips_by_vlan == tomap({
      mgmt = cidrhost("192.168.5.0/24", 9)
      apps = cidrhost("192.168.60.0/24", 9)
    })
    error_message = "Each VLAN shared by all ingress containers must publish its host 9 VIP."
  }

  assert {
    condition = (
      output.ansible_inventory.ingress_legs["apps"]["traefik-10"] == {
        address   = cidrhost("192.168.60.0/24", 7)
        interface = "eth1"
      } &&
      output.ansible_inventory.ingress_legs["apps"]["traefik-30"] == {
        address   = cidrhost("192.168.60.0/24", 8)
        interface = "eth1"
      }
    )
    error_message = "The published extra-VLAN legs must carry each address and NIC name."
  }

  assert {
    condition = (
      contains(split(",", local.llm_router_trusted_src), cidrhost("192.168.60.0/24", 7)) &&
      contains(split(",", local.llm_router_trusted_src), cidrhost("192.168.60.0/24", 8))
    )
    error_message = "The router firewall sources must include both extra-VLAN ingress addresses."
  }

  assert {
    condition = (
      one([for route in output.ansible_inventory.ingress : route if route.name == "llm"]).local_first &&
      one([for route in output.ansible_inventory.ingress : route if route.name == "llm"]).backend_nodes == {
        (local.container_address["llm-router-fixture"]) = "node-example"
      }
    )
    error_message = "The llm route must request local-first ordering and publish every backend's node."
  }
}

run "single_nic_address_and_interface_input_remain_unchanged" {
  command = plan

  variables {
    containers = {
      "single-nic" = {
        vm_id     = 149
        group     = "proxmox"
        node_name = "node-example"
        vlan      = "mgmt"
      }
    }
  }

  assert {
    condition = (
      output.container_network_info["single-nic"].configured_interfaces == 1 &&
      length(local.container_network_interfaces["single-nic"]) == 1 &&
      local.container_network_interfaces["single-nic"][0].name == "eth0" &&
      local.container_network_interfaces["single-nic"][0].bridge == "vmbr0" &&
      local.container_network_interfaces["single-nic"][0].firewall == true &&
      local.container_network_interfaces["single-nic"][0].vlan == null &&
      local.container_network_interfaces["single-nic"][0].vlan_id == var.vlan_ids["mgmt"] &&
      local.container_network_interfaces["single-nic"][0].mac_address == null &&
      local.container_network_interfaces["single-nic"][0].host_managed == null &&
      length(local.container_ip_configs["single-nic"]) == 1 &&
      local.container_ip_configs["single-nic"][0].ipv4_address == "${cidrhost("192.168.5.0/24", 149)}/24" &&
      local.container_ip_configs["single-nic"][0].ipv4_gateway == cidrhost("192.168.5.0/24", 1)
    )
    error_message = "A single-NIC static container must retain its original NIC tag, address, and gateway inputs."
  }
}

run "non_ingress_container_cannot_declare_an_extra_vlan" {
  command = plan

  variables {
    containers = {
      "not-ingress" = {
        vm_id     = 121
        group     = "proxmox"
        node_name = "node-example"
        vlan      = "mgmt"
        network_interfaces = [
          { name = "eth0" },
          { name = "eth1", vlan = "apps" },
        ]
      }
    }
  }

  expect_failures = [terraform_data.ingress_vlan_legs_guard]
}

run "non_ingress_container_can_use_an_explicit_extra_vlan_host" {
  command = plan

  variables {
    containers = {
      "static-second-leg" = {
        vm_id     = 123
        group     = "proxmox"
        node_name = "node-example"
        vlan      = "mgmt"
        network_interfaces = [
          { name = "eth0" },
          { name = "eth1", vlan = "apps", host_octet = 7 },
        ]
      }
    }
  }

  assert {
    condition = (
      local.container_ip_configs["static-second-leg"][1].ipv4_address == "${cidrhost("192.168.60.0/24", 7)}/24" &&
      local.container_ip_configs["static-second-leg"][1].ipv4_gateway == null &&
      local.container_interface_addresses["static-second-leg"][1] == cidrhost("192.168.60.0/24", 7)
    )
    error_message = "An explicit extra VLAN host must produce a static address without a gateway."
  }
}

run "extra_vlan_host_octet_below_range_fails_guard" {
  command = plan

  variables {
    containers = {
      "invalid-second-leg" = {
        vm_id     = 124
        group     = "proxmox"
        node_name = "node-example"
        vlan      = "mgmt"
        network_interfaces = [
          { name = "eth0" },
          { name = "eth1", vlan = "apps", host_octet = 1 },
        ]
      }
    }
  }

  expect_failures = [terraform_data.ingress_vlan_legs_guard]
}

run "non_ingress_host_octet_overrides_the_default_address" {
  command = plan

  variables {
    containers = {
      "custom-second-leg" = {
        vm_id     = 125
        group     = "proxmox"
        node_name = "node-example"
        vlan      = "mgmt"
        network_interfaces = [
          { name = "eth0" },
          { name = "eth1", vlan = "apps", host_octet = 11 },
        ]
      }
    }
  }

  assert {
    condition = (
      local.container_ip_configs["custom-second-leg"][1].ipv4_address == "${cidrhost("192.168.60.0/24", 11)}/24" &&
      local.container_ip_configs["custom-second-leg"][1].ipv4_gateway == null &&
      local.container_interface_addresses["custom-second-leg"][1] == cidrhost("192.168.60.0/24", 11)
    )
    error_message = "An explicit host_octet must override the default host in both extra-leg address locals."
  }
}
