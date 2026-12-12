# Per-guest maps limited to the guests this instance owns; a null scope keeps
# every guest. Peer-address sets keep using the full maps.
locals {
  scoped_ai_sandbox_vm_ids = var.vm_ids_in_scope == null ? var.ai_sandbox_vm_ids : {
    for key, guest in var.ai_sandbox_vm_ids : key => guest
    if contains(var.vm_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_rdp_vm_ids = var.vm_ids_in_scope == null ? var.rdp_vm_ids : {
    for key, guest in var.rdp_vm_ids : key => guest
    if contains(var.vm_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_splunk_vm_ids = var.vm_ids_in_scope == null ? var.splunk_vm_ids : {
    for key, guest in var.splunk_vm_ids : key => guest
    if contains(var.vm_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_tpot_vm_ids = var.vm_ids_in_scope == null ? var.tpot_vm_ids : {
    for key, guest in var.tpot_vm_ids : key => guest
    if contains(var.vm_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
}
