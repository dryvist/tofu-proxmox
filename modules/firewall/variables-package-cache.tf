variable "package_cache_destinations" {
  description = "Cache guest VLAN networks allowed from the package-cache clients, derived from the tagged guests that supply the published cache URLs."
  type        = list(string)
  default     = []
}

variable "image_cache_destinations" {
  description = "Image cache guest VLAN networks allowed from the package-cache clients, derived from the guests tagged registry."
  type        = list(string)
  default     = []
}
