# Local LLM fabric firewall resources. The GPU fast/small-model server (llm-fast),
# the GPU small-router profile, and the LiteLLM router (llm-router) live on
# the ai VLAN behind DROP in/out
# policies, so each gets `dhcp = true` (same reason as ai_orchestration_rules.tf).
#
# Rule data lives here (not in locals.tf) so that file stays under the shared
# _file-size 12 KB error threshold. local.svc_ports / local.internal_src are
# defined in locals.tf — cross-file local refs resolve within the module.
locals {
  # llm-router — the LiteLLM proxy fronting the fabric. Inbound llm_router_api
  # from only the ingress Traefik instances and the Prometheus scraper
  # (var.llm_router_trusted_src) — every other caller reaches the router
  # through Traefik, so a wider "from internal" source is not needed here.
  llm_router_services_rules = [
    { proto = "tcp", dport = tostring(local.svc_ports.llm_router_api), source = var.llm_router_trusted_src, comment = "LLM router / LiteLLM proxy (TCP ${local.svc_ports.llm_router_api}) from ingress + Prometheus" },
  ]

  # llm-classify — the Laya System One classifier. Inbound llm_classify_api
  # from internal, matching the llm-fast service rule's source scope.
  llm_classify_services_rules = [
    { proto = "tcp", dport = tostring(local.svc_ports.llm_classify_api), source = local.internal_src, comment = "LLM classifier (TCP ${local.svc_ports.llm_classify_api}) from internal" },
  ]
}

# Security groups (kept here, not security_groups.tf, to stay under its size gate)

