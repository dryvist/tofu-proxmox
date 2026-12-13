# Phoenix container (LLM observability — web + OTLP/HTTP 6006, OTLP/gRPC 4317,
# metrics 9090). The Langfuse sibling on the same VLAN.
resource "proxmox_virtual_environment_firewall_options" "phoenix_container" {
  for_each = local.scoped_phoenix_container_ids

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

resource "proxmox_virtual_environment_firewall_rules" "phoenix_container" {
  for_each = local.scoped_phoenix_container_ids

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.phoenix_services[0].name, "phoenix-svc")
    comment        = "Phoenix web + OTLP ingest (6006/4317) + metrics (9090)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name, "outbound-internal")
    comment        = "Outbound to internal (object store, DNS)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name, "outbound-https")
    comment        = "Outbound HTTPS (updates/telemetry)"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.phoenix_container]
}
