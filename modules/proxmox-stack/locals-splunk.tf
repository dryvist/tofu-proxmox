# Splunk guests by tag, for the firewall rules.
locals {
  splunk_vm_ids = merge(
    {
      for k, v in var.vms : k => v.vm_id
      if contains(try(v.tags, []), local.firewall_container_tags.splunk)
    },
    local.splunk_vm_in_scope ? { "splunk-vm" = module.splunk_vm[0].vm_id } : {}
  )

  splunk_container_ids = {
    for k, v in var.containers : k => v.vm_id
    if contains(try(v.tags, []), local.firewall_container_tags.splunk)
  }
}
