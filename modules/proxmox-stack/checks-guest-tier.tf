# Guest `tier` (deployment.schema.json guest_tier) names the OpenTofu state unit
# that owns the guest. The schema enforces the enum when desired state is
# edited; this check reports any other value at plan time.
check "guest_tier_values" {
  assert {
    condition = alltrue([
      for g in concat(values(var.containers), values(var.vms)) :
      g.tier == null || contains(["logging", "media", "ai", "infrastructure", "platform"], g.tier)
    ])
    error_message = "A guest tier must be one of logging, media, ai, infrastructure or platform."
  }
}
