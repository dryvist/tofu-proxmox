variable "immich_container_ids" {
  description = "Map of container names to IDs for the immich, immich-ml and immich-valkey tags."
  type        = map(number)
  default     = {}
}
