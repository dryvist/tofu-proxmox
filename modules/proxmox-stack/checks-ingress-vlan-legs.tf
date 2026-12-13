# Extra VLAN legs are an ingress-only feature: the first NIC always uses the
# container's own vlan, and each additional leg must name a VLAN that both
# network_cidrs and vlan_ids define. Kept beside the other plan-time guards
# because var.containers is at the shared file-size limit.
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
              contains(coalesce(try(v.tags, null), []), "ingress") &&
              contains(keys(var.network_cidrs), ni.vlan) &&
              contains(keys(var.vlan_ids), ni.vlan)
            )
            if index > 0 && ni.vlan != null
          ])
        )
      ])
      error_message = "The first network interface must omit vlan; additional VLAN interfaces require the ingress tag and a vlan key present in network_cidrs and vlan_ids."
    }
  }
}
