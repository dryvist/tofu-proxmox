variable "homeassistant_containers" {
  description = "Map of container names to IDs for the homeassistant tag."
  type        = map(number)
  default     = {}
}
