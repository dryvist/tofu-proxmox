variable "guests_tiers" {
  description = "Guest tiers owned by this module instance, except excluded_guests_tiers. Null includes every tier and unclassified guests."
  type        = list(string)
  default     = null

  validation {
    condition = var.guests_tiers == null || alltrue([
      for t in coalesce(var.guests_tiers, []) : contains(["logging", "media", "ai", "apps", "hermes", "infrastructure", "platform"], t)
    ])
    error_message = "guests_tiers must be null or a list of logging, media, ai, apps, hermes, infrastructure or platform."
  }
}

variable "excluded_guests_tiers" {
  description = "Guest tiers owned by another instance. Exclusion preserves unclassified guests and full guest maps for cross-tier references."
  type        = list(string)
  default     = []
  nullable    = false

  validation {
    condition = alltrue([
      for t in var.excluded_guests_tiers : contains(["logging", "media", "ai", "apps", "hermes", "infrastructure", "platform"], t)
    ])
    error_message = "excluded_guests_tiers must be a list of logging, media, ai, apps, hermes, infrastructure or platform."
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
    if(var.guests_tiers == null ? true : contains(var.guests_tiers, coalesce(container.tier, "unclassified"))) && !contains(var.excluded_guests_tiers, coalesce(container.tier, "unclassified"))
  }

  tier_vms = {
    for name, vm in var.vms : name => vm
    if(var.guests_tiers == null ? true : contains(var.guests_tiers, coalesce(vm.tier, "unclassified"))) && !contains(var.excluded_guests_tiers, coalesce(vm.tier, "unclassified"))
  }
}
