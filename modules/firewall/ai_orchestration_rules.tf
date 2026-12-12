# AI orchestration tier firewall resources. The orchestration UIs (n8n, Hatchet,
# Dify, LangFlow, LangGraph) and the agent-exec runtime live on the ai VLAN;
# Langfuse and Phoenix live on the siem VLAN. All are DHCP-first guests behind DROP in/out policies, so each gets
# `dhcp = true` (same reason as s3_rules.tf). The Cribl Edge OTLP
# ingest rule (from the ai VLAN) is attached to the pipeline containers in
# container_rules.tf; this file owns the app-side guests.
#
# Rule data lives here (not in locals.tf) so that file stays under the shared
# _file-size 12 KB error threshold. local.svc_ports / local.internal_src are
# defined in locals.tf — cross-file local refs resolve within the module.
locals {
  # AI VLAN CIDR — least-privilege source for the Cribl Edge OTLP ingest path
  # (only AI-orchestration apps emit OpenTelemetry). Inter-VLAN policy is also
  # enforced at UniFi; this scopes the Proxmox guest firewall to match.
  ai_src = var.ai_network

  # AI orchestration UIs and APIs (n8n, Hatchet, Dify, LangFlow, LangGraph) — inbound from internal
  # so admins and internal clients reach the services; egress (model endpoints, external APIs) via
  # outbound internal/HTTPS groups on the container. LangGraph opens two ports: its
  # in-memory `langgraph dev` API and the self-hosted Agent Chat UI that fronts it.
  # Ports DRY from pipeline_constants.
  ai_orchestration_services_rules = concat([
    { proto = "tcp", dport = tostring(local.svc_ports.n8n_web), source = local.internal_src, comment = "n8n web UI (TCP ${local.svc_ports.n8n_web}) from internal" },
    { proto = "tcp", dport = tostring(local.svc_ports.hatchet_web), source = local.internal_src, comment = "Hatchet web UI (TCP ${local.svc_ports.hatchet_web}) from internal" },
    { proto = "tcp", dport = tostring(local.svc_ports.hatchet_grpc), source = local.internal_src, comment = "Hatchet engine gRPC (TCP ${local.svc_ports.hatchet_grpc}) from internal" },
    { proto = "tcp", dport = tostring(local.svc_ports.langflow_web), source = local.internal_src, comment = "LangFlow web UI (TCP ${local.svc_ports.langflow_web}) from internal" },
    { proto = "tcp", dport = tostring(local.svc_ports.dify_web), source = local.internal_src, comment = "Dify web UI (TCP ${local.svc_ports.dify_web}) from internal" },
    { proto = "tcp", dport = tostring(local.svc_ports.langgraph_api), source = local.internal_src, comment = "LangGraph server API (TCP ${local.svc_ports.langgraph_api}) from internal" },
    { proto = "tcp", dport = tostring(local.svc_ports.agent_chat_ui_web), source = local.internal_src, comment = "LangGraph Agent Chat UI (TCP ${local.svc_ports.agent_chat_ui_web}) from internal" },
    { proto = "tcp", dport = tostring(local.svc_ports.docling_serve_api), source = local.internal_src, comment = "docling-serve convert API (TCP ${local.svc_ports.docling_serve_api}) from internal" },
    # Only the ingress health checker probes the engine health listener; omitted without an ingress address.
    ], var.hatchet_health_ingress_src == "" ? [] : [
    { proto = "tcp", dport = tostring(local.svc_ports.hatchet_health), source = var.hatchet_health_ingress_src, comment = "Hatchet engine health (TCP ${local.svc_ports.hatchet_health}) from ingress" },
  ])

  # Langfuse — web UI + OTLP-receive on the same port (path-based). Inbound from
  # internal covers both the admin UI and Cribl's trace push from the pipeline VLAN.
  langfuse_services_rules = [
    { proto = "tcp", dport = tostring(local.svc_ports.langfuse_web), source = local.internal_src, comment = "Langfuse web + OTLP ingest (TCP ${local.svc_ports.langfuse_web}) from internal" },
  ]

  # Arize Phoenix — the Langfuse sibling. Web UI + OTLP/HTTP ingest share one
  # port; OTLP/gRPC ingest and the Prometheus metrics endpoint are separate
  # ports, all inbound from internal.
  phoenix_services_rules = [
    { proto = "tcp", dport = tostring(local.svc_ports.phoenix_web), source = local.internal_src, comment = "Phoenix web + OTLP/HTTP ingest (TCP ${local.svc_ports.phoenix_web}) from internal" },
    { proto = "tcp", dport = tostring(local.svc_ports.phoenix_grpc), source = local.internal_src, comment = "Phoenix OTLP/gRPC ingest (TCP ${local.svc_ports.phoenix_grpc}) from internal" },
    { proto = "tcp", dport = tostring(local.svc_ports.phoenix_metrics), source = local.internal_src, comment = "Phoenix Prometheus metrics (TCP ${local.svc_ports.phoenix_metrics}) from internal" },
    { proto = "tcp", dport = tostring(local.svc_ports.phoenix_postgres_exporter), source = local.internal_src, comment = "Phoenix database exporter metrics (TCP ${local.svc_ports.phoenix_postgres_exporter}) from internal" },
  ]

  # ClickHouse query protocols are internal; Prometheus metrics use the
  # inventory-derived scraper source.
  clickhouse_services_rules = [
    { proto = "tcp", dport = tostring(local.svc_ports.clickhouse_http), source = local.internal_src, comment = "ClickHouse HTTP (TCP ${local.svc_ports.clickhouse_http}) from internal" },
    { proto = "tcp", dport = tostring(local.svc_ports.clickhouse_native), source = local.internal_src, comment = "ClickHouse native protocol (TCP ${local.svc_ports.clickhouse_native}) from internal" },
    { proto = "tcp", dport = tostring(local.svc_ports.clickhouse_metrics), source = var.prometheus_scraper_trusted_src, comment = "ClickHouse Prometheus metrics (TCP ${local.svc_ports.clickhouse_metrics}) from the Prometheus scraper" },
  ]

  # OTEL ingest on Cribl Edge — native OTLP sources, one port per signal type
  # (traces/metrics/logs, gRPC+HTTP). Scoped to the AI VLAN (ai_src): only the
  # AI-orchestration apps emit here. All ports are TCP. DRY from pipeline_constants.
  otel_ingest_rules = [
    { proto = "tcp", dport = join(",", [
      tostring(local.svc_ports.otel_traces_grpc), tostring(local.svc_ports.otel_traces_http),
      tostring(local.svc_ports.otel_metrics_grpc), tostring(local.svc_ports.otel_metrics_http),
      tostring(local.svc_ports.otel_logs_grpc), tostring(local.svc_ports.otel_logs_http),
    ]), source = local.ai_src, comment = "OTLP ingest (traces/metrics/logs gRPC+HTTP) from the AI VLAN" },
  ]
}

