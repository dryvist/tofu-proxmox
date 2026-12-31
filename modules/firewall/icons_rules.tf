resource "proxmox_virtual_environment_cluster_firewall_security_group" "icons_services" {
  count   = var.manage_shared ? 1 : 0
  name    = "icons-svc"
  comment = "Iconify API from ingress"

  dynamic "rule" {
    for_each = compact([var.icons_ingress_src])
    content {
      type    = "in"
      action  = "ACCEPT"
      proto   = "tcp"
      dport   = tostring(local.svc_ports.iconify_api)
      source  = rule.value
      comment = "Iconify API from ingress"
    }
  }
}

resource "proxmox_virtual_environment_firewall_options" "icons_container" {
  for_each = local.scoped_icons_container_ids

  node_name     = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id  = each.value
  enabled       = local.firewall_defaults.enabled
  input_policy  = local.firewall_defaults.input_policy
  output_policy = local.firewall_defaults.output_policy
  log_level_in  = local.firewall_defaults.log_level_in
  log_level_out = local.firewall_defaults.log_level_out

  dhcp = true

  depends_on = [proxmox_virtual_environment_cluster_firewall.main]
}

resource "proxmox_virtual_environment_firewall_rules" "icons_container" {
  for_each = local.scoped_icons_container_ids

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.icons_services[0].name, "icons-svc")
    comment        = "Iconify API (TCP/${local.svc_ports.iconify_api})"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name, "outbound-internal")
    comment        = "Outbound to internal only"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name, "outbound-https")
    comment        = "Outbound HTTPS"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_http[0].name, "outbound-http")
    comment        = "Outbound HTTP"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.icons_container]
}

output "icons_ingress_rules" {
  description = "Inbound rules for the Iconify API."
  value       = one(proxmox_virtual_environment_cluster_firewall_security_group.icons_services[*].rule)
}