resource "proxmox_virtual_environment_cluster_firewall_security_group" "llm_router_services" {
  count   = var.manage_shared ? 1 : 0
  name    = "llm-router-svc"
  comment = "LLM router / LiteLLM proxy API (${local.svc_ports.llm_router_api}) from internal networks"

  dynamic "rule" {
    for_each = local.llm_router_services_rules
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

resource "proxmox_virtual_environment_cluster_firewall_security_group" "llm_fast_services" {
  count   = var.manage_shared ? 1 : 0
  name    = "llm-fast-svc"
  comment = "LLM fast server and trial APIs from internal networks"

  dynamic "rule" {
    for_each = local.llm_fast_services_rules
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

# llm-router containers (LiteLLM proxy)

resource "proxmox_virtual_environment_firewall_options" "llm_router_container" {
  for_each = var.container_ids_in_scope == null ? var.llm_router_container_ids : {
    for key, guest in var.llm_router_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name     = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id  = each.value
  enabled       = local.firewall_defaults.enabled
  input_policy  = local.firewall_defaults.input_policy
  output_policy = local.firewall_defaults.output_policy
  log_level_in  = local.firewall_defaults.log_level_in
  log_level_out = local.firewall_defaults.log_level_out

  # DHCP-first guests behind DROP policies need their own DHCPDISCOVER/OFFER
  # allowed or they never lease their reserved ai-VLAN address.
  dhcp = true

  depends_on = [proxmox_virtual_environment_cluster_firewall.main]
}

resource "proxmox_virtual_environment_firewall_rules" "llm_router_container" {
  for_each = var.container_ids_in_scope == null ? var.llm_router_container_ids : {
    for key, guest in var.llm_router_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.llm_router_services[0].name, "llm-router-svc")
    comment        = "LLM router / LiteLLM proxy API from internal"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name, "outbound-internal")
    comment        = "Outbound to internal (llm-fast + off-box model endpoints, DNS)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name, "outbound-https")
    comment        = "Outbound HTTPS (external model APIs, package installs)"
  }

  # --- zero-trust (staged disabled): router is a fan-in for every consumer VLAN.
  dynamic "rule" {
    for_each = local.zt_src
    content {
      enabled = local.zt_enabled
      type    = "in"
      action  = "ACCEPT"
      proto   = "tcp"
      dport   = tostring(local.svc_ports.llm_router_api)
      source  = rule.value
      comment = "ZT: LLM router from ${rule.key}"
    }
  }

  depends_on = [proxmox_virtual_environment_firewall_options.llm_router_container]
}

# LLM serving containers (llm-fast and GPU small-router profiles)

resource "proxmox_virtual_environment_firewall_options" "llm_fast_container" {
  for_each = var.container_ids_in_scope == null ? local.llm_gpu_serving_container_ids : {
    for key, guest in local.llm_gpu_serving_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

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

resource "proxmox_virtual_environment_firewall_rules" "llm_fast_container" {
  for_each = var.container_ids_in_scope == null ? local.llm_gpu_serving_container_ids : {
    for key, guest in local.llm_gpu_serving_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  dynamic "rule" {
    for_each = contains(keys(var.llm_fast_container_ids), each.key) ? [1] : []
    content {
      security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.llm_fast_services[0].name, "llm-fast-svc")
      comment        = "LLM fast / llama-swap server API from internal"
    }
  }

  dynamic "rule" {
    for_each = contains(keys(var.llm_gpu_small_router_container_ids), each.key) ? [1] : []
    content {
      security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.llm_gpu_small_router_services[0].name, "llm-gpu-router-svc")
      comment        = "LLM GPU small-router serving API from internal"
    }
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name, "outbound-internal")
    comment        = "Outbound to internal (DNS, model/weight fetch via internal mirror)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name, "outbound-https")
    comment        = "Outbound HTTPS (model/weight downloads, package installs)"
  }

  dynamic "rule" {
    for_each = var.prometheus_scraper_trusted_src != "" && contains(keys(var.gpu_telemetry_container_ids), each.key) ? [1] : []
    content {
      security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.gpu_telemetry[0].name, "gpu-telemetry")
      comment        = "NVIDIA DCGM metrics from the Prometheus scraper"
    }
  }

  # --- zero-trust (staged disabled): intra-fabric only, not a fan-in like the router.
  dynamic "rule" {
    for_each = contains(keys(var.llm_fast_container_ids), each.key) ? [1] : []
    content {
      enabled = local.zt_enabled
      type    = "in"
      action  = "ACCEPT"
      proto   = "tcp"
      dport   = tostring(local.svc_ports.llm_fast_api)
      source  = local.zt_src["ai"]
      comment = "ZT: llm-fast intra-ai"
    }
  }

  dynamic "rule" {
    for_each = contains(keys(var.llm_fast_container_ids), each.key) ? [1] : []
    content {
      enabled = local.zt_enabled
      type    = "in"
      action  = "ACCEPT"
      proto   = "tcp"
      dport   = tostring(local.svc_ports.llm_fast_trial_api)
      source  = local.zt_src["ai"]
      comment = "ZT: llm-fast trial intra-ai"
    }
  }

  depends_on = [proxmox_virtual_environment_firewall_options.llm_fast_container]
}

# llm-redis — the shared store the LiteLLM router pool counts spend in.
#
# Scoped to the AI VLAN, NOT internal_src like its neighbours above. Those serve
# callers across the estate; this one has exactly one client population, the
# router guests, which all sit on the ai VLAN. The routers are DHCP-first
# guests, so their individual addresses are not usable as a firewall source and
# the VLAN CIDR is the tightest scope this layer can express — still a real
# narrowing over "every internal network".
#
# The narrowing matters more here than for an API port. An unauthenticated Redis
# is a remote-code-execution primitive (CONFIG SET dir + SAVE), and while the
# role sets requirepass and renames CONFIG away, that is defence in depth rather
# than a reason to widen the reachable set.
locals {
  llm_redis_services_rules = [
    { proto = "tcp", dport = tostring(local.svc_ports.redis_default), source = var.ai_network, comment = "LLM router spend store (TCP ${local.svc_ports.redis_default}) from the ai VLAN only" },
  ]
}

resource "proxmox_virtual_environment_cluster_firewall_security_group" "llm_redis_services" {
  count   = var.manage_shared ? 1 : 0
  name    = "llm-redis-svc"
  comment = "LLM router spend store (${local.svc_ports.redis_default}) from the ai VLAN"

  dynamic "rule" {
    for_each = local.llm_redis_services_rules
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

resource "proxmox_virtual_environment_firewall_options" "llm_redis_container" {
  for_each = var.container_ids_in_scope == null ? var.llm_redis_container_ids : {
    for key, guest in var.llm_redis_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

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

resource "proxmox_virtual_environment_firewall_rules" "llm_redis_container" {
  for_each = var.container_ids_in_scope == null ? var.llm_redis_container_ids : {
    for key, guest in var.llm_redis_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.llm_redis_services[0].name, "llm-redis-svc")
    comment        = "Spend store from the ai VLAN"
  }

  # Outbound INTERNAL only, and deliberately no outbound_https. This guest
  # serves one port to one VLAN and originates nothing toward the internet; apt
  # reaches the internal cacher over the same internal egress. Omitting the WAN
  # rule keeps a data store off the list of things that can call out.
  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name, "outbound-internal")
    comment        = "Outbound to internal (DNS, NTP, apt cacher)"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.llm_redis_container]
}
