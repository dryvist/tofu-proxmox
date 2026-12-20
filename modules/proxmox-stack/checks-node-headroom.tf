# Node headroom law, per-guest ceiling (plan time).
#
# No guest takes more than half of a node's cores or RAM. A node opts in by
# declaring `guest_max` (variables-infrastructure.tf), the largest single guest
# it accepts; nodes without it are not judged, so a node is brought under the
# law one at a time as its guests are sized to fit.
#
# The 25% RAM reserve is node_memory_capacity_guard (checks-node-memory.tf)
# with memory_budget_mb set to 75% of the node's RAM.
# CPU is compressible, so there is no plan-time sum of cores: a guest's CPU is
# bounded by its cpu_limit and shared by cpu_units, and node CPU headroom is read
# back from monitoring after an apply.
#
# A precondition, never a `check` block: a failed check only warns.
locals {
  headroom_guests = merge(
    { for k, g in var.containers : "ct:${k}" => { node = g.node_name, cores = max(coalesce(g.cpu_limit, g.cpu_cores), module.caps.cpu_profiles[g.cpu_profile].min_cores), mb = g.memory_dedicated } },
    { for k, g in var.vms : "vm:${k}" => { node = g.node_name, cores = coalesce(g.cpu_limit, g.cpu_cores), mb = g.memory_dedicated } },
    { "splunk_vm" = { node = var.splunk_node_name, cores = var.splunk_cpu_cores, mb = var.splunk_memory } },
  )

  headroom_ceiling = { for node, cfg in var.nodes : node => cfg.guest_max if cfg.guest_max != null }

  # HCL does not short-circuit, so the size reads use try() to stay valid for a
  # node that declares no ceiling; the contains() test is what excludes it.
  headroom_oversized_guests = sort([
    for name, g in local.headroom_guests : format(
      "%s on %s (%s cores, %d MiB)", name, g.node, g.cores, g.mb
    )
    if contains(keys(local.headroom_ceiling), g.node) && (
      g.cores > try(local.headroom_ceiling[g.node].cpu_cores, 0) ||
      g.mb > try(local.headroom_ceiling[g.node].memory_mb, 0)
    )
  ])
}

resource "terraform_data" "node_headroom_guard" {
  count = var.manage_shared ? 1 : 0

  input = local.headroom_oversized_guests

  lifecycle {
    precondition {
      condition     = length(local.headroom_oversized_guests) == 0
      error_message = "A guest exceeds its node's guest_max: ${join("; ", local.headroom_oversized_guests)}. Lower cpu_limit or memory_dedicated, or place it on a larger node."
    }
  }
}
