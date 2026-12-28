# Splunk guests by tag, for the firewall rules, and the disks of the Splunk VM.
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

  # Tiered storage: fast-splunk (hot/warm) and bulk-splunk (cold). datastore_ids
  # are the Proxmox zfspool storage ids that ansible-proxmox registers from the
  # matching node_storage datasets' pvesm_id. Both tiers carry backup = false —
  # index data is reconstructible and a block backup would roughly double the
  # storage consumed for no resilience gain; durability comes from the
  # Backblaze B2 frozen archive (configured Splunk-side), never from vzdump.
  splunk_tiered_disks = {
    fast = { datastore_id = "fast-splunk", interface = "virtio2", size = var.splunk_fast_disk_size, backup = false }
    bulk = { datastore_id = "bulk-splunk", interface = "virtio3", size = var.splunk_bulk_disk_size, backup = false }
  }
}
