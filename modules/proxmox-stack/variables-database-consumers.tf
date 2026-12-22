variable "database_consumers" {
  description = "Non-secret database consumer catalog projection. Each cluster names a PostgreSQL guest key; each source_area resolves through network_cidrs or isolated_networks."
  type = list(object({
    name        = string
    cluster     = string
    source_area = string
  }))
  default = []
}

variable "isolated_networks" {
  description = "Isolated networks by name. They reach declared databases and the Linux syslog frontend here; they are never part of the internal networks."
  type        = map(object({ cidr = string }))
  default     = {}
}
