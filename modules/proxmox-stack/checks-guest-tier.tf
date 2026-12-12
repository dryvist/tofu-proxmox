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
}
