# DNS (Technitium) containers, selected by the `dns` tag.
#
# Enforcement is switched on per guest in local.dns_fw_enabled_guests. The rules
# are always declared, so they can be read in a plan before a guest is added to
# that list.
#
# Zone transfers between the servers use TCP 53. Outbound needs internal
# networks (the gateway resolver, the other server, syslog) and HTTPS, because
# the public forwarders are DNS over HTTPS.

resource "proxmox_virtual_environment_firewall_options" "dns_container" {
  for_each = local.scoped_dns_container_ids

  node_name     = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id  = each.value
  enabled       = contains(local.dns_fw_enabled_guests, each.key)
  input_policy  = local.firewall_defaults.input_policy
  output_policy = local.firewall_defaults.output_policy
  log_level_in  = local.firewall_defaults.log_level_in
  log_level_out = local.firewall_defaults.log_level_out

  depends_on = [proxmox_virtual_environment_cluster_firewall.main]
}

resource "proxmox_virtual_environment_firewall_rules" "dns_container" {
  for_each = local.scoped_dns_container_ids

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  dynamic "rule" {
    for_each = toset(["tcp", "udp"])
    content {
      type    = "in"
      action  = "ACCEPT"
      proto   = rule.value
      dport   = "53"
      source  = local.internal_src
      comment = "DNS over ${upper(rule.value)} from internal"
    }
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = tostring(local.svc_ports.technitium_web)
    source  = local.internal_src
    comment = "Technitium web console and API from internal"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name, "outbound-internal")
    comment        = "Outbound to internal only"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name, "outbound-https")
    comment        = "Outbound HTTPS (DNS over HTTPS forwarders)"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.dns_container]
}
