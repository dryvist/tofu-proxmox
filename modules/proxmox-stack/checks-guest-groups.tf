# The group of a guest decides which instance owns it. The preconditions live on
# an output so the container variables stay under the file-size limit.
output "guest_groups" {
  description = "Groups whose guests this instance owns."
  value       = local.groups_in_scope

  precondition {
    condition     = length(setsubtract(concat(coalesce(var.guest_groups, []), var.excluded_guest_groups), module.groups.names)) == 0
    error_message = "guest_groups and excluded_guest_groups may name only groups of the shared list."
  }

  # An HA anti-affinity rule is one cluster object, so all members of a group
  # must belong to the same instance; a split group would drop or clash.
  precondition {
    condition = alltrue([
      for affinity in distinct([
        for v in values(var.containers) : v.ha_affinity_group
        if try(v.ha, false) && try(v.ha_affinity_group, null) != null
        ]) : length(distinct([
          for k, v in var.containers : contains(keys(local.scoped_containers), k)
          if try(v.ha, false) && try(v.ha_affinity_group, null) == affinity
      ])) == 1
    ])
    error_message = "Every member of an HA affinity group must be in this instance's scope, or none."
  }
}
