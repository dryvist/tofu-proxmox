# AI orchestration tier root locals — the AI VLAN CIDR and tag-driven container-id
# maps fed to modules/firewall. Extracted from locals.tf (sibling of ingress.tf)
# to keep that file under the shared _file-size 12 KB error threshold.
locals {
  # AI VLAN CIDR — least-privilege source for the Cribl Edge OTLP ingest path.
  # nonsensitive(): a single VLAN CIDR must flow into the firewall module input;
  # the full network_cidrs map stays sensitive.
  ai_network = nonsensitive(var.network_cidrs["ai"])

  # AI orchestration LXCs (ai-orchestration tag): n8n, Hatchet, Dify,
  # LangFlow, LangGraph, agent-exec. Inbound service ports from internal,
  # or from the ingress only, with the AI network added for the LangGraph API.
  # Outbound internal/HTTPS (model endpoints, external APIs). Crawl4AI and specialist-eval
  # guests use their dedicated profiles even if they also carry ai-orchestration.
  # agent-exec is egress-only (no UI rule fires).
  ai_orchestration_container_ids = {
    for k, v in var.containers : k => v.vm_id
    if contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.ai_orchestration) &&
    !contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.specialist_eval) &&
    !contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.crawl4ai)
  }

  # Draw.io shares the Docker AI guest's existing orchestration firewall
  # profile; the service tag adds only its dedicated inbound security group.
  # Derive eligibility from the base firewall set so exclusions such as
  # specialist-eval and crawl4ai stay consistent with the attached rules.
  next_ai_drawio_tagged_container_ids = {
    for k, v in var.containers : k => v.vm_id
    if contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.next_ai_drawio)
  }

  next_ai_drawio_container_ids = {
    for k, v in var.containers : k => v.vm_id
    if contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.next_ai_drawio) &&
    contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.docker_ai) &&
    contains(keys(local.ai_orchestration_container_ids), k)
  }

  # Evaluation guests carry one platform tag alongside specialist-eval. Keep
  # unrecognised or ambiguous platform tags in the set so the firewall check
  # can flag them while leaving their service-port group unattached.
  specialist_eval_container_ids = {
    for k, v in var.containers : k => {
      vm_id = v.vm_id
      platform_tag = try(one([
        for tag in coalesce(try(v.tags, null), []) : tag
        if contains([
          local.firewall_container_tags.sim_eval,
          local.firewall_container_tags.langflow_eval,
          local.firewall_container_tags.dify_eval,
        ], tag)
      ]), "")
    }
    if contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.specialist_eval)
  }

  # Langfuse LLM-observability LXC (langfuse tag): web + OTLP ingest on 3000.
  langfuse_container_ids = {
    for k, v in var.containers : k => v.vm_id
    if contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.langfuse)
  }

  # Arize Phoenix LLM-observability LXC (phoenix tag): the Langfuse sibling —
  # UI + OTLP/HTTP ingest (6006), OTLP/gRPC ingest (4317), metrics (9090).
  phoenix_container_ids = {
    for k, v in var.containers : k => v.vm_id
    if contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.phoenix)
  }

  # ClickHouse OLAP store LXC (clickhouse tag): observability backing store.
  clickhouse_container_ids = {
    for k, v in var.containers : k => v.vm_id
    if contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.clickhouse)
  }

  # AI runner LXCs (ai-github tag): headless coding-agent guests in the
  # `ai-github` egress profile. See modules/firewall/ai_runner_rules.tf — tight
  # egress (internal DNS/NTP/OpenBao/syslog + outbound HTTPS only), no blanket internal.
  # Other profiles (ai-terrakube, ai-full-net) are follow-ups: each is a new tag
  # + rules file, this map stays scoped to ai-github.
  ai_github_container_ids = {
    for k, v in var.containers : k => v.vm_id
    if contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.ai_github)
  }

  # agentgateway MCP/LLM/A2A data-plane proxy (agentgateway tag). Inbound proxy
  # (8080) from internal AI agents/tools + admin UI (15000) from internal;
  # outbound internal (local LLM fabric) + HTTPS (external MCP servers, LLM APIs).
  agentgateway_container_ids = {
    for k, v in var.containers : k => v.vm_id
    if contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.agentgateway)
  }

  # AI runner LXCs (ai-terrakube tag): headless OpenTofu runners for the private
  # Terrakube backend. See modules/firewall/ai_terrakube_rules.tf — internal-only
  # egress (DNS/NTP/OpenBao + Terrakube API/registry + RustFS S3), NO WAN.
  ai_terrakube_container_ids = {
    for k, v in var.containers : k => v.vm_id
    if contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.ai_terrakube)
  }

  # AI agent-pool LXCs (ai-proxied tag): the long-lived pooled agent guests.
  # See modules/firewall/ai_proxied_rules.tf — internal DNS/NTP/OpenBao/syslog + the
  # Squid proxy + Cribl log ingest, and NO direct 443-to-any. The per-CLI
  # distinction (claude/codex/agy) is a Squid ACL group, not a separate tag:
  # at L3/L4 those profiles are identical.
  ai_proxied_container_ids = {
    for k, v in var.containers : k => v.vm_id
    if contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.ai_proxied)
  }

  # Squid egress forward-proxy LXC (squid tag): the agent plane's WAN chokepoint.
  # See modules/firewall/squid_proxy_rules.tf.
  squid_proxy_container_ids = {
    for k, v in var.containers : k => v.vm_id
    if contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.squid)
  }

  # AI runner LXCs (ai-full-net tag): coding-agent guests needing general web
  # access. See modules/firewall/ai_full_net_rules.tf — internal DNS/NTP/OpenBao
  # + outbound HTTPS (443) to any; no blanket internal reach.
  ai_full_net_container_ids = {
    for k, v in var.containers : k => v.vm_id
    if contains(coalesce(try(v.tags, null), []), local.firewall_container_tags.ai_full_net)
  }
}
