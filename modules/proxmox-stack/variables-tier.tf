variable "guests_tiers" {
  description = "Guest tiers owned by this module instance. Null keeps every guest in scope."
  type        = list(string)
  default     = null

  validation {
    condition = var.guests_tiers == null || alltrue([
      for t in coalesce(var.guests_tiers, []) : contains(["logging", "media", "ai", "infrastructure", "platform"], t)
    ])
    error_message = "guests_tiers must be null or a list of logging, media, ai, infrastructure or platform."
  }
}

variable "manage_shared" {
  description = "Whether this module instance owns shared infrastructure resources."
  type        = bool
  default     = true
}

locals {
  tier_containers = {
    for name, container in var.containers : name => container
    if var.guests_tiers == null ? true : contains(var.guests_tiers, try(container.tier, null) == null ? "" : container.tier)
  }

  tier_vms = {
    for name, vm in var.vms : name => vm
    if var.guests_tiers == null ? true : contains(var.guests_tiers, try(vm.tier, null) == null ? "" : vm.tier)
  }
}
