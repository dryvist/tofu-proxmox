# Proxmox HA for the guests that set ha = true. HA can move a guest to another node than the state
# records, see docs/INFRASTRUCTURE_NUMBERING.md.
locals {
  # Guests that opted in. Keyed by container key so the HA resource address is
  # stable across a VMID change.
  ha_containers = {
    for k, v in local.scoped_containers : k => v if try(v.ha, false)
  }

  # Negative-affinity groups: {group_name => [ct:vmid, ...]}. A group with a
  # single member is dropped — a one-member anti-affinity rule constrains
  # nothing and Proxmox rejects some degenerate forms outright.
  ha_affinity_members = {
    for group in distinct([
      for v in values(local.ha_containers) : v.ha_affinity_group
      if try(v.ha_affinity_group, null) != null
      ]) : group => sort([
      for v in values(local.ha_containers) : "ct:${v.vm_id}"
      if try(v.ha_affinity_group, null) == group
    ])
  }

  ha_affinity_rules = {
    for group, members in local.ha_affinity_members : group => members
    if length(members) > 1
  }
}

resource "proxmox_haresource" "containers" {
  for_each = local.ha_containers

  resource_id = "ct:${each.value.vm_id}"
  state       = "started"
  comment     = "Managed by OpenTofu — ${local.guest_hostname_containers[each.key]}"

  # Restart in place a few times before relocating: a relocation is what
  # desynchronises this repo's state, so it should be the second resort.
  max_restart  = 3
  max_relocate = 1

  # The guest must exist before HA can manage it.
  depends_on = [module.containers]
}

resource "proxmox_harule" "container_anti_affinity" {
  for_each = local.ha_affinity_rules

  rule      = "${each.key}-apart"
  type      = "resource-affinity"
  affinity  = "negative"
  resources = each.value
  comment   = "Managed by OpenTofu — keep ${each.key} members on separate nodes"

  # "The resources must already be managed by HA" — provider docs.
  depends_on = [proxmox_haresource.containers]
}
