# One inventory for guests of several instances.
#
# An instance scoped to groups stores a part per group: what the provider reports
# about the live guests (id, node, pool, tags, MAC address, volume names). The
# instance that publishes the inventory reads the part of every group it leaves
# out. Every other field comes from the desired state, so a part changes only
# when its guests change.
locals {
  owned_containers = length(local.scoped_containers) > 0 ? module.containers[0].container_details : {}
  owned_splunk_vms = { for vm in module.splunk_vm : "splunk" => {
    vm_id      = vm.vm_id
    name       = vm.name
    ip_address = vm.ip_address # CIDR already stripped in module output
    disks      = vm.disks
  } }

  owned_parts = {
    for group in local.groups_in_scope : group => {
      containers = { for k, v in local.owned_containers : k => v if var.containers[k].group == group }
      vms        = { for k, v in module.vms.vm_details : k => v if var.vms[k].group == group }
      splunk_vms = { for k, v in local.owned_splunk_vms : k => v if local.splunk_vm_group == group }
    }
  }

  read_parts = [
    for part in values(data.vault_kv_secret_v2.inventory_part) : jsondecode(nonsensitive(part.data["json"]))
  ]

  container_facts = merge(local.owned_containers, [for part in local.read_parts : part.containers]...)
  vm_facts        = merge(module.vms.vm_details, [for part in local.read_parts : part.vms]...)
  splunk_vm_facts = merge(local.owned_splunk_vms, [for part in local.read_parts : part.splunk_vms]...)
}

resource "vault_kv_secret_v2" "inventory_part" {
  for_each = { for group, part in local.owned_parts : group => part if !local.publishes_inventory }

  mount     = var.inventory_kv_mount
  name      = "${var.inventory_kv_name}/${each.key}"
  data_json = jsonencode({ json = jsonencode(each.value) })
}

# A part that does not exist, or that names other guests than the desired state,
# stops the plan: a shorter inventory would drop guests from every consumer.
data "vault_kv_secret_v2" "inventory_part" {
  # An unknown name is refused by output.guest_groups.
  for_each = local.publishes_inventory ? setintersection(var.excluded_guest_groups, module.groups.names) : []

  mount = var.inventory_kv_mount
  name  = "${var.inventory_kv_name}/${each.key}"

  lifecycle {
    postcondition {
      condition = try(
        toset(keys(jsondecode(self.data["json"]).containers)) == toset([for k, v in var.containers : k if v.group == each.key]) &&
        toset(keys(jsondecode(self.data["json"]).vms)) == toset([for k, v in var.vms : k if v.group == each.key]) &&
        length(jsondecode(self.data["json"]).splunk_vms) == (each.key == local.splunk_vm_group ? 1 : 0),
        false
      )
      error_message = "The inventory part of group \"${each.key}\" is missing or does not hold exactly the guests the desired state names for it. Apply the instance that owns the group first."
    }
  }
}

output "inventory_parts" {
  description = "The groups whose part this instance reads, with the time the live facts of their guests last changed."
  value       = { for group, part in data.vault_kv_secret_v2.inventory_part : group => part.created_time }
}
