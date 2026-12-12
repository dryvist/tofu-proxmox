
# OpenBao Raft voter concentration (advisory).
#
# Raft tolerates losing voters, not losing HOSTS. OpenBao's own
# autopilot `failure_tolerance` counts servers and is blind to which node each
# voter sits on, so it reports healthy while one node quietly carries enough
# voters that losing it drops the cluster to exactly quorum — zero headroom,
# and the next voter loss seals it. This check is that blind spot made explicit.
#
# The arithmetic is unintuitive, so spell it out. For N voters quorum is
# floor(N/2)+1, and adding a single voter usually does NOT help, because it
# raises quorum in lockstep. With 3 voters concentrated on one node:
#
#   N=7  quorum 4  survivors 4  -> 4 > 4 false, no headroom
#   N=8  quorum 5  survivors 5  -> 5 > 5 false, no headroom (one added voter buys nothing)
#   N=9  quorum 5  survivors 6  -> 6 > 5 true, one voter of slack
#
# Note what that table is really saying: it holds the concentration fixed at 3
# and adds voters, which is the expensive way out. Spreading is the cheap way,
# and it inverts the conclusion — with voters over FOUR nodes instead of three,
# no node carries more than 2:
#
#   N=8 over 4 nodes  quorum 5  survivors 6  -> 6 > 5 true, one voter of slack
#
# So the same headroom the table only reaches at N=9 is available at N=8 simply
# by using a node that currently carries none. Reducing concentration beats
# adding voters; reach for a wider spread before a larger count.
#
# A hard limit is worth stating because it is not obvious and no voter count
# escapes it: surviving the loss of K of M nodes needs the remaining M-K nodes to
# hold a majority, so tolerating 2 of 4 is impossible (half is never a majority)
# and tolerating 4 requires M >= 9. Beyond one-node tolerance the answer is more
# nodes, or an out-of-band restore path — not more voters.
#
# Hard precondition, not the advisory `check` this started as: a failed check
# only WARNS (verified on the pinned OpenTofu 1.11 — the plan completes with
# exit 0), so a plan concentrating the secrets cluster's voters onto one node
# applied clean. The original fail-closed worry ("a hard error would block the
# very applies that fix the spread") does not hold for config-driven
# evaluation: the condition sees the PLANNED voter map, and a fix-the-spread
# plan has a healthy planned map. What a hard error does block is a plan whose
# desired end state is itself concentrated (e.g. evacuating a node without
# adding voters elsewhere in the same change) — which is the plan this exists
# to stop.
locals {
  llm_gpu_engine_running_count = length([
    for container in values(local.llm_gpu_engine_members) : container
    if container.started
  ])

  # The node each OpenBao voter lands on. node_name is optional on a container
  # and falls back to the stack default, exactly as the container resource does.
  openbao_voter_nodes = [
    for name, c in var.containers :
    coalesce(c.node_name, var.proxmox_node)
    if contains(coalesce(c.tags, []), "openbao")
  ]
  openbao_voter_count = length(local.openbao_voter_nodes)
  openbao_quorum      = floor(local.openbao_voter_count / 2) + 1
  # Voters still standing after losing the one node that carries the most of
  # them. concat([0], ...) keeps max() defined when there are no voters at all.
  openbao_voters_after_worst_node_loss = local.openbao_voter_count - max(concat([0], [
    for node in distinct(local.openbao_voter_nodes) :
    length([for n in local.openbao_voter_nodes : n if n == node])
  ])...)
}

resource "terraform_data" "llm_gpu_engine_pair_guard" {
  count = var.manage_shared ? 1 : 0

  input = var.llm_gpu_engine

  lifecycle {
    precondition {
      condition = length(local.llm_gpu_engine_members) == 0 || (
        length(local.llm_gpu_engine_members) >= 2 &&
        length(local.llm_gpu_engine_members) <= 3 &&
        length(distinct([for container in values(local.llm_gpu_engine_members) : container.llm_gpu_engine_identity])) == length(local.llm_gpu_engine_members) &&
        contains([for container in values(local.llm_gpu_engine_members) : container.llm_gpu_engine_identity], "llama_cpp") &&
        contains([for container in values(local.llm_gpu_engine_members) : container.llm_gpu_engine_identity], "vllm") &&
        (length(local.llm_gpu_engine_members) == 2 || contains([for container in values(local.llm_gpu_engine_members) : container.llm_gpu_engine_identity], "strata")) &&
        contains([for container in values(local.llm_gpu_engine_members) : container.llm_gpu_engine_identity], var.llm_gpu_engine) &&
        length(distinct([for container in values(local.llm_gpu_engine_members) : container.vm_id])) == length(local.llm_gpu_engine_members) &&
        length(distinct([for container in values(local.llm_gpu_engine_members) : container.node_name])) == 1 &&
        length(local.llm_gpu_engine_legacy_members) <= 1 &&
        alltrue([
          for container in values(local.llm_gpu_engine_members) :
          container.started == (container.llm_gpu_engine_identity == var.llm_gpu_engine) &&
          container.start_on_boot == container.started
        ]) &&
        local.llm_gpu_engine_running_count == 1
      )
      error_message = "The GPU serving set must contain one llama_cpp and one vllm guest, with at most one strata guest, on one node; only the selected engine may start and boot."
    }
  }
}

