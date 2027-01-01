variable "guest_groups" {
  description = "Groups whose guests this instance owns, except excluded_guest_groups. Null means every group."
  type        = list(string)
  default     = null
}

variable "excluded_guest_groups" {
  description = "Groups whose guests another instance owns. The full guest maps stay available for references."
  type        = list(string)
  default     = []
  nullable    = false
}

variable "manage_shared" {
  description = "Whether this module instance owns shared infrastructure resources."
  type        = bool
  default     = true
}

variable "manage_firewall" {
  description = "Whether this instance owns the security groups and the cluster and node firewall. Null means the same as manage_shared. The rules of a guest stay with the guest."
  type        = bool
  default     = null
}

locals {
  splunk_vm_group = "observability"

  groups_in_scope = setsubtract(
    var.guest_groups == null ? module.groups.names : var.guest_groups,
    var.excluded_guest_groups,
  )

  scoped_containers   = { for k, v in var.containers : k => v if contains(local.groups_in_scope, coalesce(v.group, "none")) }
  scoped_vms          = { for k, v in var.vms : k => v if contains(local.groups_in_scope, coalesce(v.group, "none")) }
  splunk_vm_in_scope  = contains(local.groups_in_scope, local.splunk_vm_group)
  publishes_inventory = var.guest_groups == null
}
