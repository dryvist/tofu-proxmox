# Firewall module call, kept separate from main.tf because each service adds
# guest-ID inputs and the shared file-size gate is 12 KB.

# The Prometheus scraper's own address — derived once from the inventory
# (the prometheus-tagged container), never a literal, and reused by every
# service that names it as a trusted source (LLM router today; Hindsight
# metrics + agentgateway metrics below) instead of each re-deriving it.
locals {
  prometheus_scraper_src = try(local.container_address["prometheus"], "")
}

# LLM router — port 4000 accepts only the ingress Traefik instances (the
# routers' one caller through the estate-wide FQDN) and the Prometheus
# scraper, never every internal network. Addresses are derived from ingress
# inventory legs and the monitoring-tagged container, never literals.
locals {
  llm_router_trusted_src = join(",", compact(concat(
    distinct(concat(
      local.ingress_hosts,
      flatten([
        for legs in values(local.ingress_legs) : [
          for leg in values(legs) : leg.address
        ]
      ])
    )),
    [local.prometheus_scraper_src]
  )))
}

# Per-container guest placement: container VM ID (as a string) => the node the
# containers module places it on — same input and node_name expression as the
# containers block in main.tf, so this map cannot drift from actual placement.
locals {
  container_nodes = {
    for k, v in local.containers_with_engine_runtime : tostring(v.vm_id) => v.node_name
    if contains(keys(local.tier_containers), k)
  }

  splunk_vm_nodes = merge(
    {
      for k, v in local.tier_vms : k => v.node_name
      if contains(try(v.tags, []), local.firewall_container_tags.splunk)
    },
    var.manage_shared ? { "splunk-vm" = var.splunk_node_name } : {}
  )

  firewall_container_ids_in_scope = toset(keys(local.container_nodes))
  firewall_vm_ids_in_scope        = toset(concat([for v in values(local.tier_vms) : tostring(v.vm_id)], var.manage_shared ? [tostring(module.splunk_vm[0].vm_id)] : []))
}

# Firewall module - rules for Splunk and containers
module "firewall" {
  source = "../firewall"

  node_name     = var.proxmox_node
  manage_shared = var.manage_shared

  # The adopted Splunk VM can live away from the default Proxmox node;
  # tagged Splunk VMs retain the node declared in their own VM input.
  splunk_node_name = var.splunk_node_name
  splunk_vm_nodes  = local.splunk_vm_nodes

  # Container firewall resources resolve their node per guest from this map.
  container_nodes        = local.container_nodes
  container_ids_in_scope = local.firewall_container_ids_in_scope
  vm_ids_in_scope        = local.firewall_vm_ids_in_scope

  splunk_vm_ids = merge(
    {
      for k, v in var.vms : k => v.vm_id
      if contains(try(v.tags, []), local.firewall_container_tags.splunk)
    },
    var.manage_shared ? { "splunk-vm" = module.splunk_vm[0].vm_id } : {}
  )

  splunk_container_ids = {
    for k, v in var.containers : k => v.vm_id
    if contains(try(v.tags, []), local.firewall_container_tags.splunk)
  }

  # Pipeline containers: HAProxy (haproxy tag) and Cribl Edge (cribl + edge tags)
  # These receive syslog and NetFlow data from network devices
  pipeline_container_ids = local.pipeline_container_ids

  # Notification containers: Mailpit and ntfy (notifications tag)
  notification_container_ids = local.notification_container_ids

  # Vector database containers: Qdrant (vectordb tag)
  vectordb_container_ids = local.vectordb_container_ids

  # Hindsight agent-memory containers (hindsight tag) — API 8888 / CP UI 9999
  hindsight_container_ids = local.hindsight_container_ids

  # Shared trusted source for every service metrics endpoint the Prometheus
  # scraper reads directly (Hindsight /metrics on the API port, agentgateway's
  # stats server) — same derivation llm_router_trusted_src uses above.
  prometheus_scraper_trusted_src = local.prometheus_scraper_src

  # RAG engine containers: LlamaIndex (rag tag)
  rag_container_ids = local.rag_container_ids

  # APT caching proxy containers: apt-cacher-ng (apt-cache tag)
  apt_cacher_ng_container_ids = local.apt_cacher_ng_container_ids

