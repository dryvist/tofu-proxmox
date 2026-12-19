# Critical guests receive twice the standard CPU weight on a busy node, but may
# not hold more than half of any node's CPU weight. Containers and VMs are
# counted separately because Proxmox schedules /lxc and /qemu.slice separately.
# This gives critical guests priority without letting them take over a node.
#
# A precondition, never a `check` block: a failed check only warns.
module "caps" {
  source = "../guest-caps"
}

locals {
  cpu_profile_node_weights = merge(
    {
      for node in distinct([for guest in values(var.containers) : guest.node_name]) : "containers:${node}" => {
        kind = "containers"
        node = node
        critical_guest_names = sort([
          for name, guest in var.containers : name
          if guest.node_name == node && guest.cpu_profile == "critical"
        ])
        share = sum(concat([0], [
          for guest in values(var.containers) : coalesce(guest.cpu_units, module.caps.cpu_profiles[guest.cpu_profile].cpu_units)
          if guest.node_name == node && guest.cpu_profile == "critical"
          ])) / sum(concat([0], [
          for guest in values(var.containers) : coalesce(guest.cpu_units, module.caps.cpu_profiles[guest.cpu_profile].cpu_units)
          if guest.node_name == node
        ]))
      }
    },
    {
      for node in distinct([for guest in values(var.vms) : guest.node_name]) : "vms:${node}" => {
        kind = "VMs"
        node = node
        critical_guest_names = sort([
          for name, guest in var.vms : name
          if guest.node_name == node && guest.cpu_profile == "critical"
        ])
        share = sum(concat([0], [
          for guest in values(var.vms) : coalesce(guest.cpu_units, module.caps.cpu_profiles[guest.cpu_profile].cpu_units)
          if guest.node_name == node && guest.cpu_profile == "critical"
          ])) / sum(concat([0], [
          for guest in values(var.vms) : coalesce(guest.cpu_units, module.caps.cpu_profiles[guest.cpu_profile].cpu_units)
          if guest.node_name == node
        ]))
      }
    }
  )

  cpu_profile_violations = sort([
    for weight in values(local.cpu_profile_node_weights) : format(
      "%s %s: %.1f%% of CPU weight (critical guests: %s)",
      weight.node,
      weight.kind,
      weight.share * 100,
      join(", ", weight.critical_guest_names)
    )
    if weight.share > module.caps.critical_max_weight_share
  ])
}

resource "terraform_data" "cpu_profile_guard" {
  count = var.manage_shared ? 1 : 0

  input = local.cpu_profile_violations

  lifecycle {
    precondition {
      condition     = length(local.cpu_profile_violations) == 0
      error_message = "Critical guests may hold at most ${module.caps.critical_max_weight_share * 100}% of CPU weight per node and guest kind. Offending node shares: ${join("; ", local.cpu_profile_violations)}. Reduce critical cpu_units or add standard guests to the same node."
    }
  }
}
