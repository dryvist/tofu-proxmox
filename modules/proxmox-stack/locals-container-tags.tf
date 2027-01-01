# Tag values used by firewall container sets and pooled ingress selectors.
# Keep selector literals here so the agent roster guard derives from their source.
locals {
  firewall_container_tags = {
    agentgateway     = "agentgateway"
    ai_full_net      = "ai-full-net"
    ai_github        = "ai-github"
    ai_orchestration = "ai-orchestration"
    ai_proxied       = "ai-proxied"
    ai_terrakube     = "ai-terrakube"
    apt_cache        = "apt-cache"
    authelia         = "authelia"
    clickhouse       = "clickhouse"
    cribl            = "cribl"
    crawl4ai         = "crawl4ai"
    dify_eval        = "dify-eval"
    dns              = "dns"
    docker_ai        = "docker-ai"
    edge             = "edge"
    firecrawl        = "firecrawl"
    git_mirror       = "git-mirror"
    glance           = "glance"
    grafana          = "grafana"
    haproxy          = "haproxy"
    herdr            = "herdr"
    herdr_ui         = "herdr-ui"
    hermes_agent     = "hermes-agent"
    hermes_isolated  = "hermes-isolated"
    hermes_pepper    = "hermes-pepper"
    hermes_ui        = "hermes-ui"
    hindsight        = "hindsight"
    homarr           = "homarr"
    homeassistant    = "homeassistant"
    homebox          = "homebox"
    homepage         = "homepage"
    honeypot         = "honeypot"
    icons            = "icons"
    idrac            = "idrac"
    immich           = "immich"
    immich_ml        = "immich-ml"
    immich_valkey    = "immich-valkey"
    ingress          = "ingress"
    langflow_eval    = "langflow-eval"
    langfuse         = "langfuse"
    leantime         = "leantime"
    llm_fast         = "llm-fast"
    llm_classify     = local.gpu_classify_role_tag
    llm_gpu_router   = "llm-gpu-small-router"
    llm_redis        = "llm-redis"
    llm_router       = "llm-router"
    mcp_gateway      = "mcp-gateway"
    media            = "media"
    monitoring       = "monitoring"
    nautobot         = "nautobot"
    next_ai_drawio   = "next-ai-drawio"
    notifications    = "notifications"
    notify           = "notify"
    object_storage   = "object-storage"
    openbao          = "openbao"
    phoenix          = "phoenix"
    postgres         = "postgres"
    postgres_ai      = "postgres_ai"
    rag              = "rag"
    sim_eval         = "sim-eval"
    specialist_eval  = "specialist-eval"
    squid            = "squid"
    splunk           = "splunk"
    status           = "status"
    stream           = "stream"
    vectordb         = "vectordb"
    vikunja          = "vikunja"
    vpn              = "vpn"
    wall             = "wall"
    youtrack         = "youtrack"
    zammad           = "zammad"
  }

  # Hermes identity tags are pattern-derived, not an enumerated name list: any
  # tag matching the pattern below that is not one of the role tags names a
  # per-agent identity, so adding a new agent identity needs no validation edit
  # here, in agents.tf, or in variables-containers.tf (which mirrors the same
  # rule inline — variable validations cannot read locals).
  # hermes-pepper and hermes-isolated match the pattern but stay on the identity
  # side: they are profile tags that may only appear alongside hermes-agent, and
  # treating them as identities preserves that requirement.
  hermes_identity_tag_pattern = "^hermes-[a-z][a-z0-9]*$"

  hermes_role_tags = toset([
    local.firewall_container_tags.hermes_agent,
    local.firewall_container_tags.hermes_ui,
  ])

  # Identity tags present in the desired state, for the roster guard in
  # agents.tf: only tags on containers in var.containers are observable there.
  hermes_identity_tags_in_use = sort(distinct(flatten([
    for k, v in var.containers : [
      for t in coalesce(try(v.tags, null), []) : t
      if can(regex(local.hermes_identity_tag_pattern, t)) && !contains(local.hermes_role_tags, t)
    ]
  ])))
}
