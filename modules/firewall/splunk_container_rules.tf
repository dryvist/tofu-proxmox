# Splunk containers.
#
# Extracted from container_rules.tf (alongside the zero-trust rule additions)
# to keep container_rules.tf under the shared _file-size workflow's 12 KB
# error threshold.

resource "proxmox_virtual_environment_firewall_options" "splunk_container" {
  for_each = var.container_ids_in_scope == null ? var.splunk_container_ids : {
    for key, guest in var.splunk_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name     = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id  = each.value
  enabled       = local.firewall_defaults.enabled
  input_policy  = local.firewall_defaults.input_policy
  output_policy = local.firewall_defaults.output_policy
  log_level_in  = local.firewall_defaults.log_level_in
  log_level_out = local.firewall_defaults.log_level_out

  depends_on = [proxmox_virtual_environment_cluster_firewall.main]
}

resource "proxmox_virtual_environment_firewall_rules" "splunk_container" {
  for_each = var.container_ids_in_scope == null ? var.splunk_container_ids : {
    for key, guest in var.splunk_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.splunk_services[0].name, "splunk-services")
    comment        = "Splunk services (Web, HEC, Forwarding)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.syslog[0].name, "syslog")
    comment        = "Syslog ingestion"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.splunk_cluster[0].name, "splunk-cluster")
    comment        = "Splunk cluster communication"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name, "outbound-internal")
    comment        = "Outbound to internal only"
  }

  # --- zero-trust (staged disabled) ---
  rule {
    enabled = local.zt_enabled
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = tostring(local.svc_ports.splunk_hec)
    source  = join(",", compact([local.zt_src["pipeline"], local.zt_src["siem"]]))
    comment = "ZT: Splunk HEC from pipeline"
  }

  dynamic "rule" {
    for_each = local.zt_src
    content {
      enabled = local.zt_enabled
      type    = "in"
      action  = "ACCEPT"
      proto   = "tcp"
      dport   = tostring(local.svc_ports.splunk_forwarding)
      source  = rule.value
      comment = "ZT: Splunk forwarding (universal forwarders) from ${rule.key}"
    }
  }

  rule {
    enabled = local.zt_enabled
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = tostring(local.svc_ports.splunk_web)
    source  = local.zt_src["mgmt"]
    comment = "ZT: Splunk Web UI (admin plane) from mgmt"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.splunk_container]
}
