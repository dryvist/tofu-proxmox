locals {
  homeassistant_containers = {
    for k, v in var.containers : k => v.vm_id
    if contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.homeassistant)
  }
}
