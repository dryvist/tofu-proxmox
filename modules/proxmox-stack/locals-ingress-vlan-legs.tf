# Per-VLAN ingress HA data. A VLAN is published only when every ingress
# container has a NIC on it, so every resulting VIP has a complete peer set.
locals {
  ingress_vlan_keys = sort(distinct(flatten([
    for k in local.ingress_container_keys : [
      for index, ni in local.container_network_interfaces[k] :
      ni.vlan != null ? ni.vlan : var.containers[k].vlan
    ]
  ])))

  ingress_shared_vlan_keys = [
    for vlan in local.ingress_vlan_keys : vlan
    if alltrue([
      for k in local.ingress_container_keys : contains([
        for ni in local.container_network_interfaces[k] :
        ni.vlan != null ? ni.vlan : var.containers[k].vlan
      ], vlan)
    ])
  ]

  ingress_vips_by_vlan = length(local.ingress_container_keys) > 1 ? {
    for vlan in local.ingress_shared_vlan_keys : vlan => nonsensitive(
      cidrhost(var.network_cidrs[vlan], local.ingress_vip_host)
    )
  } : {}

  ingress_legs = length(local.ingress_container_keys) > 1 ? {
    for vlan in local.ingress_shared_vlan_keys : vlan => {
      for k in local.ingress_container_keys : k => {
        address = [
          for index, ni in local.container_network_interfaces[k] : local.container_interface_addresses[k][index]
          if(ni.vlan != null ? ni.vlan : var.containers[k].vlan) == vlan
        ][0]
        interface = [
          for ni in local.container_network_interfaces[k] : ni.name
          if(ni.vlan != null ? ni.vlan : var.containers[k].vlan) == vlan
        ][0]
      }
    }
  } : {}
}
