locals {
  # One security group for every Immich component guest: the server's web port,
  # the machine-learning port and the Valkey port, each from internal networks.
  immich_services_rules = [
    { proto = "tcp", dport = tostring(local.svc_ports.immich_web), source = local.internal_src, comment = "Immich server web and API" },
    { proto = "tcp", dport = tostring(local.svc_ports.immich_ml), source = local.internal_src, comment = "Immich machine learning" },
    { proto = "tcp", dport = tostring(local.svc_ports.immich_valkey), source = local.internal_src, comment = "Immich Valkey" },
  ]
}

resource "proxmox_virtual_environment_cluster_firewall_security_group" "immich_services" {
  count   = var.manage_shared ? 1 : 0
  name    = "immich-svc"
  comment = "Immich server, machine learning and Valkey"

  dynamic "rule" {
    for_each = local.immich_services_rules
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

resource "proxmox_virtual_environment_firewall_options" "immich_container" {
  for_each = local.scoped_immich_container_ids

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

resource "proxmox_virtual_environment_firewall_rules" "immich_container" {
  for_each = local.scoped_immich_container_ids

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.immich_services[0].name, "immich-svc")
    comment        = "Immich component ports"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name, "outbound-internal")
    comment        = "Outbound to internal only"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name, "outbound-https")
    comment        = "Outbound HTTPS (image pulls and machine-learning model downloads)"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.immich_container]
}