# AI orchestration containers (n8n, Hatchet, Dify, LangFlow, LangGraph, agent-exec)

resource "proxmox_virtual_environment_firewall_options" "ai_orchestration_container" {
  for_each = var.container_ids_in_scope == null ? var.ai_orchestration_container_ids : {
    for key, guest in var.ai_orchestration_container_ids : key => guest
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

resource "proxmox_virtual_environment_firewall_rules" "ai_orchestration_container" {
  for_each = var.container_ids_in_scope == null ? var.ai_orchestration_container_ids : {
    for key, guest in var.ai_orchestration_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  # agent-exec is an egress-only runtime (no web UI) — skip the UI security group
  # for it so the UI ports are not opened on a guest that never serves them.
  dynamic "rule" {
    for_each = each.key != "agent-exec" ? [1] : []
    content {
      security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.ai_orchestration_services[0].name, "ai-orch-svc")
      comment        = "AI orchestration services (n8n, Hatchet, Dify, LangFlow, LangGraph)"
    }
  }

  dynamic "rule" {
    for_each = contains(keys(var.next_ai_drawio_container_ids), each.key) ? [1] : []
    content {
      security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.next_ai_drawio_services[0].name, "drawio-svc")
      comment        = "Next AI Draw.io web and MCP listeners"
    }
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name, "outbound-internal")
    comment        = "Outbound to internal (model endpoints, Cribl OTLP, DNS)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name, "outbound-https")
    comment        = "Outbound HTTPS (external model APIs, package installs)"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.ai_orchestration_container]
}

# Langfuse container (LLM observability — web + OTLP ingest on 3000)

resource "proxmox_virtual_environment_firewall_options" "langfuse_container" {
  for_each = var.container_ids_in_scope == null ? var.langfuse_container_ids : {
    for key, guest in var.langfuse_container_ids : key => guest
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

resource "proxmox_virtual_environment_firewall_rules" "langfuse_container" {
  for_each = var.container_ids_in_scope == null ? var.langfuse_container_ids : {
    for key, guest in var.langfuse_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.langfuse_services[0].name, "langfuse-svc")
    comment        = "Langfuse web + OTLP ingest (3000)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name, "outbound-internal")
    comment        = "Outbound to internal (object store, DNS)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name, "outbound-https")
    comment        = "Outbound HTTPS (updates/telemetry)"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.langfuse_container]
}

# Phoenix container (LLM observability — web + OTLP/HTTP 6006, OTLP/gRPC 4317,
# metrics 9090). The Langfuse sibling on the same VLAN.

resource "proxmox_virtual_environment_firewall_options" "phoenix_container" {
  for_each = var.container_ids_in_scope == null ? var.phoenix_container_ids : {
    for key, guest in var.phoenix_container_ids : key => guest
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

resource "proxmox_virtual_environment_firewall_rules" "phoenix_container" {
  for_each = var.container_ids_in_scope == null ? var.phoenix_container_ids : {
    for key, guest in var.phoenix_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.phoenix_services[0].name, "phoenix-svc")
    comment        = "Phoenix web + OTLP ingest (6006/4317) + metrics (9090)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name, "outbound-internal")
    comment        = "Outbound to internal (object store, DNS)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name, "outbound-https")
    comment        = "Outbound HTTPS (updates/telemetry)"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.phoenix_container]
}
