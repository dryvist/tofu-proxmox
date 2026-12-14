# Extra VLAN legs are allowed for ingress containers or NICs with an explicit
# host_octet. The first NIC always uses the container VLAN; each leg must name a
# VLAN in both network_cidrs and vlan_ids. Kept here due to the variable file limit.
resource "terraform_data" "ingress_vlan_legs_guard" {
  count = var.manage_shared ? 1 : 0

  input = length(var.containers)

  lifecycle {
    precondition {
      condition = alltrue([
        for k, v in var.containers : (
          try(v.network_interfaces[0].vlan, null) == null &&
          alltrue([
            for index, ni in v.network_interfaces : (
              (contains(coalesce(try(v.tags, null), []), "ingress") || ni.host_octet != null) &&
              contains(keys(var.network_cidrs), ni.vlan) &&
              contains(keys(var.vlan_ids), ni.vlan)
            )
            if index > 0 && ni.vlan != null
          ])
        )
      ])
      error_message = "The first network interface must omit vlan; each additional VLAN interface requires the ingress tag or host_octet and a VLAN key in both network_cidrs and vlan_ids."
    }

    precondition {
      condition = alltrue([
        for v in values(var.containers) : alltrue([
          for index, ni in v.network_interfaces : (
            ni.host_octet == null ? true : (
              index > 0 &&
              ni.vlan != null &&
              ni.host_octet >= 2 &&
              ni.host_octet <= 254 &&
              floor(ni.host_octet) == ni.host_octet
            )
          )
        ])
      ])
      error_message = "host_octet must be an integer from 2 through 254 and may only be set on an extra VLAN interface."
    }
  }
}
