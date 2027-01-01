# Adopt guests that run on another node than the state records. See docs/INFRASTRUCTURE_NUMBERING.md.
locals {
  adopt_containers = [
    for key, container in local.deployment.containers : key
    if try(container.adopt, false) && contains(module.homelab.guest_groups, container.group)
  ]
}

import {
  for_each = toset(local.adopt_containers)

  to = module.homelab.module.stack.module.containers[0].proxmox_virtual_environment_container.containers[each.value]

  # The merged map also holds the generated containers; an unset node means the primary node.
  id = "${coalesce(try(local.containers[each.value].node_name, null), local.deployment.proxmox_node)}/${local.containers[each.value].vm_id}"
}

import {
  for_each = try(local.deployment.splunk_adopt, false) && contains(module.homelab.guest_groups, "observability") ? toset(["splunk"]) : toset([])

  to = module.homelab.module.stack.module.splunk_vm[0].proxmox_virtual_environment_vm.splunk_vm
  id = "${try(local.deployment.splunk_node_name, local.deployment.proxmox_node)}/${try(local.deployment.splunk_vm_id, 99)}"
}
