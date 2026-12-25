# =============================================================================
# Hermes Agent container firewall configuration
# =============================================================================
# Extracted into its own file (like monitoring_rules.tf / s3_rules.tf)
# so container_rules.tf stays under the shared _file-size workflow's 12 KB error
# threshold.
#
# The Hermes Agent (NousResearch) is an autonomous agent that runs arbitrary
# terminal + web tools. The LXC is its blast-radius boundary, so egress matters:
#   - internal_access  : SSH + ICMP in from internal RFC1918 (management).
#   - outbound_internal: reach the model endpoint (homelab Ollama on the AI VLAN),
#                        DNS, NTP, and Splunk logging — RFC1918 only.
#   - outbound_https   : TCP 443 to anywhere, for the agent's web/search/browser
#                        tools (Agy review: a 443/53/123-only egress is too tight
#                        for arbitrary tool-calling).
#   - hermes_webhook   : inbound webhook receiver (Traefik-fronted hermes.<domain>),
#                        from internal only — event-driven agent trigger.
#   - hermes_dashboard : authenticated interactive Dashboard (Traefik-fronted
#                        hermes.<domain>), from internal only.
#   - hermes_api       : inbound job-submission API (Traefik-fronted
#                        hermes-api.<domain>), from internal only — bearer-authed
#                        `api_server` platform (POST /v1/runs, /api/jobs).
#   - hermes_webapp    : Hermes Webapp, reached only from the Traefik ingress
#                        hosts; its native OIDC flow serves web and mobile.
#
# Guests selected by hermes-pepper or hermes-isolated use ai_proxied_egress instead of both broad
# outbound groups, retaining the same inbound groups and default DROP policies.
#
# Hardening follow-up (not this PR): route egress through an audited Squid
# forward-proxy and replace outbound_internal with a microsegmented allowlist so
# the agent cannot reach arbitrary internal hosts. Tracked in the deployment plan.

# Inbound webhook ACCEPT for the `hermes gateway` webhook receiver
# (/webhooks/<name>, HMAC-signed) so other agents/systems can trigger the agent.
# Scoped to internal so only in-cluster callers reach it; port DRY from
# pipeline_constants (svc_ports = var.pipeline_constants.service_ports).
locals {
  hermes_webhook_services_rules = [
    { proto = "tcp", dport = tostring(local.svc_ports.hermes_webhook), source = local.internal_src, comment = "Hermes webhook receiver (TCP ${local.svc_ports.hermes_webhook}) from internal" },
    { proto = "tcp", dport = tostring(local.svc_ports.hermes_dashboard), source = local.internal_src, comment = "Hermes Dashboard (TCP ${local.svc_ports.hermes_dashboard}) from internal" },
    { proto = "tcp", dport = tostring(local.svc_ports.hermes_api), source = local.internal_src, comment = "Hermes job-submission API (TCP ${local.svc_ports.hermes_api}) from internal" },
    { proto = "tcp", dport = tostring(local.svc_ports.hermes_a2a), source = local.internal_src, comment = "Hermes A2A listener (TCP ${local.svc_ports.hermes_a2a}) from internal; bearer-authenticated, agentgateway-fronted" },
  ]
}

