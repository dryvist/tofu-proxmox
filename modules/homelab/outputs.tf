# The stack's outputs, unchanged; descriptions mirror
# modules/proxmox-stack/outputs.tf.
output "vm_ssh_public_key" {
  description = "SSH public key used for VMs and containers"
  value       = module.stack.vm_ssh_public_key
}

output "vm_ssh_key_file" {
  description = "Deprecated: remote Terrakube execution uses key content, not a workstation path"
  value       = module.stack.vm_ssh_key_file
}

output "pools" {
  description = "Created resource pools"
  value       = module.stack.pools
}

output "cloud_init_file_id" {
  description = "Cloud-init configuration file ID"
  value       = module.stack.cloud_init_file_id
}

output "storage_validated" {
  description = "Confirms storage data sources are loaded"
  value       = module.stack.storage_validated
}

output "vms" {
  description = "Created VMs information"
  value       = module.stack.vms
}

output "containers" {
  description = "Created containers information"
  value       = module.stack.containers
}

output "container_network_info" {
  description = "Container network interface information"
  value       = module.stack.container_network_info
}

output "oci_template_volids" {
  description = "Stable and versioned OCI template volume IDs for app upgrades"
  value       = module.stack.oci_template_volids
}

output "acme_certificates" {
  description = "ACME certificates information"
  value       = module.stack.acme_certificates
}

output "acme_accounts" {
  description = "ACME accounts information"
  value       = module.stack.acme_accounts
}

output "acme_dns_plugins" {
  description = "DNS plugins for ACME validation"
  value       = module.stack.acme_dns_plugins
  sensitive   = true
}

output "ansible_inventory" {
  description = "Structured inventory for Ansible consumption"
  value       = module.stack.ansible_inventory
}

output "inventory_parts" {
  description = "The inventory parts read for excluded groups, with the time their live facts last changed"
  value       = module.stack.inventory_parts
}

output "rack_servers" {
  description = "Rack-server identity and inventory grouping"
  value       = module.stack.rack_servers
  sensitive   = true
}

output "public_routes" {
  description = "Ingress rows that public ingress publishes"
  value       = module.stack.public_routes
}

# The caller configures providers and import blocks from these.
output "deployment" {
  description = "The decoded desired state"
  value       = local.deployment
}

output "public_ingress" {
  description = "Public ingress settings of the desired state. Null when public ingress is off."
  value       = local.public_ingress
}

output "guest_groups" {
  description = "Groups whose guests this instance owns"
  value       = module.stack.guest_groups
}

output "containers_desired" {
  description = "Declared and generated containers of the desired state, before the group selection"
  value       = local.containers
}

output "node_service_containers" {
  description = "Containers generated from node_services"
  value       = local.node_service_containers
}