resource "terraform_data" "llm_gpu_strata_exclusive_guard" {
  count = var.manage_shared ? 1 : 0

  input = var.llm_gpu_engine

  lifecycle {
    precondition {
      condition = var.llm_gpu_engine != "strata" || (
        local.llm_gpu_engine_pair_present &&
        length([
          for container in values(local.containers_with_engine_runtime) : container
          if coalesce(container.node_name, var.proxmox_node) == local.llm_gpu_engine_pair_node && container.started
        ]) == 1 &&
        length([
          for container in values(local.containers_with_engine_runtime) : container
          if coalesce(container.node_name, var.proxmox_node) == local.llm_gpu_engine_pair_node &&
          container.started && container.llm_gpu_engine_identity == "strata"
        ]) == 1
      )
      error_message = "Selecting strata requires exactly one started container on its node, and it must be the selected strata guest."
    }
  }
}

resource "terraform_data" "langfuse_clickhouse_placement_guard" {
  count = var.manage_shared ? 1 : 0

  input = {
    langfuse   = local.langfuse_container_ids
    clickhouse = local.clickhouse_container_ids
  }

  lifecycle {
    precondition {
      condition = (
        (length(local.langfuse_container_ids) == 0 && length(local.clickhouse_container_ids) == 0) ||
        (
          length(local.langfuse_container_ids) == 1 &&
          length(local.clickhouse_container_ids) == 1 &&
          try(var.containers[one(keys(local.langfuse_container_ids))].node_name, null) ==
          try(var.containers[one(keys(local.clickhouse_container_ids))].node_name, null)
        )
      )
      error_message = "Langfuse and ClickHouse must each have exactly one tagged container on the same Proxmox node; tagged containers: langfuse=[${length(local.langfuse_container_ids) == 0 ? "none" : join(", ", keys(local.langfuse_container_ids))}], clickhouse=[${length(local.clickhouse_container_ids) == 0 ? "none" : join(", ", keys(local.clickhouse_container_ids))}]."
    }
  }
}

# Deliberate degraded-window escape hatch: some maintenance plans legitimately
# WANT a temporarily concentrated end state (e.g. evacuating a node's voters
# before its rebuild, with the respread landing in a later apply). Setting this
# acknowledges, for this run, that losing one node may leave the OpenBao
# cluster at or below Raft quorum — a sealed secrets cluster, not a degraded
# one. Default false; set per-run (TF_VAR_...) for the window and unset after.
# This is an acknowledgement on top of a hard failure, never a return to
# advisory severity.
variable "openbao_accept_quorum_loss_on_node_failure" {
  description = "Acknowledge that the planned OpenBao voter placement may not survive a one-node loss (cluster at or below Raft quorum). Only for a deliberate degraded maintenance window; default false."
  type        = bool
  default     = false
}

# terraform_data is a provider-less plan-time anchor: its precondition is the
# assertion, evaluated against the planned voter map on every plan/apply.
resource "terraform_data" "openbao_voter_spread_guard" {
  count = var.manage_shared ? 1 : 0

  input = local.openbao_voters_after_worst_node_loss

  lifecycle {
    precondition {
      condition = (
        var.openbao_accept_quorum_loss_on_node_failure ||
        local.openbao_voter_count == 0 ||
        local.openbao_voters_after_worst_node_loss > local.openbao_quorum
      )
      error_message = "OpenBao Raft voter concentration: ${local.openbao_voter_count} voters need a quorum of ${local.openbao_quorum}, but losing the single node carrying the most of them leaves only ${local.openbao_voters_after_worst_node_loss}. Spread voters over more nodes until a one-node loss leaves at least one voter above quorum. Adding one voter typically does not help — it raises quorum too. For a DELIBERATE degraded maintenance window only, set openbao_accept_quorum_loss_on_node_failure = true to acknowledge that a one-node loss may seal the cluster."
    }
  }
}
