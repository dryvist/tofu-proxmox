# =============================================================================
# Squid egress forward-proxy container firewall configuration (`squid` tag)
# =============================================================================
# The audited egress chokepoint the confined AI agent plane reaches WAN through.
# This is the guest side of the long-standing Squid hardening follow-up noted in
# ai_runner_rules.tf / ai_full_net_rules.tf / hermes_agent_rules.tf: the Proxmox
# firewall filters on IP/port only, so per-DESTINATION (domain) scoping has to
# happen in a proxy. This file grants the proxy exactly two things:
#
#   - squid_proxy_services : inbound TCP squid_proxy from the ai VLAN only —
#                            not all of internal. Only agent-plane guests may
#                            use the proxy; nothing else on the estate can
#                            borrow it as an open relay.
#   - internal_access       : SSH + ICMP in from internal — Ansible converge.
#   - ai_proxied_egress     : internal DNS/NTP/OpenBao/syslog (its own resolution,
#                             clock, and credentials) — reused rather than
#                             duplicated; the proxy legitimately needs the same
#                             internal infra set as its clients.
#   - outbound_https/http   : 443 + 80 to any. This guest is the ONE place in
#                             the agent plane that holds general WAN reach, and
#                             the Squid domain allowlist is what makes that
#                             narrow in practice.

resource "proxmox_virtual_environment_cluster_firewall_security_group" "squid_proxy_services" {
  count   = var.manage_shared ? 1 : 0
  name    = "squid-proxy-svc"
  comment = "Squid forward proxy (TCP ${local.svc_ports.squid_proxy}) inbound from the ai VLAN only — agent-plane egress chokepoint"

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = tostring(local.svc_ports.squid_proxy)
    source  = var.ai_network
    comment = "Squid proxy (TCP ${local.svc_ports.squid_proxy}) from the ai VLAN"
  }
}

resource "proxmox_virtual_environment_firewall_options" "squid_proxy_container" {
  for_each = local.scoped_squid_proxy_container_ids

  node_name     = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id  = each.value
  enabled       = local.firewall_defaults.enabled
  input_policy  = local.firewall_defaults.input_policy
  output_policy = local.firewall_defaults.output_policy
  log_level_in  = local.firewall_defaults.log_level_in
  log_level_out = local.firewall_defaults.log_level_out

  # DHCP-first guest (reserved ai-VLAN address by MAC), same as its clients.
  dhcp = true

  depends_on = [proxmox_virtual_environment_cluster_firewall.main]
}

resource "proxmox_virtual_environment_firewall_rules" "squid_proxy_container" {
  for_each = local.scoped_squid_proxy_container_ids

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP) — Ansible converge"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.squid_proxy_services[0].name, "squid-proxy-svc")
    comment        = "Squid proxy inbound from the ai VLAN"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.ai_proxied_egress[0].name, "ai-proxied-egress")
    comment        = "Internal DNS/NTP/OpenBao/syslog — same internal infra set as its clients"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.package_cache_egress["active"].name, "pkg-cache-egress")
    comment        = "Package cache endpoints on internal networks"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name, "outbound-https")
    comment        = "Outbound HTTPS (TCP 443) to any — narrowed by the in-guest Squid domain allowlist"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_http[0].name, "outbound-http")
    comment        = "Outbound HTTP (TCP 80) to any — narrowed by the in-guest Squid domain allowlist"
  }

  # DHCP guests publish names and the firewall takes addresses only, so the rule names their VLAN.
  rule {
    type    = "out"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = tostring(local.svc_ports.vpn_exit_proxy)
    dest    = var.ai_network
    comment = "VPN exit proxy (TCP ${local.svc_ports.vpn_exit_proxy}) on the ai VLAN — the way out for page fetchers"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.squid_proxy_container]
}
