# Guest `tier` (deployment.schema.json guest_tier) names the OpenTofu state unit
# that owns the guest. The precondition fails the plan on any other value; it
# lives on an output so the container variables stay under the file-size limit.
output "guest_tiers" {
  description = "Owning tier of every container and VM, keyed by guest name (null when unset)."
  value = merge(
    { for k, v in var.containers : k => v.tier },
    { for k, v in var.vms : k => v.tier },
  )

  precondition {
    condition = alltrue([
      for g in concat(values(var.containers), values(var.vms)) :
      g.tier == null || contains(["logging", "media", "ai", "infrastructure", "platform"], g.tier)
    ])
    error_message = "A guest tier must be one of logging, media, ai, infrastructure or platform."
  }

  # A tier unit (scoped, no shared resources) publishes only its own guests,
  # so it must not overwrite the base inventory object the shared instance owns.
  precondition {
    condition     = var.manage_shared || var.guests_tiers == null || var.inventory_key != "ansible_inventory.json"
    error_message = "A tier unit scoped by guests_tiers without shared resources must set its own inventory_key."
  }

  # An HA anti-affinity rule is one cluster object, so all members of a group
  # must belong to the same instance; a split group would drop or clash.
  precondition {
    condition = alltrue([
      for group in distinct([
        for v in values(var.containers) : v.ha_affinity_group
        if try(v.ha, false) && try(v.ha_affinity_group, null) != null
        ]) : length(distinct([
          for k, v in var.containers : contains(keys(local.tier_containers), k)
          if try(v.ha, false) && try(v.ha_affinity_group, null) == group
      ])) == 1
    ])
    error_message = "Every member of an HA affinity group must be in this instance's tier scope, or none."
  }
}
