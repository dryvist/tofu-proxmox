variable "database_consumers" {
  description = "Non-secret database consumer catalog projection used to add PostgreSQL source-area rules to the named cluster guest."
  type = list(object({
    name        = string
    cluster     = string
    source_area = string
  }))
  default = []
}
