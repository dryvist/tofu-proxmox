locals {
  # Every Immich component guest: server, machine learning and Valkey.
  immich_container_ids = {
    for k, v in var.containers : k => v.vm_id
    if length(setintersection(
      toset(coalesce(try(v.tags, null), [])),
      toset([local.firewall_container_tags.immich, local.firewall_container_tags.immich_ml, local.firewall_container_tags.immich_valkey]),
    )) > 0
  }
}
