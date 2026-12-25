# Crawl4AI and SearXNG API firewall: both read the web and share one guest. Keep
# their ports in a dedicated security group so the shared AI-orchestration group
# does not expose them to all internal sources.
# Outbound traffic uses the shared ai-proxied profile, so page fetches leave
# only through the forward proxy.

locals {
  crawl4ai_services_rules = [
    { proto = "tcp", dport = tostring(local.svc_ports.crawl4ai_api), source = local.ai_src, comment = "Crawl4AI API from the AI VLAN ingress source only" },
    { proto = "tcp", dport = tostring(local.svc_ports.searxng_api), source = local.ai_src, comment = "SearXNG search API from the AI VLAN only" },
  ]
}

resource "proxmox_virtual_environment_cluster_firewall_security_group" "crawl4ai_services" {
  count   = var.manage_shared ? 1 : 0
  name    = "crawl4ai-svc"
  comment = "Crawl4AI (${local.svc_ports.crawl4ai_api}) and SearXNG (${local.svc_ports.searxng_api}) APIs from the AI VLAN ingress source only"

  dynamic "rule" {
    for_each = local.crawl4ai_services_rules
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

resource "proxmox_virtual_environment_firewall_options" "crawl4ai_container" {
  for_each = local.scoped_crawl4ai_container_ids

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

resource "proxmox_virtual_environment_firewall_rules" "crawl4ai_container" {
  for_each = local.scoped_crawl4ai_container_ids

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.ai_proxied_egress[0].name, "ai-proxied-egress")
    comment        = "Shared proxied egress profile: the forward proxy is the only route to the web"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.package_cache_egress["active"].name, "pkg-cache-egress")
    comment        = "Package cache endpoints on internal networks"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.crawl4ai_services[0].name, "crawl4ai-svc")
    comment        = "Inbound API from the AI VLAN ingress source"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.crawl4ai_container]
}
