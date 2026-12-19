variable "database_consumers" {
  description = "Non-secret database consumer catalog projection. Each cluster names a PostgreSQL guest key; each source_area resolves through network_cidrs."
  type = list(object({
    name        = string
    cluster     = string
    source_area = string
  }))
  default = []
}
