locals {
  homebox_services_rules = [
    { proto = "tcp", dport = tostring(local.svc_ports.homebox_web), source = local.internal_src, comment = "Homebox web service" },
  ]
}

resource "proxmox_virtual_environment_cluster_firewall_security_group" "homebox_services" {
  count   = var.manage_shared ? 1 : 0
  name    = "homebox-svc"
  comment = "Homebox web service (${local.svc_ports.homebox_web})"

  dynamic "rule" {
    for_each = local.homebox_services_rules
    content {
      type    = "in"
      action  = "ACCEPT"
      proto   = rule.value.proto
      dport   = rule.value.dport
      source  = rule.value.source
      comment = rule.value.comment
    }
  }
}

resource "proxmox_virtual_environment_firewall_options" "homebox_container" {
  for_each = var.container_ids_in_scope == null ? var.homebox_container_ids : {
    for key, guest in var.homebox_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name     = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id  = each.value
  enabled       = local.firewall_defaults.enabled
  input_policy  = local.firewall_defaults.input_policy
  output_policy = local.firewall_defaults.output_policy
  log_level_in  = local.firewall_defaults.log_level_in
  log_level_out = local.firewall_defaults.log_level_out
  dhcp          = true

  depends_on = [proxmox_virtual_environment_cluster_firewall.main]
}

resource "proxmox_virtual_environment_firewall_rules" "homebox_container" {
  for_each = var.container_ids_in_scope == null ? var.homebox_container_ids : {
    for key, guest in var.homebox_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.homebox_services[0].name, "homebox-svc")
    comment        = "Homebox web service (TCP/${local.svc_ports.homebox_web})"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name, "outbound-internal")
    comment        = "Outbound to internal only"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name, "outbound-https")
    comment        = "Outbound HTTPS (offsite backup repository)"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.homebox_container]
}
