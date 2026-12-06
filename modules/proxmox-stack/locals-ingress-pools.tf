# Ingress HA backend POOLS — split from locals-ingress-backends.tf so both
# files stay under the shared _file-size workflow's 12 KB error threshold
# (locals merge across files in the module, same split as locals-ingress-ha.tf).
locals {
  # Generic tag-keyed HA backend pools (DRY: one derivation for every pooled
  # service instead of a copy-pasted keys/addresses local pair per app). Every
  # LXC carrying the tag joins that tag's pool; the sort keeps route rendering
  # deterministic; skip-missing-peers falls out naturally (an undeclared or
  # gated-off instance simply isn't in var.containers). Adding the next pooled
  # app = add its tag here + one route entry below — nothing else.
  pooled_backend_tags = [
    local.firewall_container_tags.hindsight,
    local.firewall_container_tags.zammad,
    local.firewall_container_tags.firecrawl,
    local.firewall_container_tags.llm_router,
    local.firewall_container_tags.docker_ai,
  ]
  tag_backend_pools = {
    for tag in local.pooled_backend_tags : tag => [
      for k in sort([
        for k, v in var.containers : k
        if contains(coalesce(try(v.tags, null), []), tag)
      ]) : local.container_address[k]
    ]
  }

  # OpenBao Raft HA pool: standby peers forward to the active node; the
  # health-check path below deliberately evicts standbys (see route comment).
  #
  # Deliberately NOT folded into the generic tag_backend_pools map above (which
  # stays local.container_address/IP-addressed for hindsight/zammad/
  # agentgateway): openbao is addressed by FQDN (<hostname>.<domain>) instead,
  # because every container already gets a <hostname>.<domain> A record from
  # the technitium_dns role regardless of dhcp/static addressing, and Traefik
  # re-resolves that name on every health-check probe. A bare-IP backend
  # instead bakes in a point-in-time address that silently goes stale the
  # moment a peer is rebuilt on a different node — exactly the failure mode
  # that dropped this route to zero healthy backends after an out-of-band peer
  # rebuild (the same class of drift that forced the temporary traefik/
  # technitium-dns host_vars overrides after a node hardware failure, Zammad
  # #17136): the FQDN keeps resolving through a DNS fix alone, with no
  # ansible-proxmox-apps re-converge required. Widening every pool to FQDN is a
  # bigger blast radius than this incident fix warrants — scoped to openbao only.
  openbao_backends = [
    for k in sort([
      for k, v in var.containers : k
      if contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.openbao)
    ]) : "${local.guest_hostname_containers[k]}.${var.domain}"
  ]

  # LiteLLM router pool: THE fabric endpoint (https://llm.<domain>/v1) for every
  # consumer, load-balanced across the stateless router guests. Was name-keyed
  # to the original three (predating the tag convention); folded into the
  # generic tag pool above so a new router guest joins by carrying the
  # llm-router tag alone, the same as every other pooled service.
  llm_router_backends = local.tag_backend_pools["llm-router"]
  # A local-first consumer can order candidates by the same tagged router
  # members used in llm_router_backends, with each backend address mapped to
  # its declared node_name.
  llm_router_backend_nodes = {
    for k, v in var.containers : local.container_address[k] => v.node_name
    if contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.llm_router)
  }

  # Hindsight agent-memory pool: stateless replicas (all state in the ai-VLAN
  # Postgres cluster), no sticky. Clients — agentgateway's MCP target, Hermes
  # remote memory, Claude Code — all dial the one pooled hostname.
  hindsight_backends = local.tag_backend_pools["hindsight"]

  # Firecrawl page-extraction pool. One instance today, but derived by TAG
  # rather than by container name on purpose: the hostname carries the node
  # digit under the multi-instance naming law, so a name literal here would
  # silently drop the ingress route the moment the guest moves nodes
  # (locals-ingress-backends.tf filters routes whose backend key is absent).
  firecrawl_backends = local.tag_backend_pools["firecrawl"]

  # Docker AI's Hatchet dashboard and engine guests share the same stateless
  # service pool; tag membership keeps desired-state names independent here.
  docker_ai_backends = local.tag_backend_pools[local.firewall_container_tags.docker_ai]

  next_ai_drawio_backends = [
    for k in sort(keys(local.next_ai_drawio_container_ids)) : local.container_address[k]
  ]

  # Zammad HA pool (sticky sessions at the route).
  zammad_backends = local.tag_backend_pools["zammad"]

  # The route's active membership is selected by logical deployment key.
  # Other tagged instances remain deployed but do not join either ingress alias.
  agentgateway_primary_key  = "agentgateway"
  agentgateway_fallback_key = "agentgateway-2"
  agentgateway_tagged_keys = [
    for key, container in var.containers : key
    if contains(coalesce(try(container.tags, null), []), local.firewall_container_tags.agentgateway)
  ]
  agentgateway_ingress_enabled = length(local.agentgateway_tagged_keys) > 0
  agentgateway_backends = local.agentgateway_ingress_enabled ? compact([
    try(local.container_address[local.agentgateway_primary_key], null)
  ]) : []
  agentgateway_fallback_backends = local.agentgateway_ingress_enabled ? compact([
    try(local.container_address[local.agentgateway_fallback_key], null)
  ]) : []

  # Cribl Stream OTLP pool: LXCs tagged cribl + stream, fronting the in_otel
  # OTLP/HTTP trace-span listener at otel.<domain>. Two-tag identity (matches
  # cribl_stream_container_ids in locals.tf), so it stays a custom derivation
  # rather than the single-tag generic pool. Stateless per request — no sticky.
  cribl_stream_backends = [
    for k in sort([
      for k, v in var.containers : k
      if contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.cribl) && contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.stream)
    ]) : local.container_address[k]
  ]
}
