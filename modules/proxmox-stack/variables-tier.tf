variable "guests_tier" {
  description = "Guest tier owned by this module instance. Null keeps every guest in scope."
  type        = string
  default     = null

  validation {
    condition     = var.guests_tier == null || contains(["logging", "media", "ai", "infrastructure", "platform"], var.guests_tier)
    error_message = "guests_tier must be null or one of logging, media, ai, infrastructure or platform."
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
    if var.guests_tier == null || try(container.tier, null) == var.guests_tier
  }

  tier_vms = {
    for name, vm in var.vms : name => vm
    if var.guests_tier == null || try(vm.tier, null) == var.guests_tier
  }
}
