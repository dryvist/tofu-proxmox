variable "database_consumers" {
  description = "Non-secret database consumer catalog projection. Each cluster names a PostgreSQL guest key, and each source_area names a key in the deployment network_cidrs or isolated_networks map. Terrakube supplies this as TF_VAR_database_consumers; an empty list preserves the current firewall rules."
  type = list(object({
    name        = string
    cluster     = string
    source_area = string
  }))
  default = []

  validation {
    condition = alltrue([
      for consumer in var.database_consumers : can(regex("^[a-z_][a-z0-9_]{0,62}$", consumer.name))
    ])
    error_message = "Each database consumer name must match ^[a-z_][a-z0-9_]{0,62}$."
  }

  validation {
    condition     = length(distinct([for consumer in var.database_consumers : consumer.name])) == length(var.database_consumers)
    error_message = "Database consumer names must be unique."
  }
}
