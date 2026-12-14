# Resolve each container NIC and its initialization address in one place. The
# first NIC keeps the existing container VLAN, DHCP/MAC behavior, IP and gateway;
# a NIC with an explicit extra VLAN is static and receives no gateway or MAC.
locals {
  container_network_interfaces = {
    for k, v in var.containers : k => [
      for index, ni in v.network_interfaces : merge(ni, {
        vlan_id     = lookup(var.vlan_ids, ni.vlan != null ? ni.vlan : v.vlan, null)
        mac_address = index == 0 && try(v.dhcp, false) ? local.container_mac[k] : null
        # OCI images have no DHCP client; PVE's host-managed DHCP mode is only
        # needed for the primary NIC, never for a static extra VLAN leg.
        host_managed = index == 0 && try(v.dhcp, false) && try(v.os_type, null) == "unmanaged" ? true : null
      })
    ]
  }

  container_ip_configs = {
    for k, v in var.containers : k => [
      for index, ni in v.network_interfaces : {
        ipv4_address = index == 0 ? local.container_ipv4[k] : (
          ni.vlan != null ? nonsensitive(
            "${cidrhost(var.network_cidrs[ni.vlan], ni.host_octet != null ? ni.host_octet : 7 + lookup(local.ingress_container_indices, k, 0))}/${split("/", var.network_cidrs[ni.vlan])[1]}"
          ) : (try(v.dhcp, false) ? "dhcp" : null)
        )
        ipv4_gateway = index == 0 ? local.container_gateway[k] : null
      }
    ]
  }

  # Host-form addresses for inventory consumers. The primary interface keeps
  # local.container_address (including its DNS-first FQDN behavior); explicit
  # extra VLAN interfaces publish their deterministic host address without a
  # prefix, and unaddressed secondary NICs do not create a leg entry.
  container_interface_addresses = {
    for k, v in var.containers : k => [
      for index, ni in v.network_interfaces : index == 0 ? local.container_address[k] : (
        ni.vlan != null ? nonsensitive(
          cidrhost(var.network_cidrs[ni.vlan], ni.host_octet != null ? ni.host_octet : 7 + lookup(local.ingress_container_indices, k, 0))
        ) : (try(v.dhcp, false) ? local.container_address[k] : null)
      )
    ]
  }
}
