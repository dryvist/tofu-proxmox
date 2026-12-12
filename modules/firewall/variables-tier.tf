variable "manage_shared" {
  description = "Whether this firewall module instance owns cluster and node firewall resources."
  type        = bool
  default     = true
}

variable "container_ids_in_scope" {
  description = "Container VM IDs whose per-guest firewall resources this module instance owns; null keeps all containers in scope."
  type        = set(string)
  default     = null
}

variable "vm_ids_in_scope" {
  description = "VM IDs whose per-guest firewall resources this module instance owns; null keeps all VMs in scope."
  type        = set(string)
  default     = null
}