# Guards run as an output's precondition so no resource sits between the body
# and its consumers; a failed guard fails the plan hard, on every run, from
# either source. Never a `check` block: a failed check only WARNS (verified
# on the pinned OpenTofu 1.11 — the plan completes with exit 0).
output "deployment_validated" {
  value       = local.desired_state_etag
  description = "The desired-state object's own freshness marker."

  precondition {
    # Deployment contract: a truncated or half-written object would otherwise
    # proceed to plan the destruction of every guest it no longer mentions.
    condition = (
      try(length(jsondecode(local.deployment_body).containers), 0) > 0 &&
      try(length(jsondecode(local.deployment_body).nodes), 0) > 0 &&
      try(length(jsondecode(local.deployment_body).pools), 0) > 0 &&
      try(jsondecode(local.deployment_body).proxmox_node, "") != "" &&
      try(jsondecode(local.deployment_body).domain, "") != "" &&
      try(length(jsondecode(local.deployment_body).network_cidrs), 0) > 0 &&
      try(jsondecode(local.deployment_body).vm_ssh_public_key, "") != ""
    )
    error_message = "The deployment object (local deployment.json or the RustFS fallback) must contain non-empty containers, nodes, pools, proxmox_node, domain, network_cidrs, and vm_ssh_public_key before a plan can run. An empty or truncated object would otherwise plan the destruction of every guest it no longer mentions."
  }

  precondition {
    # A node_services per_node key that is not a key of `nodes` does not error:
    # the generator's `contains(keys(per_node), node_name)` filter simply skips
    # it, so the instance is SILENTLY DROPPED from the plan — the plan looks
    # fine, the guest just never exists. JSON Schema cannot express this
    # cross-sibling constraint.
    condition = alltrue([
      for service_name, tmpl in try(jsondecode(local.deployment_body).node_services, {}) :
      length(setsubtract(keys(try(tmpl.per_node, {})), keys(try(jsondecode(local.deployment_body).nodes, {})))) == 0
    ])
    error_message = format(
      "node_services placement names node keys that do not exist in `nodes` — those instances would be silently dropped from the plan, not errored: %s. Fix the per_node key or add the node to `nodes`.",
      join("; ", [
        for service_name, tmpl in try(jsondecode(local.deployment_body).node_services, {}) :
        format(
          "template %q -> unknown node key(s) %s (known: %s)",
          service_name,
          jsonencode(setsubtract(keys(try(tmpl.per_node, {})), keys(try(jsondecode(local.deployment_body).nodes, {})))),
          jsonencode(keys(try(jsondecode(local.deployment_body).nodes, {}))),
        )
        if length(setsubtract(keys(try(tmpl.per_node, {})), keys(try(jsondecode(local.deployment_body).nodes, {})))) > 0
      ]),
    )
  }

  precondition {
    # ha_replication_target names the ONLY node a guest may be relocated to on
    # node loss, so a value that is not a real node, or that names the guest's
    # own home node, is worse than leaving it unset: it produces a relocation
    # target that holds no copy of the guest's data. The guest then fails to
    # start there and latches in an error state, on the one occasion the whole
    # mechanism exists for. Neither case can be expressed in JSON Schema, and
    # neither errors on its own — the consumer just builds a broken pair.
    condition = length([
      for guest_key, guest in merge(
        try(jsondecode(local.deployment_body).containers, {}),
        try(jsondecode(local.deployment_body).vms, {}),
      ) : guest_key
      if try(guest.ha_replication_target, null) != null && (
        !contains(keys(try(jsondecode(local.deployment_body).nodes, {})), guest.ha_replication_target) ||
        guest.ha_replication_target == try(guest.node_name, "")
      )
    ]) == 0
    error_message = format(
      "ha_replication_target must name a node in `nodes` that is NOT the guest's own node_name. Offending guests: %s. Known nodes: %s.",
      jsonencode([
        for guest_key, guest in merge(
          try(jsondecode(local.deployment_body).containers, {}),
          try(jsondecode(local.deployment_body).vms, {}),
        ) : format("%s -> %q (home %q)", guest_key, guest.ha_replication_target, try(guest.node_name, ""))
        if try(guest.ha_replication_target, null) != null && (
          !contains(keys(try(jsondecode(local.deployment_body).nodes, {})), guest.ha_replication_target) ||
          guest.ha_replication_target == try(guest.node_name, "")
        )
      ]),
      jsonencode(keys(try(jsondecode(local.deployment_body).nodes, {}))),
    )
  }

  precondition {
    # Exactly one node may carry a given cluster role. Two claimants make the
    # consumer's "the node that does X" lookup pick one arbitrarily and stay
    # quiet about it; zero claimants make it resolve to nothing, which is the
    # failure mode of the environment-variable scheme this replaced.
    condition = length([
      for role in ["storage"] : role
      if length([
        for node_key, node in try(jsondecode(local.deployment_body).nodes, {}) : node_key
        if contains(try(node.cluster_roles, []), role)
      ]) != 1
    ]) == 0
    error_message = format(
      "each cluster role must be claimed by exactly one node in `nodes`. Claimants: %s.",
      jsonencode({
        for role in ["storage"] : role => [
          for node_key, node in try(jsondecode(local.deployment_body).nodes, {}) : node_key
          if contains(try(node.cluster_roles, []), role)
        ]
      }),
    )
  }

  precondition {
    # Object-form OpenBao peers name a vm_id, not an ordinal suffix. The bound
    # depends on vm_id_base, so the schema cannot state it.
    condition = length(local.openbao_bad_vm_ids) == 0
    error_message = format(
      "OpenBao object placement items need vm_id above vm_id_base (%d), and vm_id - vm_id_base from 2 to 254. Offending vm_ids: %s.",
      local.openbao_vm_id_base,
      jsonencode(local.openbao_bad_vm_ids),
    )
  }
}
