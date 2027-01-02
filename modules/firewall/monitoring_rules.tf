# =============================================================================
# Network-quality monitoring container firewall configuration
# =============================================================================
# Extracted into its own file (like idrac_rules.tf) so container_rules.tf stays
# under the shared _file-size workflow's 12 KB error threshold.
# The smokeping host is a Docker-in-LXC on the mgmt VLAN (tag "monitoring"). It
# runs SmokePing (web UI on host port 80) and a speedtest-exporter (Prometheus
# metrics on host port 9798), exposed via the monitoring_services security group
# (see security_groups.tf + locals.tf).
#
# Egress is OPEN (output_policy = ACCEPT), unlike most service containers: fping,
# DNS and HTTPS probes must reach internal targets across VLANs AND external
# endpoints (1.1.1.1, public resolvers, https targets) to measure network
# quality. There is therefore no outbound_internal rule here.

resource "proxmox_virtual_environment_firewall_options" "monitoring_container" {
  for_each = local.scoped_monitoring_container_ids

  node_name     = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id  = each.value
  enabled       = local.firewall_defaults.enabled
  input_policy  = local.firewall_defaults.input_policy
  output_policy = "ACCEPT"
  log_level_in  = local.firewall_defaults.log_level_in
  log_level_out = local.firewall_defaults.log_level_out

  # DHCP-first guests sit behind DROP policies: the dhcp allow lets their
  # DISCOVER/OFFER exchange through, or a fresh lease request never completes.
  dhcp = true

  depends_on = [proxmox_virtual_environment_cluster_firewall.main]
}

resource "proxmox_virtual_environment_firewall_rules" "monitoring_container" {
  for_each = local.scoped_monitoring_container_ids

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.monitoring_services[0].name, "monitoring-svc")
    comment        = "Monitoring services (SmokePing web 80, speedtest-exporter 9798)"
  }

  dynamic "rule" {
    # An empty source would accept every address, so no network means no rule.
    for_each = each.key == "prometheus" ? compact([local.zt_src["mgmt"]]) : []
    content {
      type    = "in"
      action  = "ACCEPT"
      proto   = "tcp"
      dport   = tostring(local.svc_ports.prometheus_web)
      source  = rule.value
      comment = "Prometheus UI and query API (TCP ${local.svc_ports.prometheus_web}) from mgmt"
    }
  }

  depends_on = [proxmox_virtual_environment_firewall_options.monitoring_container]
}