resource "proxmox_virtual_environment_cluster_firewall_security_group" "hermes_webhook_services" {
  count   = var.manage_shared ? 1 : 0
  name    = "hermes-webhook-svc"
  comment = "Hermes agent services (dashboard ${local.svc_ports.hermes_dashboard}, webhook ${local.svc_ports.hermes_webhook}, job API ${local.svc_ports.hermes_api}, A2A ${local.svc_ports.hermes_a2a}) from internal networks — Traefik-fronted"

  dynamic "rule" {
    for_each = local.hermes_webhook_services_rules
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

resource "proxmox_virtual_environment_cluster_firewall_security_group" "hermes_webapp_services" {
  count   = var.manage_shared && length(var.hermes_webapp_container_ids) > 0 ? 1 : 0
  name    = "hermes-webapp-svc"
  comment = "Hermes Webapp from Traefik ingress hosts only"

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = tostring(local.svc_ports.hermes_webapp)
    source  = var.hermes_webapp_ingress_src
    comment = "Hermes Webapp from Traefik ingress hosts only"
  }

  lifecycle {
    precondition {
      condition     = var.hermes_webapp_ingress_src != ""
      error_message = "Enabled Hermes Webapp guests require configured Traefik ingress source addresses."
    }
  }
}

resource "proxmox_virtual_environment_firewall_options" "hermes_agent_container" {
  for_each = local.scoped_hermes_agent_container_ids

  node_name     = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id  = each.value
  enabled       = local.firewall_defaults.enabled
  input_policy  = local.firewall_defaults.input_policy
  output_policy = local.firewall_defaults.output_policy
  log_level_in  = local.firewall_defaults.log_level_in
  log_level_out = local.firewall_defaults.log_level_out

  # hermes-agent is a DHCP-first guest (no static ip_config; leases its reserved
  # ai-VLAN address by MAC). Behind DROP in/out policies it needs its own
  # DHCPDISCOVER/OFFER allowed or it never leases — same reason as
  # ai_orchestration_rules.tf. (Previously supplied by the ai-orchestration tag;
  # required here now that hermes_agent is the sole manager of this ruleset.)
  dhcp = true

  depends_on = [proxmox_virtual_environment_cluster_firewall.main]
}

resource "proxmox_virtual_environment_firewall_rules" "hermes_agent_container" {
  for_each = local.scoped_hermes_agent_container_ids

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  dynamic "rule" {
    for_each = length(local.agent_owned_system_ports) > 0 ? ["deny-owned-systems"] : []
    content {
      security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.hermes_agent_deny_owned_systems["active"].name, "deny-owned-systems")
      comment        = "Deny legacy Hermes access to roster-owned systems"
    }
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  rule {
    security_group = contains(keys(var.hermes_pepper_container_ids), each.key) ? try(proxmox_virtual_environment_cluster_firewall_security_group.ai_proxied_egress[0].name, "ai-proxied-egress") : try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name, "outbound-internal")
    comment        = contains(keys(var.hermes_pepper_container_ids), each.key) ? "Shared proxied egress profile" : "Outbound to internal only (model endpoint, DNS, NTP, Splunk logging)"
  }

  dynamic "rule" {
    for_each = contains(keys(var.hermes_pepper_container_ids), each.key) ? [true] : []
    content {
      security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.package_cache_egress["active"].name, "pkg-cache-egress")
      comment        = "Package cache endpoints on internal networks"
    }
  }

  dynamic "rule" {
    for_each = contains(keys(var.hermes_pepper_container_ids), each.key) ? [true] : []
    content {
      security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.agent_ingress_https["agents"].name, "agent-ingress-443")
      comment        = "HTTPS to ingress VIP only (tool gateway)"
    }
  }

  dynamic "rule" {
    for_each = contains(keys(var.hermes_pepper_container_ids), each.key) ? [] : [true]
    content {
      security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name, "outbound-https")
      comment        = "Outbound HTTPS (TCP 443) for agent web/search/browser tools"
    }
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.hermes_webhook_services[0].name, "hermes-webhook-svc")
    comment        = "Inbound webhook receiver (Traefik-fronted) from internal"
  }

  dynamic "rule" {
    for_each = contains(values(var.hermes_webapp_container_ids), each.value) ? ["hermes-webapp"] : []
    content {
      security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.hermes_webapp_services[0].name, "hermes-webapp-svc")
      comment        = "Hermes Webapp from Traefik ingress hosts only"
    }
  }

  depends_on = [proxmox_virtual_environment_firewall_options.hermes_agent_container]
}

resource "proxmox_virtual_environment_cluster_firewall_security_group" "hermes_agent_deny_owned_systems" {
  for_each = var.manage_shared ? (length(local.agent_owned_system_ports) > 0 ? { active = true } : {}) : {}

  name    = "deny-owned-systems"
  comment = "Prevent legacy Hermes agents from reaching roster-owned system hosts"

  dynamic "rule" {
    for_each = local.agent_owned_system_rules
    content {
      type    = "out"
      action  = "DROP"
      proto   = "tcp"
      dport   = tostring(rule.value.port)
      dest    = rule.value.dest
      comment = "Deny ${rule.value.slug} service (TCP ${rule.value.port}) to its hosts"
    }
  }

  lifecycle {
    precondition {
      condition     = alltrue([for rule in local.agent_owned_system_rules : rule.dest != ""])
      error_message = "Owned system firewall rules require a configured system host destination."
    }
  }
}