  # Pepper can reach the cache guest networks used to publish package URLs.
  package_cache_destinations = local.cache_proxy_firewall_destinations
  image_cache_destinations   = local.image_cache_firewall_destinations

  # Git mirror containers: only ingress proxies reach either listener.
  git_mirror_container_ids = local.git_mirror_container_ids
  git_mirror_ingress_src   = local.git_mirror_ingress_src
  # Same ingress-host derivation as the Git mirror listeners.
  hatchet_health_ingress_src = local.git_mirror_ingress_src
  git_mirror_trusted_src     = local.git_mirror_trusted_src

  # Cribl Stream containers: cribl + stream tags (receives from Edge, routes to Splunk)
  cribl_stream_container_ids = local.cribl_stream_container_ids

  # Cribl Edge containers: cribl + edge tags — subset of pipeline_container_ids
  # that gets license-telemetry HTTPS egress
  cribl_edge_container_ids = local.cribl_edge_container_ids

  # Object storage (object-storage tag) — RustFS.
  s3_container_ids = local.s3_container_ids

  # OpenBao secrets-management containers (openbao tag)
  openbao_container_ids = local.openbao_container_ids

  # Postgres + Nautobot + Vikunja + Homebox containers — 5432 / 8080 / 3456 / 7745 from internal
  postgres_container_ids    = local.postgres_container_ids
  database_consumers        = var.database_consumers
  nautobot_container_ids    = local.nautobot_container_ids
  vikunja_container_ids     = local.vikunja_container_ids
  homebox_container_ids     = local.homebox_container_ids
  immich_container_ids      = local.immich_container_ids
  mcp_gateway_container_ids = local.mcp_gateway_container_ids
  authelia_container_ids    = local.authelia_container_ids
  zammad_container_ids      = local.zammad_container_ids
  homarr_container_ids      = local.homarr_container_ids
  homepage_container_ids    = local.homepage_container_ids
  glance_container_ids      = local.glance_container_ids
  wall_container_ids        = local.wall_container_ids
  status_container_ids      = local.status_container_ids
  grafana_container_ids     = local.grafana_container_ids

  # YouTrack + Leantime containers — 8080 / 80 from internal
  youtrack_container_ids = local.youtrack_container_ids
  leantime_container_ids = local.leantime_container_ids

  # Ingress (Traefik HA) containers (ingress tag) — define-disabled guest firewall
  # that pre-allows keepalived VRRP + 80/443 so a later enforcement flip is safe.
  ingress_container_ids = local.ingress_container_ids

  # iDRAC KVM LXC: tagged "idrac" (domistyle/idrac6-based viewers, Docker-in-LXC)
  idrac_kvm_container_ids = local.idrac_kvm_container_ids

  # Network-quality monitoring LXC: tagged "monitoring" (SmokePing + speedtest-exporter)
  monitoring_container_ids = local.monitoring_container_ids

  # LAN-only media LXCs: media tag minus the VPN-locked downloader (its in-guest
  # killswitch is the boundary; see locals-media.tf)
  media_container_ids = local.media_container_ids

  # Hermes guests retain their service rules with tag-selected egress profiles.
  hermes_agent_container_ids  = local.hermes_agent_container_ids
  hermes_pepper_container_ids = local.hermes_pepper_container_ids

  # hermes-ui LXC: tagged "hermes-ui" (companion web UI guest, own tag so its
  # egress can be tightened later without touching the hermes-agent profile)
  hermes_ui_container_ids = local.hermes_ui_container_ids

  herdr_container_ids        = local.herdr_container_ids
  herdr_client_container_ids = local.herdr_client_container_ids
  firecrawl_container_ids    = local.firecrawl_container_ids
  crawl4ai_container_ids     = local.crawl4ai_container_ids

  # AI orchestration LXCs: tagged "ai-orchestration" (n8n, Hatchet, Dify,
  # LangFlow, LangGraph, agent-exec)
  ai_orchestration_container_ids = local.ai_orchestration_container_ids
  next_ai_drawio_container_ids   = local.next_ai_drawio_container_ids
  next_ai_drawio_ingress_src     = local.next_ai_drawio_ingress_src
  next_ai_drawio_mcp_src         = local.next_ai_drawio_mcp_src

  # Langfuse LLM-observability LXC: tagged "langfuse"
  langfuse_container_ids = local.langfuse_container_ids

