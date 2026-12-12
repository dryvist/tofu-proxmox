# =============================================================================
# VM Firewall Configuration
# =============================================================================

resource "proxmox_virtual_environment_firewall_options" "splunk_vm" {
  for_each = var.vm_ids_in_scope == null ? var.splunk_vm_ids : {
    for key, guest in var.splunk_vm_ids : key => guest
    if contains(var.vm_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name     = lookup(var.splunk_vm_nodes, each.key, coalesce(var.splunk_node_name, var.node_name))
  vm_id         = each.value
  enabled       = local.firewall_defaults.enabled
  input_policy  = local.firewall_defaults.input_policy
  output_policy = local.firewall_defaults.output_policy
  log_level_in  = local.firewall_defaults.log_level_in
  log_level_out = local.firewall_defaults.log_level_out

  # DHCP-first guests sit behind DROP policies: the dhcp allow lets their
  # DISCOVER/OFFER exchange through, or a fresh lease request never completes.
  dhcp = true

  depends_on = [proxmox_virtual_environment_cluster_firewall.main]
}

resource "proxmox_virtual_environment_firewall_rules" "splunk_vm" {
  for_each = var.vm_ids_in_scope == null ? var.splunk_vm_ids : {
    for key, guest in var.splunk_vm_ids : key => guest
    if contains(var.vm_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name = lookup(var.splunk_vm_nodes, each.key, coalesce(var.splunk_node_name, var.node_name))
  vm_id     = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  # A populated per-port source list needs the shared internal-wide service
  # group replaced by per-VM rules. Unconfigured service ports retain their
  # existing internal source in splunk_vm_point_to_point_rules.
  dynamic "rule" {
    for_each = local.splunk_vm_service_sources_configured ? [] : [true]

    content {
      security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.splunk_services[0].name, "splunk-services")
      comment        = "Splunk services (Web, HEC, Forwarding)"
    }
  }

  dynamic "rule" {
    for_each = local.splunk_vm_point_to_point_rules

    content {
      type    = "in"
      action  = "ACCEPT"
      proto   = rule.value.proto
      dport   = rule.value.dport
      source  = rule.value.source
      comment = rule.value.comment
    }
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

  depends_on = [proxmox_virtual_environment_firewall_options.splunk_vm]
}

# T-Pot deep-sensor VM. T-Pot deliberately exposes 20+ honeypot ports and runs
# its own dockerized firewall; enumerating that surface in Proxmox would be
# brittle and self-defeating, so input is permissive-but-logged. Egress is the
# real control: DROP by default with outbound limited to internal (reach the
# apprise gateway + HAProxy syslog 519) plus HTTPS (image/update + threat-intel
# pulls) — captured malware cannot beacon to arbitrary destinations.

resource "proxmox_virtual_environment_firewall_options" "tpot_vm" {
  for_each = var.vm_ids_in_scope == null ? var.tpot_vm_ids : {
    for key, guest in var.tpot_vm_ids : key => guest
    if contains(var.vm_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name     = var.node_name
  vm_id         = each.value
  enabled       = local.firewall_defaults.enabled
  input_policy  = "ACCEPT" # wide-net sensor; T-Pot manages its own per-service firewall
  output_policy = local.firewall_defaults.output_policy
  log_level_in  = "info"
  log_level_out = local.firewall_defaults.log_level_out

  depends_on = [proxmox_virtual_environment_cluster_firewall.main]
}

resource "proxmox_virtual_environment_firewall_rules" "tpot_vm" {
  for_each = var.vm_ids_in_scope == null ? var.tpot_vm_ids : {
    for key, guest in var.tpot_vm_ids : key => guest
    if contains(var.vm_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name = var.node_name
  vm_id     = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name, "outbound-internal")
    comment        = "Outbound to internal only (apprise gateway + syslog 519)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name, "outbound-https")
    comment        = "Outbound HTTPS (T-Pot image/update + threat-intel pulls)"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.tpot_vm]
}