  # Specialist evaluation LXCs: specialist-eval plus one platform tag.
  specialist_eval_container_ids = local.specialist_eval_container_ids

  # Arize Phoenix LLM-observability LXC: tagged "phoenix"
  phoenix_container_ids = local.phoenix_container_ids

  # ClickHouse OLAP store LXC: tagged "clickhouse"
  clickhouse_container_ids = local.clickhouse_container_ids

  # LLM fabric LXCs: router, fast-server, small-router, and classifier roles.
  llm_router_container_ids           = local.llm_router_container_ids
  llm_fast_container_ids             = local.llm_fast_container_ids
  llm_gpu_small_router_container_ids = local.llm_gpu_router_ids
  llm_classify_container_ids         = local.llm_classify_container_ids
  llm_router_trusted_src             = local.llm_router_trusted_src

  # NVIDIA DCGM metrics: exactly the containers selected by the
  # gpu-passthrough guard, excluding CPU-pool guests.
  gpu_telemetry_container_ids = local.gpu_telemetry_container_ids

  # Shared spend store for the router pool (llm-redis tag). Reachable from the
  # ai VLAN only — one client population, and an unauthenticated Redis is an RCE
  # primitive, so it does not get the estate-wide internal scope its neighbours
  # have.
  llm_redis_container_ids = local.llm_redis_container_ids

  # agentgateway MCP/LLM/A2A data-plane proxy (agentgateway tag).
  agentgateway_container_ids = local.agentgateway_container_ids

  # AI runner LXCs (ai-github tag) — headless coding agents, tight egress profile.
  ai_github_container_ids = local.ai_github_container_ids

  # AI runner LXCs (ai-terrakube tag) — headless OpenTofu runners, internal-only
  # egress (no WAN). ai-full-net tag — coding agents with general 443-to-any.
  ai_terrakube_container_ids = local.ai_terrakube_container_ids
  ai_full_net_container_ids  = local.ai_full_net_container_ids

  # AI agent pool (ai-proxied tag) + its Squid egress chokepoint (squid tag).
  # The pooled agents hold NO direct WAN rule; Squid is their only way out.
  ai_proxied_container_ids  = local.ai_proxied_container_ids
  squid_proxy_container_ids = local.squid_proxy_container_ids

  # Per-agent firewall model: container IDs and owned system slugs come from
  # the roster; service ports and the ingress VIP are derived above.
  agent_containers   = local.agent_firewall_containers
  agent_system_ports = local.agent_system_port_catalog
  agent_system_hosts = local.agent_system_hosts
  agent_ingress_vip  = local.ingress_vip

  hermes_webapp_container_ids = local.hermes_webapp_container_ids
  hermes_webapp_ingress_src   = local.git_mirror_ingress_src

  # AI sandbox VM (agent-sandbox tag): untrusted-agent Docker host; HTTPS in
  # from the ingress Traefik instances only.
  ai_sandbox_vm_ids      = local.ai_sandbox_vm_ids
  ai_sandbox_ingress_src = local.ai_sandbox_ingress_src

  # Honeypots (honeypot/notify/tpot tags); filters in locals-honeypot.tf.
  honeypot_container_ids        = local.honeypot_container_ids
  honeypot_notify_container_ids = local.honeypot_notify_container_ids
  tpot_vm_ids                   = local.tpot_vm_ids
  rdp_vm_ids                    = local.rdp_vm_ids

  # Pipeline constants: single source of truth for service ports (DRY)
  pipeline_constants = local.pipeline_constants

  management_network = local.management_network
  splunk_network     = join(",", local.splunk_network_ips)
  # Derived from the private RustFS VLAN CIDR map (locals.tf) — no committed ranges.
  internal_networks = local.internal_networks
  # AI VLAN CIDR — least-privilege source scope for the Cribl Edge OTLP ingest.
  ai_network = local.ai_network
  # Per-VLAN CIDR map for zero-trust rule source scoping (staged disabled).
  network_cidrs = nonsensitive(var.network_cidrs)

  splunk_subnet_sources     = var.splunk_subnet_sources
  splunk_web_sources        = var.splunk_web_sources
  splunk_mgmt_sources       = var.splunk_mgmt_sources
  splunk_hec_sources        = var.splunk_hec_sources
  splunk_forwarding_sources = var.splunk_forwarding_sources

  depends_on = [module.vms, module.containers, module.splunk_vm]
}
