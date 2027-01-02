# Tests for firewall module rule generation
#
# Verifies the DRY source-joining approach: one rule per protocol/port combo,
# using comma-joined CIDRs as source, instead of one rule per network.
# Rule count must be independent of internal_networks list length.

mock_provider "proxmox" {}

variables {
  node_name          = "proxmox-1"
  management_network = "192.168.10.0/24"
  splunk_network     = "192.168.20.200"
  internal_networks  = ["192.168.0.0/16"]
  ai_network         = "192.168.50.0/24"
  # Ingress Traefik instances + the Prometheus scraper, not internal_networks.
  llm_router_trusted_src = "192.168.10.7,192.168.10.8,192.168.20.30"
  # The Prometheus scraper's own address, reused by Hindsight/agentgateway
  # metrics rules below.
  prometheus_scraper_trusted_src = "192.168.20.30"
  pipeline_constants = {
    service_ports = {
      haproxy_stats     = 8404
      splunk_web        = 8000
      splunk_hec        = 8088
      splunk_mgmt       = 8089
      splunk_forwarding = 9997
      cribl_edge_api    = 9420
      cribl_stream_api  = 9000
      # Cribl S2S + Prometheus remote_write (referenced by pipeline/cribl_stream rules)
      cribl_s2s           = 10300
      cribl_s2s_metrics   = 10360
      cribl_pve_metrics   = 10370
      vikunja_task_events = 10371
      cribl_prometheus_rw = 9201
      apt_cacher_ng       = 3142
      pypi_cache          = 3141
      npm_cache           = 4873
      raw_cache           = 8081
      zot_web             = 5000
      # Agent-plane egress forward proxy (referenced by ai_proxied/squid rules)
      squid_proxy    = 3128
      vpn_exit_proxy = 8888
      # Object storage (RustFS) — referenced by s3_services_rules
      object_storage_s3      = 9000
      object_storage_console = 9001
      openbao_api            = 8200
      openbao_cluster        = 8201
      postgres_default       = 5432
      redis_default          = 6379
      nautobot_web           = 8080
      vikunja_web            = 3456
      youtrack_web           = 8080
      leantime_web           = 80
      homebox_web            = 7745
      immich_web             = 2283
      immich_ml              = 3003
      immich_valkey          = 6379
      homarr_web             = 7575
      # Estate dashboards alongside Homarr (referenced by homepage/glance rules)
      homepage_web = 3000
      glance_web   = 8080
      # Server-room wall (referenced by wall_rules)
      wall_web = 8080
      # Status guest (referenced by status_rules)
      gatus_web       = 8080
      uptime_kuma_web = 3001
      # Grafana observability guest (referenced by grafana rules)
      grafana_web     = 3000
      victoriametrics = 8428
      vmauth          = 8427
      authelia_portal = 9091
      zammad_web      = 8080
      # MCP gateway web/API (referenced by mcp_gateway_services_rules)
      mcp_gateway_web = 4444
      ntp             = 123
      idrac_kvm_r410  = 5410
      idrac_kvm_r710  = 5710
      # monitoring ports (own alignment group — longest key in the map)
      smokeping_web      = 80
      speedtest_exporter = 9798
      smokeping_prober   = 9374
      blackbox_exporter  = 9115
      atlas_exporter     = 9400
      dcgm_exporter      = 9400
      irtt               = 2112
      technitium_web     = 5380
      prometheus_web     = 9090
      node_exporter      = 9100
      zfs_exporter       = 9134
      # LLM fabric + agentgateway (referenced by llm_fabric/agentgateway rules)
      llm_fast_api         = 10434
      llm_gpu_serving_api  = 10440
      llm_fast_trial_api   = 10436
      llm_classify_api     = 8000
      llm_router_api       = 4000
      agentgateway_proxy   = 8080
      agentgateway_admin   = 15000
      agentgateway_metrics = 15020
      # Hermes inbound webhook receiver + job API (referenced by hermes_webhook_services_rules)
      hermes_webhook   = 8644
      hermes_api       = 8642
      hermes_a2a       = 9901
      hermes_dashboard = 8080
      hermes_webapp    = 9120
      # hermes-ui companion web apps (referenced by hermes_ui_services_rules)
      hermes_ui_workspace       = 3000
      hermes_ui_mission_control = 3001
      # herdr-remote relay + dashboard (referenced by herdr_client_services_rules)
      herdr_relay_ws = 8375
      # Orca server on the herdr runtime (referenced by herdr_runtime_services_rules)
      orca_server = 6768
      # AI orchestration + observability (referenced by ai_orchestration rules)
      n8n_web                   = 5678
      crawl4ai_api              = 11235
      searxng_api               = 8080
      hatchet_web               = 8090
      hatchet_grpc              = 7072
      hatchet_health            = 8733
      next_ai_drawio_web        = 3070
      next_ai_drawio_mcp        = 3071
      dify_web                  = 80
      langflow_web              = 7860
      langfuse_web              = 3000
      phoenix_web               = 6006
      phoenix_grpc              = 4317
      phoenix_metrics           = 9090
      phoenix_postgres_exporter = 9187
      langfuse_redis_exporter   = 9121
      clickhouse_http           = 8123
      clickhouse_native         = 9000
      clickhouse_metrics        = 9363
      langgraph_api             = 8124
      agent_chat_ui_web         = 3000
      docling_serve_api         = 5001
      otel_traces_grpc          = 4317
      otel_traces_http          = 4318
      otel_metrics_grpc         = 4327
      otel_metrics_http         = 4328
      otel_logs_grpc            = 4337
      otel_logs_http            = 4338
    }
    syslog_ports = {
      default   = 514
      unifi     = 1514
      palo_alto = 1515
      cisco_asa = 1516
      linux     = 1517
      windows   = 1518
    }
    syslog_port_map = {
      unifi     = { standard = 514, high = 1514, index = "unifi", sourcetype = "ubiquiti:unifi" }
      palo_alto = { standard = 515, high = 1515, index = "firewall", sourcetype = "pan:firewall" }
      cisco_asa = { standard = 516, high = 1516, index = "firewall", sourcetype = "cisco:asa" }
      linux     = { standard = 517, high = 1517, index = "os", sourcetype = "syslog" }
      windows   = { standard = 518, high = 1518, index = "os", sourcetype = "syslog" }
    }
    netflow_ports = {
      unifi = 2055
    }
    notification_ports = {
      mailpit_smtp = 1025
      mailpit_web  = 8025
      ntfy_http    = 8080
    }
    vector_db_ports = {
      qdrant_http = 6333
      qdrant_grpc = 6334
    }
    memory_ports = {
      hindsight_api = 8888
      hindsight_cp  = 9999
    }
    extract_ports = {
      firecrawl_api = 3002
    }
    ai_log_ports = {
      claude_code    = 10311
      codex_cli      = 10312
      agy_cli        = 10313
      copilot_cli    = 10314
      vscode         = 10315
      macstudio_llm  = 10321
      macstudio_gate = 10322
      homelab_llm    = 10323
      openbao_audit  = 10331
    }
    # Media stack web UIs (referenced by media_rules.tf per-guest inbound rules)
    media_ports = {
      qbittorrent_web    = 8080
      prowlarr_web       = 9696
      sonarr_web         = 8989
      radarr_web         = 7878
      plex_web           = 32400
      seerr_web          = 5055
      sortarr_web        = 8787
      lidarr_web         = 8686
      audiobookshelf_web = 13378
    }
    honeypot_ports = {
      apprise_api = 8000
      ftp         = 21
      telnet      = 23
      http        = 80
      https       = 443
      smb         = 445
      tftp        = 69
      snmp        = 161
      ntp         = 123
      sip         = 5060
      mssql       = 1433
      mysql       = 3306
      postgres    = 5432
      rdp         = 3389
      vnc         = 5900
      redis       = 6379
      git         = 9418
      http_proxy  = 8080
    }
    # IaC platform ports (referenced by ai_terrakube_rules.tf egress rules)
    iac_platform_ports = {
      terrakube_ui       = 28080
      terrakube_api      = 28081
      terrakube_registry = 28082
      terrakube_dex      = 28083
      semaphore_web      = 28084
    }
  }
}

# --- internal_src joining ---

run "single_network_no_comma_in_src" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
  }

  assert {
    condition     = local.internal_src == "192.168.0.0/16"
    error_message = "Single network should be the source as-is, got '${local.internal_src}'"
  }
}

run "hatchet_health_inbound_rule_is_ingress_only" {
  command = plan

  variables {
    ai_orchestration_ingress_src = "192.0.2.10,192.0.2.11"
  }

  assert {
    condition = (
      length([
        for rule in proxmox_virtual_environment_cluster_firewall_security_group.ai_orchestration_services[0].rule : rule
        if rule.dport == tostring(var.pipeline_constants.service_ports.hatchet_health)
      ]) == 1 &&
      one([
        for rule in proxmox_virtual_environment_cluster_firewall_security_group.ai_orchestration_services[0].rule : rule
        if rule.dport == tostring(var.pipeline_constants.service_ports.hatchet_health)
      ]).proto == "tcp" &&
      one([
        for rule in proxmox_virtual_environment_cluster_firewall_security_group.ai_orchestration_services[0].rule : rule
        if rule.dport == tostring(var.pipeline_constants.service_ports.hatchet_health)
      ]).source == "192.0.2.10,192.0.2.11"
    )
    error_message = "The ai-orch-svc group must allow Hatchet health on hatchet_health from the ingress addresses only."
  }
}

run "langgraph_ports_take_the_ingress_and_only_the_api_the_ai_network" {
  command = plan

  variables {
    ai_orchestration_ingress_src = "192.0.2.10,192.0.2.11"
  }

  assert {
    condition = alltrue([
      for name, source in {
        langgraph_api     = "${var.ai_orchestration_ingress_src},${var.ai_network}"
        agent_chat_ui_web = var.ai_orchestration_ingress_src
      } :
      [for rule in local.ai_orchestration_services_rules : rule.source if rule.dport == tostring(var.pipeline_constants.service_ports[name])] == [source]
    ])
    error_message = "The LangGraph API must accept only the ingress and the AI network, the chat port only the ingress."
  }
}

run "ingress_only_rules_omitted_without_ingress_src" {
  command = plan

  assert {
    condition = length([
      for rule in proxmox_virtual_environment_cluster_firewall_security_group.ai_orchestration_services[0].rule : rule
      if contains([for name in ["hatchet_health", "langgraph_api", "agent_chat_ui_web"] : tostring(var.pipeline_constants.service_ports[name])], rule.dport)
    ]) == 0
    error_message = "Without an ingress address the Hatchet health and LangGraph rules must be omitted, never opened to a wider source."
  }
}

run "next_ai_drawio_rules_are_restricted_and_added_to_shared_guest" {
  command = plan

  variables {
    ai_orchestration_container_ids = {
      "docker-ai-shared" = 201
      "other-ai"         = 202
    }
    next_ai_drawio_container_ids = { "docker-ai-shared" = 201 }
    next_ai_drawio_ingress_src   = "192.0.2.10,192.0.2.11"
    next_ai_drawio_mcp_src       = "192.0.2.20,192.0.2.21"
  }

  assert {
    condition = (
      length(proxmox_virtual_environment_cluster_firewall_security_group.next_ai_drawio_services[0].rule) == 2 &&
      one([for rule in proxmox_virtual_environment_cluster_firewall_security_group.next_ai_drawio_services[0].rule : rule if rule.dport == "3070"]).source == var.next_ai_drawio_ingress_src &&
      one([for rule in proxmox_virtual_environment_cluster_firewall_security_group.next_ai_drawio_services[0].rule : rule if rule.dport == "3071"]).source == var.next_ai_drawio_mcp_src &&
      alltrue([for rule in proxmox_virtual_environment_cluster_firewall_security_group.next_ai_drawio_services[0].rule : rule.proto == "tcp" && rule.action == "ACCEPT"])
    )
    error_message = "Draw.io web must allow only ingress sources and MCP must allow only LiteLLM router sources on their configured TCP ports."
  }

  assert {
    condition = (
      contains(
        [for rule in proxmox_virtual_environment_firewall_rules.ai_orchestration_container["docker-ai-shared"].rule : rule.security_group],
        proxmox_virtual_environment_cluster_firewall_security_group.ai_orchestration_services[0].name,
        ) && contains(
        [for rule in proxmox_virtual_environment_firewall_rules.ai_orchestration_container["docker-ai-shared"].rule : rule.security_group],
        proxmox_virtual_environment_cluster_firewall_security_group.next_ai_drawio_services[0].name,
        ) && !contains(
        [for rule in proxmox_virtual_environment_firewall_rules.ai_orchestration_container["other-ai"].rule : rule.security_group],
        proxmox_virtual_environment_cluster_firewall_security_group.next_ai_drawio_services[0].name,
      )
    )
    error_message = "The Draw.io group must be additive on the tagged shared guest and absent from unrelated orchestration guests."
  }
}

run "crawl4ai_api_rule_uses_ingress_source_and_stays_out_of_shared_group" {
  command = plan

  variables {
    crawl4ai_container_ids = { service = 201 }
  }

  assert {
    condition = (
      length([
        for rule in proxmox_virtual_environment_cluster_firewall_security_group.crawl4ai_services[0].rule : rule
        if rule.dport == tostring(var.pipeline_constants.service_ports.crawl4ai_api)
      ]) == 1 &&
      one([
        for rule in proxmox_virtual_environment_cluster_firewall_security_group.crawl4ai_services[0].rule : rule
        if rule.dport == tostring(var.pipeline_constants.service_ports.crawl4ai_api)
      ]).proto == "tcp" &&
      one([
        for rule in proxmox_virtual_environment_cluster_firewall_security_group.crawl4ai_services[0].rule : rule
        if rule.dport == tostring(var.pipeline_constants.service_ports.crawl4ai_api)
      ]).source == local.ai_src &&
      length([
        for rule in proxmox_virtual_environment_cluster_firewall_security_group.ai_orchestration_services[0].rule : rule
        if rule.dport == tostring(var.pipeline_constants.service_ports.crawl4ai_api)
      ]) == 0 &&
      [
        for rule in proxmox_virtual_environment_firewall_rules.crawl4ai_container["service"].rule : rule.security_group
        if rule.security_group == proxmox_virtual_environment_cluster_firewall_security_group.crawl4ai_services[0].name
      ] == ["crawl4ai-svc"]
    )
    error_message = "Crawl4AI must use its dedicated group for the shared API port, allow only the AI VLAN ingress source, and stay out of the shared orchestration group."
  }

  assert {
    condition = [
      for rule in proxmox_virtual_environment_cluster_firewall_security_group.crawl4ai_services[0].rule : rule.source
      if rule.dport == tostring(var.pipeline_constants.service_ports.searxng_api)
    ] == [local.ai_src]
    error_message = "The SearXNG port must be open to the AI VLAN only."
  }

  assert {
    condition = toset([for r in proxmox_virtual_environment_firewall_rules.crawl4ai_container["service"].rule : r.security_group]) == toset([
      proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name,
      proxmox_virtual_environment_cluster_firewall_security_group.ai_proxied_egress[0].name,
      "pkg-cache-egress",
      proxmox_virtual_environment_cluster_firewall_security_group.crawl4ai_services[0].name,
    ])
    error_message = "Crawl4AI must attach exactly internal_access, ai_proxied_egress, pkg-cache-egress and crawl4ai_services, with no direct route to the web or to other internal services."
  }
}

run "three_networks_comma_joined_src" {
  command = plan

  variables {
    internal_networks = ["192.168.10.0/24", "192.168.20.0/24", "192.168.30.0/24"]
  }

  assert {
    condition     = local.internal_src == "192.168.10.0/24,192.168.20.0/24,192.168.30.0/24"
    error_message = "Three networks must be comma-joined, got '${local.internal_src}'"
  }
}

# --- Rule counts independent of network count ---

run "syslog_rules_always_four" {
  command = plan

  variables {
    internal_networks = ["192.168.10.0/24", "192.168.20.0/24", "192.168.30.0/24"]
  }

  # UDP 514-518, TCP 514-518, UDP 1514-1518, TCP 1514-1518
  assert {
    condition     = length(local.syslog_rules) == 4
    error_message = "syslog_rules must be exactly 4 (2 protocols × 2 port groups), got ${length(local.syslog_rules)}"
  }
}

run "isolated_networks_reach_only_the_linux_syslog_frontend" {
  command = plan

  variables {
    internal_networks        = ["192.168.10.0/24"]
    network_cidrs            = { apps = "192.168.10.0/24", isolated = "192.0.2.0/24" }
    pipeline_container_ids   = { haproxy = 251, edge = 252 }
    cribl_edge_container_ids = { edge = 252 }
  }

  assert {
    condition = {
      for guest, rules in proxmox_virtual_environment_firewall_rules.pipeline_container : guest => [
        for r in rules.rule : "${r.type} ${r.action} ${r.proto} ${r.dport}" if r.source == "192.0.2.0/24" && r.enabled != false
      ]
      } == {
      haproxy = ["in ACCEPT udp ${var.pipeline_constants.syslog_port_map.linux.standard}"]
      edge    = []
    }
    error_message = "An isolated network must reach the Linux syslog frontend over UDP on HAProxy and nothing on the guests behind it."
  }
}

run "pipeline_services_rules_always_six" {
  command = plan

  variables {
    internal_networks = ["192.168.10.0/24", "192.168.20.0/24", "192.168.30.0/24"]
  }

  # HAProxy stats (8404) + Cribl Edge API (9420) + Cribl Edge HEC input (8088) + Cribl S2S frontend (10300) + Cribl S2S metrics frontend (10360) + Cribl PVE metrics frontend (10370)
  assert {
    condition     = length(local.pipeline_services_rules) == 6
    error_message = "pipeline_services_rules must be exactly 6, got ${length(local.pipeline_services_rules)}"
  }
}

run "netflow_rules_always_one" {
  command = plan

  variables {
    internal_networks = ["192.168.10.0/24", "192.168.20.0/24", "192.168.30.0/24"]
  }

  assert {
    condition     = length(local.netflow_rules) == 1
    error_message = "netflow_rules must be exactly 1 (UDP 2055), got ${length(local.netflow_rules)}"
  }
}

run "outbound_rules_always_three" {
  command = plan

  variables {
    internal_networks = ["192.168.10.0/24", "192.168.20.0/24", "192.168.30.0/24"]
  }

  # TCP + UDP + ICMP outbound
  assert {
    condition     = length(local.outbound_internal_rules) == 3
    error_message = "outbound_internal_rules must be exactly 3 (TCP, UDP, ICMP), got ${length(local.outbound_internal_rules)}"
  }
}

run "cribl_stream_rules_always_seven" {
  command = plan

  variables {
    internal_networks = ["192.168.10.0/24", "192.168.20.0/24", "192.168.30.0/24"]
  }

  # Cribl Stream API (9000) + HEC input (8088) + S2S input (10300) + S2S metrics (10360) + PVE metrics (10370) + Prometheus remote_write (9201) + task tracker events (10371)
  assert {
    condition     = length(local.cribl_stream_services_rules) == 7
    error_message = "cribl_stream_services_rules must be exactly 7, got ${length(local.cribl_stream_services_rules)}"
  }

  assert {
    condition     = local.cribl_stream_services_rules[1].dport == tostring(var.pipeline_constants.service_ports.splunk_hec)
    error_message = "Cribl Stream HEC input must use service_ports.splunk_hec"
  }
}

run "vikunja_task_events_rule_tracks_constant_and_internal_scope" {
  command = plan

  variables {
    internal_networks = ["192.168.10.0/24", "192.168.20.0/24"]
  }

  # Exactly one stream-worker rule for the tracker change-event port (one()
  # fails on zero or several), TCP, sourced from the internal networks.
  assert {
    condition = one([
      for r in local.cribl_stream_services_rules :
      r if r.dport == tostring(var.pipeline_constants.service_ports.vikunja_task_events)
    ]).proto == "tcp"
    error_message = "cribl_stream_services_rules must hold exactly one TCP rule for service_ports.vikunja_task_events"
  }

  assert {
    condition = one([
      for r in local.cribl_stream_services_rules :
      r if r.dport == tostring(var.pipeline_constants.service_ports.vikunja_task_events)
    ]).source == local.internal_src
    error_message = "the vikunja_task_events rule source must be local.internal_src"
  }
}

run "ntp_server_rules_always_one" {
  command = plan

  variables {
    internal_networks = ["192.168.10.0/24", "192.168.20.0/24", "192.168.30.0/24"]
  }

  assert {
    condition     = length(local.ntp_server_rules) == 1
    error_message = "ntp_server_rules must be exactly 1 (UDP 123), got ${length(local.ntp_server_rules)}"
  }
}

run "syslog_rules_source_matches_joined_networks" {
  command = plan

  variables {
    internal_networks = ["192.168.10.0/24", "192.168.20.0/24"]
  }

  assert {
    condition     = local.syslog_rules[0].source == "192.168.10.0/24,192.168.20.0/24"
    error_message = "syslog_rules source must be comma-joined networks, got '${local.syslog_rules[0].source}'"
  }
}

# --- DRY: rule dports are sourced from var.pipeline_constants, not literals ---

run "object_storage_rules_track_constants_port" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
  }

  assert {
    condition     = local.s3_services_rules[0].dport == tostring(var.pipeline_constants.service_ports.object_storage_s3)
    error_message = "s3_services_rules[0].dport must be tostring(pipeline_constants.service_ports.object_storage_s3), got '${local.s3_services_rules[0].dport}'"
  }

  assert {
    condition     = local.s3_services_rules[1].dport == tostring(var.pipeline_constants.service_ports.object_storage_console)
    error_message = "s3_services_rules[1].dport must be tostring(pipeline_constants.service_ports.object_storage_console), got '${local.s3_services_rules[1].dport}'"
  }
}

run "gpu_serving_egress_logs_every_unnamed_target" {
  command = plan

  variables {
    package_cache_destinations = ["192.168.60.0/24"]
  }

  assert {
    condition = [
      for rule in local.llm_fast_egress_rules :
      "${rule.log} ${rule.proto} ${try(rule.dport, "any")} ${rule.dest == null ? "any" : rule.dest}"
      ] == [
      "nolog udp 53,123 192.168.50.0/24",
      "nolog tcp 53 192.168.50.0/24",
      "nolog tcp 3142 192.168.60.0/24",
      "nolog tcp 3141 192.168.60.0/24",
      "nolog tcp 4873 192.168.60.0/24",
      "nolog tcp 8081 192.168.60.0/24",
      "info tcp any 192.168.0.0/16",
      "info udp any 192.168.0.0/16",
      "info icmp any 192.168.0.0/16",
      "info tcp 443 any",
    ]
    error_message = "Named targets come first; every internal target and HTTPS stay allowed with a log line."
  }
}

run "llm_fast_trial_rule_tracks_service_port" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
  }

  assert {
    condition     = local.llm_fast_services_rules[2].dport == tostring(var.pipeline_constants.service_ports.llm_fast_trial_api)
    error_message = "llm_fast_services_rules[2].dport must track the trial service port"
  }
}

run "notification_rules_track_constants_ports" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
  }

  assert {
    condition     = local.notification_services_rules[0].dport == tostring(var.pipeline_constants.notification_ports.mailpit_smtp)
    error_message = "notification rule 0 must track mailpit_smtp constant, got '${local.notification_services_rules[0].dport}'"
  }

  assert {
    condition     = local.notification_services_rules[2].dport == tostring(var.pipeline_constants.notification_ports.ntfy_http)
    error_message = "notification rule 2 must track ntfy_http constant, got '${local.notification_services_rules[2].dport}'"
  }
}

# --- Newly-promoted literals all track pipeline_constants ---

run "syslog_rules_track_constants_ports" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
  }

  # Standard app-facing frontends derived from syslog_port_map.*.standard
  assert {
    condition     = local.syslog_rules[0].dport == "514,515,516,517,518"
    error_message = "syslog_rules[0].dport must be the derived standard 514-518 list, got '${local.syslog_rules[0].dport}'"
  }

  assert {
    condition     = local.syslog_rules[1].dport == "514,515,516,517,518"
    error_message = "syslog_rules[1].dport must be the derived standard 514-518 list, got '${local.syslog_rules[1].dport}'"
  }

  # Pipeline backends derived from syslog_port_map.*.high
  assert {
    condition     = local.syslog_rules[2].dport == "1514,1515,1516,1517,1518"
    error_message = "syslog_rules[2].dport must be the derived 1514:1518 range, got '${local.syslog_rules[2].dport}'"
  }

  assert {
    condition     = local.syslog_rules[3].dport == "1514,1515,1516,1517,1518"
    error_message = "syslog_rules[3].dport must be the derived 1514:1518 range, got '${local.syslog_rules[3].dport}'"
  }
}

run "splunk_forwarding_rule_tracks_constant" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
  }

  assert {
    condition     = local.splunk_services_rules[2].dport == tostring(var.pipeline_constants.service_ports.splunk_forwarding)
    error_message = "splunk_services_rules[2].dport must equal tostring(service_ports.splunk_forwarding), got '${local.splunk_services_rules[2].dport}'"
  }
}

run "ntp_rule_tracks_constant" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
  }

  assert {
    condition     = local.ntp_server_rules[0].dport == tostring(var.pipeline_constants.service_ports.ntp)
    error_message = "ntp_server_rules[0].dport must equal tostring(service_ports.ntp), got '${local.ntp_server_rules[0].dport}'"
  }
}

run "ai_terrakube_egress_tracks_constants_and_has_no_wan" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
  }

  # Terrakube API/registry + RustFS S3 ports derive from constants (no literals).
  assert {
    condition     = local.ai_terrakube_egress_rules[4].dport == tostring(var.pipeline_constants.iac_platform_ports.terrakube_api)
    error_message = "ai_terrakube_egress_rules[4].dport must equal tostring(iac_platform_ports.terrakube_api), got '${local.ai_terrakube_egress_rules[4].dport}'"
  }

  assert {
    condition     = local.ai_terrakube_egress_rules[5].dport == tostring(var.pipeline_constants.iac_platform_ports.terrakube_registry)
    error_message = "ai_terrakube_egress_rules[5].dport must equal tostring(iac_platform_ports.terrakube_registry), got '${local.ai_terrakube_egress_rules[5].dport}'"
  }

  assert {
    condition     = local.ai_terrakube_egress_rules[6].dport == tostring(var.pipeline_constants.service_ports.object_storage_s3)
    error_message = "ai_terrakube_egress_rules[6].dport must equal tostring(service_ports.object_storage_s3), got '${local.ai_terrakube_egress_rules[6].dport}'"
  }

  # Every ai-terrakube egress rule targets internal only — no WAN (null dest).
  assert {
    condition     = alltrue([for r in local.ai_terrakube_egress_rules : r.dest == local.internal_src])
    error_message = "ai_terrakube egress must be internal-only (every rule dest == internal_src), no WAN"
  }
}

run "ai_full_net_egress_is_internal_infra_only" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
  }

  # ai-full-net internal egress is DNS/NTP/OpenBao only (4 rules); WAN is the
  # separately-attached outbound_https group, not this list.
  assert {
    condition     = length(local.ai_full_net_egress_rules) == 4
    error_message = "ai_full_net_egress_rules must be exactly 4 (DNS udp+tcp, NTP, OpenBao), got ${length(local.ai_full_net_egress_rules)}"
  }

  assert {
    condition     = local.ai_full_net_egress_rules[3].dport == tostring(var.pipeline_constants.service_ports.openbao_api)
    error_message = "ai_full_net_egress_rules[3].dport must equal tostring(service_ports.openbao_api), got '${local.ai_full_net_egress_rules[3].dport}'"
  }

  assert {
    condition     = alltrue([for r in local.ai_full_net_egress_rules : r.dest == local.internal_src])
    error_message = "ai_full_net internal egress must be internal-only (every rule dest == internal_src)"
  }
}

run "idrac_kvm_rules_track_constants_ports" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
  }

  assert {
    condition     = local.idrac_kvm_services_rules[0].dport == tostring(var.pipeline_constants.service_ports.idrac_kvm_r410)
    error_message = "idrac_kvm_services_rules[0].dport must equal tostring(service_ports.idrac_kvm_r410), got '${local.idrac_kvm_services_rules[0].dport}'"
  }

  assert {
    condition     = local.idrac_kvm_services_rules[1].dport == tostring(var.pipeline_constants.service_ports.idrac_kvm_r710)
    error_message = "idrac_kvm_services_rules[1].dport must equal tostring(service_ports.idrac_kvm_r710), got '${local.idrac_kvm_services_rules[1].dport}'"
  }
}

run "monitoring_rules_track_constants_ports" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
  }

  # SmokePing UI + 4 Prometheus exporters (speedtest, prober, blackbox, atlas) + irtt UDP
  assert {
    condition     = length(local.monitoring_services_rules) == 6
    error_message = "monitoring_services_rules must be exactly 6 (UI + speedtest/prober/blackbox/atlas exporters + irtt), got ${length(local.monitoring_services_rules)}"
  }

  assert {
    condition     = local.monitoring_services_rules[0].dport == tostring(var.pipeline_constants.service_ports.smokeping_web)
    error_message = "monitoring_services_rules[0].dport must track service_ports.smokeping_web, got '${local.monitoring_services_rules[0].dport}'"
  }

  assert {
    condition     = local.monitoring_services_rules[2].dport == tostring(var.pipeline_constants.service_ports.smokeping_prober)
    error_message = "monitoring_services_rules[2].dport must track service_ports.smokeping_prober, got '${local.monitoring_services_rules[2].dport}'"
  }

  assert {
    condition     = local.monitoring_services_rules[3].dport == tostring(var.pipeline_constants.service_ports.blackbox_exporter)
    error_message = "monitoring_services_rules[3].dport must track service_ports.blackbox_exporter, got '${local.monitoring_services_rules[3].dport}'"
  }

  # irtt is the only UDP rule in the monitoring set
  assert {
    condition     = local.monitoring_services_rules[5].proto == "udp" && local.monitoring_services_rules[5].dport == tostring(var.pipeline_constants.service_ports.irtt)
    error_message = "monitoring_services_rules[5] must be UDP irtt, got proto='${local.monitoring_services_rules[5].proto}' dport='${local.monitoring_services_rules[5].dport}'"
  }
}

run "hermes_ui_services_rules_track_constants_ports" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
  }

  # The hermes-ui services group is always created (no for_each), so every
  # plan evaluates this list: both apps' host ports must track the shared map.
  assert {
    condition     = length(local.hermes_ui_services_rules) == 2
    error_message = "hermes_ui_services_rules must be exactly 2 (workspace, mission-control), got ${length(local.hermes_ui_services_rules)}"
  }

  assert {
    condition = [for rule in local.hermes_ui_services_rules : rule.dport] == [
      tostring(var.pipeline_constants.service_ports.hermes_ui_workspace),
      tostring(var.pipeline_constants.service_ports.hermes_ui_mission_control),
    ]
    error_message = "Hermes Workspace and Mission Control firewall ports must track their shared service constants."
  }

  assert {
    condition     = alltrue([for r in local.hermes_ui_services_rules : r.source == local.internal_src])
    error_message = "every hermes-ui services rule must be internal-only (source == internal_src)"
  }

  assert {
    condition = alltrue([
      for rule in proxmox_virtual_environment_cluster_firewall_security_group.hermes_ui_services[0].rule :
      rule.source == local.internal_src
    ])
    error_message = "Hermes Workspace and Mission Control firewall rules must remain sourced from the internal network."
  }
}

run "hermes_webapp_is_restricted_to_traefik_ingress" {
  command = plan

  variables {
    internal_networks         = ["192.168.0.0/16"]
    hermes_webapp_ingress_src = "192.0.2.10,192.0.2.11"
    hermes_agent_container_ids = {
      "enabled-hermes-agent"  = 304
      "disabled-hermes-agent" = 306
    }
    hermes_webapp_container_ids = {
      "enabled-hermes-agent" = 304
      "roster-container"     = 305
    }
    agent_containers = {
      "roster-agent" = { vm_id = 305, owns = [] }
    }
    agent_ingress_vip = "192.0.2.9"
  }

  assert {
    condition = one([
      for rule in proxmox_virtual_environment_cluster_firewall_security_group.hermes_webapp_services[0].rule :
      rule if rule.dport == tostring(var.pipeline_constants.service_ports.hermes_webapp)
    ]).source == var.hermes_webapp_ingress_src
    error_message = "Hermes Webapp must accept traffic only from the configured Traefik ingress hosts."
  }

  assert {
    condition = length([
      for rule in proxmox_virtual_environment_cluster_firewall_security_group.hermes_webhook_services[0].rule :
      rule if rule.dport == tostring(var.pipeline_constants.service_ports.hermes_webapp)
    ]) == 0
    error_message = "The shared internal Hermes group must not open the Webapp port."
  }

  assert {
    condition = one([
      for rule in proxmox_virtual_environment_cluster_firewall_security_group.hermes_webhook_services[0].rule :
      rule if rule.dport == tostring(var.pipeline_constants.service_ports.hermes_dashboard)
    ]).source == local.internal_src
    error_message = "The legacy Hermes Dashboard rule must remain available from the internal network."
  }

  assert {
    condition = contains(
      [for rule in proxmox_virtual_environment_firewall_rules.hermes_agent_container["enabled-hermes-agent"].rule : rule.security_group],
      proxmox_virtual_environment_cluster_firewall_security_group.hermes_webapp_services[0].name
    )
    error_message = "an opted-in tagged Hermes guest must attach the Hermes Webapp firewall group"
  }

  assert {
    condition = !contains(
      [for rule in proxmox_virtual_environment_firewall_rules.hermes_agent_container["disabled-hermes-agent"].rule : rule.security_group],
      proxmox_virtual_environment_cluster_firewall_security_group.hermes_webapp_services[0].name
    )
    error_message = "a non-opted-in tagged Hermes guest must not attach the Hermes Webapp firewall group"
  }

  assert {
    condition = contains(
      [for rule in proxmox_virtual_environment_firewall_rules.agent_container["roster-agent"].rule : rule.security_group],
      proxmox_virtual_environment_cluster_firewall_security_group.hermes_webapp_services[0].name
    )
    error_message = "an opted-in physical roster guest must attach the Hermes Webapp firewall group"
  }
}

run "pipeline_syslog_range_excludes_default" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
  }

  # 514 (a standard frontend) must NOT appear in the backend list; comma-joined
  # avoids any over-permit if a non-contiguous port is ever added to the map.
  assert {
    condition     = local.pipeline_syslog_range == "1514,1515,1516,1517,1518"
    error_message = "pipeline_syslog_range must exclude the standard ports, got '${local.pipeline_syslog_range}'"
  }

  assert {
    condition     = !contains(local.pipeline_syslog_ports, 514)
    error_message = "pipeline_syslog_ports must not contain the standard port 514, got '${jsonencode(local.pipeline_syslog_ports)}'"
  }
}

run "syslog_standard_range_tracks_port_map" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
  }

  assert {
    condition     = local.syslog_standard_range == "514,515,516,517,518"
    error_message = "syslog_standard_range must be the derived 514-518 list, got '${local.syslog_standard_range}'"
  }

  assert {
    condition     = !contains(local.syslog_standard_ports, 1514)
    error_message = "syslog_standard_ports must not contain backend ports, got '${jsonencode(local.syslog_standard_ports)}'"
  }
}

run "honeypot_notify_rule_tracks_constant" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
  }

  # The alert gateway exposes exactly its apprise-api REST port.
  assert {
    condition     = length(local.honeypot_notify_services_rules) == 1
    error_message = "honeypot_notify_services_rules must be exactly 1 (apprise_api), got ${length(local.honeypot_notify_services_rules)}"
  }

  assert {
    condition     = local.honeypot_notify_services_rules[0].dport == tostring(var.pipeline_constants.honeypot_ports.apprise_api)
    error_message = "honeypot_notify rule must track honeypot_ports.apprise_api, got '${local.honeypot_notify_services_rules[0].dport}'"
  }
}

run "honeypot_decoy_rules_track_constants_and_split_proto" {
  command = plan

  variables {
    internal_networks = ["192.168.10.0/24", "192.168.20.0/24"]
  }

  # First decoy rule is FTP (TCP), sourced from the comma-joined internal nets.
  assert {
    condition     = local.honeypot_services_rules[0].dport == tostring(var.pipeline_constants.honeypot_ports.ftp) && local.honeypot_services_rules[0].proto == "tcp"
    error_message = "honeypot decoy rule 0 must be TCP ftp, got proto='${local.honeypot_services_rules[0].proto}' dport='${local.honeypot_services_rules[0].dport}'"
  }

  assert {
    condition     = local.honeypot_services_rules[0].source == "192.168.10.0/24,192.168.20.0/24"
    error_message = "honeypot decoy rule source must be comma-joined networks, got '${local.honeypot_services_rules[0].source}'"
  }

  # The UDP decoys (SNMP/SIP/TFTP/NTP) must be present so OpenCanary's UDP
  # modules are reachable — assert at least one udp rule exists.
  assert {
    condition     = length([for r in local.honeypot_services_rules : r if r.proto == "udp"]) == 4
    error_message = "honeypot_services_rules must include exactly 4 UDP decoys (snmp/sip/tftp/ntp), got ${length([for r in local.honeypot_services_rules : r if r.proto == "udp"])}"
  }
}

run "ai_log_ingest_rules_track_constants" {
  command = plan

  variables {
    internal_networks = ["192.168.10.0/24", "192.168.20.0/24"]
  }

  # One TCP rule per ai_log_ports entry (9 here), all sourced from the joined nets.
  assert {
    condition     = length(local.ai_log_ingest_rules) == length(var.pipeline_constants.ai_log_ports)
    error_message = "ai_log_ingest_rules must have one rule per ai_log_ports entry, got ${length(local.ai_log_ingest_rules)}"
  }

  assert {
    condition     = alltrue([for r in local.ai_log_ingest_rules : r.proto == "tcp"])
    error_message = "all ai_log_ingest_rules must be TCP"
  }

  assert {
    condition     = alltrue([for r in local.ai_log_ingest_rules : r.source == "192.168.10.0/24,192.168.20.0/24"])
    error_message = "ai_log_ingest_rules source must be the comma-joined internal networks"
  }

  # dports track the constants map exactly (no literals).
  assert {
    condition     = alltrue([for r in local.ai_log_ingest_rules : contains([for p in values(var.pipeline_constants.ai_log_ports) : tostring(p)], r.dport)])
    error_message = "every ai_log_ingest rule dport must come from pipeline_constants.ai_log_ports"
  }
}

run "outbound_https_is_tcp_443_only" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
  }

  # Explicitly attached workload egress stays the single TCP/443 rule — any
  # growth here widens internet egress and needs explicit review.
  assert {
    condition     = length(local.outbound_https_rules) == 1
    error_message = "outbound_https_rules must contain exactly one rule, got ${length(local.outbound_https_rules)}"
  }

  assert {
    condition     = local.outbound_https_rules[0].proto == "tcp" && local.outbound_https_rules[0].dport == "443"
    error_message = "outbound_https_rules[0] must be TCP 443, got proto='${local.outbound_https_rules[0].proto}' dport='${local.outbound_https_rules[0].dport}'"
  }
}

run "outbound_http_is_tcp_80_only" {
  command = plan
  module {
    source = "./"
  }
  variables {
    node_name         = "proxmox-1"
    internal_networks = ["10.0.0.0/8"]
  }

  assert {
    condition     = length(local.outbound_http_rules) == 1
    error_message = "outbound_http_rules must contain exactly one rule, got ${length(local.outbound_http_rules)}"
  }

  assert {
    condition     = local.outbound_http_rules[0].proto == "tcp" && local.outbound_http_rules[0].dport == "80"
    error_message = "outbound_http_rules[0] must be TCP 80, got proto='${local.outbound_http_rules[0].proto}' dport='${local.outbound_http_rules[0].dport}'"
  }
}

run "openbao_receives_outbound_https" {
  command = plan

  variables {
    openbao_container_ids = { openbao = 130 }
  }

  assert {
    condition = contains(
      [for rule in proxmox_virtual_environment_firewall_rules.openbao_container["openbao"].rule : rule.security_group],
      proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name,
    )
    error_message = "OpenBao containers must attach the outbound-https security group"
  }
}

# The scheduled offsite copy of this guest's buckets is the only thing that
# reaches off-network, and it fails silently on every run without this grant.
run "object_storage_receives_outbound_https" {
  command = plan

  variables {
    s3_container_ids = { object_storage = 900 }
  }

  assert {
    condition = contains(
      [for rule in proxmox_virtual_environment_firewall_rules.s3_container["object_storage"].rule : rule.security_group],
      proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name,
    )
    error_message = "Object storage containers must attach the outbound-https security group for offsite copies"
  }

  # Egress only — the S3 API and console stay internal.
  assert {
    condition = !contains(
      [for rule in proxmox_virtual_environment_firewall_rules.s3_container["object_storage"].rule : rule.security_group],
      proxmox_virtual_environment_cluster_firewall_security_group.outbound_http[0].name,
    )
    error_message = "Object storage containers must not attach outbound-http; the offsite copy is HTTPS only"
  }
}

run "node_exporter_rule_tracks_constant_and_siem_scope" {
  command = plan

  variables {
    internal_networks = ["192.168.10.0/24", "192.168.20.0/24"]
    network_cidrs     = { siem = "192.168.40.0/24" }
  }

  assert {
    condition     = length(local.node_exporter_rules) == 2
    error_message = "node_exporter_rules must be exactly 2 (node_exporter TCP 9100 + zfs_exporter TCP 9134), got ${length(local.node_exporter_rules)}"
  }

  assert {
    condition     = local.node_exporter_rules[0].dport == tostring(var.pipeline_constants.service_ports.node_exporter)
    error_message = "node_exporter rule must track service_ports.node_exporter, got '${local.node_exporter_rules[0].dport}'"
  }

  # Scoped to the siem VLAN, NOT internal_src — one consumer for host metrics.
  assert {
    condition     = local.node_exporter_rules[0].source == "192.168.40.0/24"
    error_message = "node_exporter rule source must be the siem CIDR only, got '${local.node_exporter_rules[0].source}'"
  }
}

run "zfs_exporter_rule_tracks_constant_and_siem_scope" {
  command = plan

  variables {
    internal_networks = ["198.51.100.0/24", "203.0.113.0/24"]
    network_cidrs     = { siem = "192.0.2.0/24" }
  }

  assert {
    condition     = local.node_exporter_rules[1].dport == tostring(var.pipeline_constants.service_ports.zfs_exporter)
    error_message = "zfs_exporter rule must track service_ports.zfs_exporter, got '${local.node_exporter_rules[1].dport}'"
  }

  # Same siem-VLAN scope as the 9100 rule — one consumer for host metrics.
  assert {
    condition     = local.node_exporter_rules[1].source == "192.0.2.0/24"
    error_message = "zfs_exporter rule source must be the siem CIDR only, got '${local.node_exporter_rules[1].source}'"
  }
}

run "node_exporter_rule_inert_without_siem_cidr" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
    network_cidrs     = {}
  }

  assert {
    condition     = local.node_exporter_rules[0].source == ""
    error_message = "node_exporter rule must be inert (empty source) when the siem CIDR is absent"
  }

  assert {
    condition     = local.node_exporter_rules[1].source == ""
    error_message = "zfs_exporter rule must be inert (empty source) when the siem CIDR is absent"
  }
}

run "guest_node_exporter_rule_scoped_to_scraper" {
  command = plan

  variables {
    internal_networks              = ["192.168.10.0/24", "192.168.20.0/24"]
    prometheus_scraper_trusted_src = "192.168.20.30"
  }

  assert {
    condition     = local.internal_access_rules[2].dport == tostring(var.pipeline_constants.service_ports.node_exporter)
    error_message = "guest node_exporter rule must track service_ports.node_exporter, got '${local.internal_access_rules[2].dport}'"
  }

  assert {
    condition     = local.internal_access_rules[2].source == var.prometheus_scraper_trusted_src
    error_message = "guest node_exporter rule source must be the Prometheus scraper, got '${local.internal_access_rules[2].source}'"
  }
}

run "guest_node_exporter_rule_omitted_without_scraper" {
  command = plan

  variables {
    internal_networks              = ["192.168.0.0/16"]
    prometheus_scraper_trusted_src = ""
  }

  assert {
    condition     = length(local.internal_access_rules) == 2
    error_message = "guest node_exporter rule must be omitted when no scraper address exists, got ${length(local.internal_access_rules)} rules"
  }
}

# --- media per-guest web rules ---

run "media_web_rules_track_constants" {
  command = plan

  assert {
    condition     = toset(keys(local.media_web_rules)) == toset(["audiobookshelf", "lidarr", "plex", "radarr", "seerr", "sonarr", "sortarr"])
    error_message = "media_web_rules must cover exactly the seven LAN-only media guests (never the VPN-locked downloader)"
  }

  assert {
    condition = alltrue([
      local.media_web_rules.sonarr.dport == tostring(var.pipeline_constants.media_ports.sonarr_web),
      local.media_web_rules.radarr.dport == tostring(var.pipeline_constants.media_ports.radarr_web),
      local.media_web_rules.plex.dport == tostring(var.pipeline_constants.media_ports.plex_web),
      local.media_web_rules.seerr.dport == tostring(var.pipeline_constants.media_ports.seerr_web),
      local.media_web_rules.sortarr.dport == tostring(var.pipeline_constants.media_ports.sortarr_web),
      local.media_web_rules.lidarr.dport == tostring(var.pipeline_constants.media_ports.lidarr_web),
      local.media_web_rules.audiobookshelf.dport == tostring(var.pipeline_constants.media_ports.audiobookshelf_web),
    ])
    error_message = "media per-guest web dports drifted from pipeline_constants.media_ports"
  }

  assert {
    condition = !anytrue([
      contains(values(local.media_web_rules)[*].dport, tostring(var.pipeline_constants.media_ports.qbittorrent_web)),
      contains(values(local.media_web_rules)[*].dport, tostring(var.pipeline_constants.media_ports.prowlarr_web)),
    ])
    error_message = "downloader-resident ports (qBittorrent/Prowlarr) must never appear on the LAN-only media guests"
  }
}

# --- postgres + nautobot service rules (issue #138) ---

run "postgres_rule_tracks_constant_and_internal_scope" {
  command = plan

  variables {
    internal_networks = ["192.168.10.0/24", "192.168.20.0/24"]
  }

  # Exactly one live rule: TCP 5432 from the comma-joined internal networks.
  assert {
    condition     = length(local.postgres_services_rules) == 1
    error_message = "postgres_services_rules must be exactly 1 (TCP 5432), got ${length(local.postgres_services_rules)}"
  }

  assert {
    condition     = local.postgres_services_rules[0].proto == "tcp" && local.postgres_services_rules[0].dport == tostring(var.pipeline_constants.service_ports.postgres_default)
    error_message = "postgres rule must be TCP tracking service_ports.postgres_default, got proto='${local.postgres_services_rules[0].proto}' dport='${local.postgres_services_rules[0].dport}'"
  }

  assert {
    condition     = local.postgres_services_rules[0].source == "192.168.10.0/24,192.168.20.0/24"
    error_message = "postgres rule source must be the comma-joined internal networks, got '${local.postgres_services_rules[0].source}'"
  }
}

run "llm_router_rule_tracks_constant_and_trusted_src" {
  command = plan

  variables {
    internal_networks      = ["192.168.10.0/24", "192.168.20.0/24"]
    llm_router_trusted_src = "192.168.10.7,192.168.10.8,192.168.20.30"
  }

  # Exactly one live rule: TCP 4000 from the trusted source, not internal_networks.
  assert {
    condition     = length(local.llm_router_services_rules) == 1
    error_message = "llm_router_services_rules must be exactly 1 (TCP 4000), got ${length(local.llm_router_services_rules)}"
  }

  assert {
    condition     = local.llm_router_services_rules[0].proto == "tcp" && local.llm_router_services_rules[0].dport == tostring(var.pipeline_constants.service_ports.llm_router_api)
    error_message = "llm_router rule must be TCP tracking service_ports.llm_router_api, got proto='${local.llm_router_services_rules[0].proto}' dport='${local.llm_router_services_rules[0].dport}'"
  }

  assert {
    condition     = local.llm_router_services_rules[0].source == var.llm_router_trusted_src
    error_message = "llm_router rule source must be var.llm_router_trusted_src, got '${local.llm_router_services_rules[0].source}'"
  }

  assert {
    condition     = local.llm_router_services_rules[0].source != join(",", var.internal_networks)
    error_message = "llm_router rule source must NOT be the comma-joined internal networks — it is scoped to ingress + Prometheus, not every internal network"
  }
}

run "llm_classify_rule_tracks_constant_and_internal_scope" {
  command = plan

  variables {
    internal_networks          = ["192.168.10.0/24", "192.168.20.0/24"]
    llm_classify_container_ids = { "classify" = 601 }
  }

  assert {
    condition     = length(local.llm_classify_services_rules) == 1
    error_message = "llm_classify_services_rules must be exactly 1 (TCP 8000), got ${length(local.llm_classify_services_rules)}"
  }

  assert {
    condition     = local.llm_classify_services_rules[0].proto == "tcp" && local.llm_classify_services_rules[0].dport == tostring(var.pipeline_constants.service_ports.llm_classify_api)
    error_message = "llm_classify rule must be TCP tracking service_ports.llm_classify_api, got proto='${local.llm_classify_services_rules[0].proto}' dport='${local.llm_classify_services_rules[0].dport}'"
  }

  assert {
    condition     = local.llm_classify_services_rules[0].source == local.internal_src
    error_message = "llm_classify rule source must match the internal source used by llm-fast, got '${local.llm_classify_services_rules[0].source}'"
  }

  assert {
    condition = [for rule in proxmox_virtual_environment_firewall_rules.llm_classify_container["classify"].rule : rule.security_group] == [
      proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name,
      proxmox_virtual_environment_cluster_firewall_security_group.llm_classify_services[0].name,
      proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name,
      proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name,
    ]
    error_message = "the classifier guest must receive only the shared baseline groups and its classifier service rule"
  }
}

run "llm_gpu_small_router_rule_tracks_constant_and_internal_scope" {
  command = plan

  variables {
    internal_networks                  = ["198.51.100.0/24", "203.0.113.0/24"]
    llm_fast_container_ids             = { "embed" = 602 }
    llm_gpu_small_router_container_ids = { "embed" = 602 }
  }

  assert {
    condition = (
      length(local.llm_gpu_small_router_services_rules) == 1 &&
      local.llm_gpu_small_router_services_rules[0].proto == "tcp" &&
      local.llm_gpu_small_router_services_rules[0].dport == tostring(var.pipeline_constants.service_ports.llm_gpu_serving_api) &&
      local.llm_gpu_small_router_services_rules[0].source == local.internal_src
    )
    error_message = "The GPU small-router service must allow only TCP llm_gpu_serving_api from the llm-fast internal source scope."
  }

  assert {
    condition = (
      contains(
        [for rule in proxmox_virtual_environment_firewall_rules.llm_fast_container["embed"].rule : rule.security_group],
        proxmox_virtual_environment_cluster_firewall_security_group.llm_fast_services[0].name
      ) &&
      contains(
        [for rule in proxmox_virtual_environment_firewall_rules.llm_fast_container["embed"].rule : rule.security_group],
        proxmox_virtual_environment_cluster_firewall_security_group.llm_gpu_small_router_services[0].name
      )
    )
    error_message = "A guest carrying both selectors must keep its llm-fast group and receive the separate GPU small-router group."
  }
}

run "untagged_fast_guest_gets_no_gpu_small_router_rule" {
  command = plan

  variables {
    llm_fast_container_ids             = { "untagged" = 600 }
    llm_gpu_small_router_container_ids = {}
  }

  assert {
    condition = !contains(
      [for rule in proxmox_virtual_environment_firewall_rules.llm_fast_container["untagged"].rule : rule.security_group],
      proxmox_virtual_environment_cluster_firewall_security_group.llm_gpu_small_router_services[0].name
    )
    error_message = "A guest without llm-gpu-small-router must not receive its 10440 service group."
  }
}

run "non_classify_guest_gets_no_classifier_firewall_objects" {
  command = plan

  variables {
    llm_classify_container_ids = {}
  }

  assert {
    condition = (
      length(proxmox_virtual_environment_firewall_options.llm_classify_container) == 0 &&
      length(proxmox_virtual_environment_firewall_rules.llm_classify_container) == 0
    )
    error_message = "guests without the llm-gpu-classify selector must get no classifier firewall objects"
  }
}

run "nautobot_rule_tracks_constant_and_internal_scope" {
  command = plan

  variables {
    internal_networks = ["192.168.10.0/24", "192.168.20.0/24"]
  }

  # Exactly one live rule: TCP nautobot_web (8080) from the internal networks.
  assert {
    condition     = length(local.nautobot_services_rules) == 1
    error_message = "nautobot_services_rules must be exactly 1 (TCP nautobot_web), got ${length(local.nautobot_services_rules)}"
  }

  assert {
    condition     = local.nautobot_services_rules[0].proto == "tcp" && local.nautobot_services_rules[0].dport == tostring(var.pipeline_constants.service_ports.nautobot_web)
    error_message = "nautobot rule must be TCP tracking service_ports.nautobot_web, got proto='${local.nautobot_services_rules[0].proto}' dport='${local.nautobot_services_rules[0].dport}'"
  }
}

# --- authelia service rules ---

run "authelia_rule_tracks_constant_and_internal_scope" {
  command = plan

  variables {
    internal_networks = ["192.168.10.0/24", "192.168.20.0/24"]
  }

  # Exactly one live rule: TCP authelia_portal (9091) from the internal networks.
  assert {
    condition     = length(local.authelia_services_rules) == 1
    error_message = "authelia_services_rules must be exactly 1 (TCP authelia_portal), got ${length(local.authelia_services_rules)}"
  }

  assert {
    condition     = local.authelia_services_rules[0].proto == "tcp" && local.authelia_services_rules[0].dport == tostring(var.pipeline_constants.service_ports.authelia_portal)
    error_message = "authelia rule must be TCP tracking service_ports.authelia_portal, got proto='${local.authelia_services_rules[0].proto}' dport='${local.authelia_services_rules[0].dport}'"
  }

  assert {
    condition     = local.authelia_services_rules[0].source == "192.168.10.0/24,192.168.20.0/24"
    error_message = "authelia rule source must be the comma-joined internal networks, got '${local.authelia_services_rules[0].source}'"
  }
}

# --- vikunja service rules (issue #141) ---

run "vikunja_rule_tracks_constant_and_internal_scope" {
  command = plan

  variables {
    internal_networks = ["192.168.10.0/24", "192.168.20.0/24"]
  }

  # Exactly one live rule: TCP vikunja_web (3456) from the internal networks.
  assert {
    condition     = length(local.vikunja_services_rules) == 1
    error_message = "vikunja_services_rules must be exactly 1 (TCP vikunja_web), got ${length(local.vikunja_services_rules)}"
  }

  assert {
    condition     = local.vikunja_services_rules[0].proto == "tcp" && local.vikunja_services_rules[0].dport == tostring(var.pipeline_constants.service_ports.vikunja_web)
    error_message = "vikunja rule must be TCP tracking service_ports.vikunja_web, got proto='${local.vikunja_services_rules[0].proto}' dport='${local.vikunja_services_rules[0].dport}'"
  }

  assert {
    condition     = local.vikunja_services_rules[0].source == "192.168.10.0/24,192.168.20.0/24"
    error_message = "vikunja rule source must be the comma-joined internal networks, got '${local.vikunja_services_rules[0].source}'"
  }
}

run "youtrack_rule_tracks_constant_and_internal_scope" {
  command = plan

  variables {
    internal_networks = ["198.51.100.0/24", "203.0.113.0/24"]
  }

  # Exactly one live rule: TCP youtrack_web (8080) from the internal networks.
  assert {
    condition     = length(local.youtrack_services_rules) == 1
    error_message = "youtrack_services_rules must be exactly 1 (TCP youtrack_web), got ${length(local.youtrack_services_rules)}"
  }

  assert {
    condition     = local.youtrack_services_rules[0].proto == "tcp" && local.youtrack_services_rules[0].dport == tostring(var.pipeline_constants.service_ports.youtrack_web)
    error_message = "youtrack rule must be TCP tracking service_ports.youtrack_web, got proto='${local.youtrack_services_rules[0].proto}' dport='${local.youtrack_services_rules[0].dport}'"
  }

  assert {
    condition     = local.youtrack_services_rules[0].source == "198.51.100.0/24,203.0.113.0/24"
    error_message = "youtrack rule source must be the comma-joined internal networks, got '${local.youtrack_services_rules[0].source}'"
  }
}

run "leantime_rule_tracks_constant_and_internal_scope" {
  command = plan

  variables {
    internal_networks = ["198.51.100.0/24", "203.0.113.0/24"]
  }

  # Exactly one live rule: TCP leantime_web (80) from the internal networks.
  assert {
    condition     = length(local.leantime_services_rules) == 1
    error_message = "leantime_services_rules must be exactly 1 (TCP leantime_web), got ${length(local.leantime_services_rules)}"
  }

  assert {
    condition     = local.leantime_services_rules[0].proto == "tcp" && local.leantime_services_rules[0].dport == tostring(var.pipeline_constants.service_ports.leantime_web)
    error_message = "leantime rule must be TCP tracking service_ports.leantime_web, got proto='${local.leantime_services_rules[0].proto}' dport='${local.leantime_services_rules[0].dport}'"
  }

  assert {
    condition     = local.leantime_services_rules[0].source == "198.51.100.0/24,203.0.113.0/24"
    error_message = "leantime rule source must be the comma-joined internal networks, got '${local.leantime_services_rules[0].source}'"
  }
}

run "homebox_rule_tracks_constant_and_internal_scope" {
  command = plan

  assert {
    condition     = length(local.homebox_services_rules) == 1
    error_message = "homebox_services_rules must contain exactly one service rule"
  }

  assert {
    condition     = local.homebox_services_rules[0].proto == "tcp" && local.homebox_services_rules[0].dport == tostring(var.pipeline_constants.service_ports.homebox_web)
    error_message = "Homebox must track service_ports.homebox_web"
  }

  assert {
    condition     = local.homebox_services_rules[0].source == local.internal_src
    error_message = "Homebox must use the configured service source"
  }
}

run "immich_rules_track_each_component_port_and_internal_scope" {
  command = plan

  assert {
    condition = [for r in local.immich_services_rules : r.dport] == [
      tostring(var.pipeline_constants.service_ports.immich_web),
      tostring(var.pipeline_constants.service_ports.immich_ml),
      tostring(var.pipeline_constants.service_ports.immich_valkey),
    ]
    error_message = "Immich rules must track service_ports immich_web, immich_ml and immich_valkey"
  }

  assert {
    condition     = alltrue([for r in local.immich_services_rules : r.proto == "tcp" && r.source == local.internal_src])
    error_message = "Immich rules must be TCP from the configured internal source"
  }
}

# --- homarr service rules (community-scripts install-layer pilot) ---

run "homarr_rule_tracks_constant_and_internal_scope" {
  command = plan

  variables {
    internal_networks = ["192.168.10.0/24", "192.168.20.0/24"]
  }

  # Exactly one live rule: TCP homarr_web (7575) from the internal networks.
  assert {
    condition     = length(local.homarr_services_rules) == 1
    error_message = "homarr_services_rules must be exactly 1 (TCP homarr_web), got ${length(local.homarr_services_rules)}"
  }

  assert {
    condition     = local.homarr_services_rules[0].proto == "tcp" && local.homarr_services_rules[0].dport == tostring(var.pipeline_constants.service_ports.homarr_web)
    error_message = "homarr rule must be TCP tracking service_ports.homarr_web, got proto='${local.homarr_services_rules[0].proto}' dport='${local.homarr_services_rules[0].dport}'"
  }

  assert {
    condition     = local.homarr_services_rules[0].source == "192.168.10.0/24,192.168.20.0/24"
    error_message = "homarr rule source must be the comma-joined internal networks, got '${local.homarr_services_rules[0].source}'"
  }
}

run "apt_cache_listener_accepts_all_published_cache_ports" {
  command = plan

  variables {
    apt_cacher_ng_container_ids = { cache = 108 }
  }

  assert {
    condition = [for rule in local.apt_cacher_ng_services_rules : rule.dport] == [
      tostring(var.pipeline_constants.service_ports.apt_cacher_ng),
      tostring(var.pipeline_constants.service_ports.pypi_cache),
      tostring(var.pipeline_constants.service_ports.npm_cache),
      tostring(var.pipeline_constants.service_ports.raw_cache),
    ]
    error_message = "The cache guest must expose only the centrally defined APT, PyPI, npm, and raw cache ports."
  }

  assert {
    condition = alltrue([
      for rule in local.apt_cacher_ng_services_rules :
      rule.proto == "tcp" && rule.source == local.internal_src
    ])
    error_message = "All package-cache listeners must accept TCP only from the existing internal networks."
  }
}

run "package_cache_security_group_name_respects_proxmox_limit" {
  command = plan

  variables {
    hermes_pepper_container_ids = { pepper = 240 }
    agent_ingress_vip           = "192.0.2.9"
  }

  assert {
    condition     = length(proxmox_virtual_environment_cluster_firewall_security_group.package_cache_egress["active"].name) <= 18
    error_message = "Proxmox security group names must be at most 18 characters."
  }
}

run "ai_proxied_egress_has_no_wan_and_routes_via_squid" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
  }

  # 4 internal-infra rules + Squid + Cribl S2S + Linux syslog + one per ai_log_ports entry. The count is
  # derived, not literal, so adding a log source cannot silently break it.
  assert {
    condition     = length(local.ai_proxied_egress_rules) == 7 + length(var.pipeline_constants.ai_log_ports)
    error_message = "ai_proxied_egress_rules must be 7 + one per ai_log_ports entry, got ${length(local.ai_proxied_egress_rules)}"
  }

  assert {
    condition     = local.ai_proxied_egress_rules[4].dport == tostring(var.pipeline_constants.service_ports.squid_proxy)
    error_message = "ai_proxied_egress_rules[4].dport must equal tostring(service_ports.squid_proxy), got '${local.ai_proxied_egress_rules[4].dport}'"
  }

  # The whole point of the profile: every destination is internal. No 443-to-any
  # rule exists here, so the Squid allowlist is the only WAN path.
  assert {
    condition     = alltrue([for r in local.ai_proxied_egress_rules : r.dest == local.internal_src])
    error_message = "ai_proxied egress must be internal-only (every rule dest == internal_src) — no direct WAN"
  }

  assert {
    condition     = length([for r in local.ai_proxied_egress_rules : r if r.dport == "443"]) == 0
    error_message = "ai_proxied egress must NOT contain a 443 rule; WAN goes through Squid"
  }

  assert {
    condition = length([
      for r in local.ai_proxied_egress_rules : r
      if r.proto == "tcp" && r.dport == tostring(var.pipeline_constants.syslog_port_map.linux.high)
    ]) == 1
    error_message = "ai_proxied egress must hold the Linux syslog port once"
  }
}

run "ai_github_egress_reaches_the_syslog_port_internally" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
  }

  assert {
    condition = length([
      for r in local.ai_github_egress_rules : r
      if r.proto == "tcp" && r.dport == tostring(var.pipeline_constants.syslog_port_map.linux.high)
    ]) == 1 && alltrue([for r in local.ai_github_egress_rules : r.dest == local.internal_src])
    error_message = "ai_github egress must hold the Linux syslog port once, and only internal destinations"
  }
}

run "squid_proxy_service_is_ai_vlan_scoped" {
  command = plan

  variables {
    squid_proxy_container_ids = { proxy = 230 }
  }

  assert {
    condition = [
      for rule in proxmox_virtual_environment_firewall_rules.squid_proxy_container["proxy"].rule : [rule.type, rule.dport, rule.dest]
      if rule.dport != null && rule.dport != ""
    ] == [["out", tostring(var.pipeline_constants.service_ports.vpn_exit_proxy), var.ai_network]]
    error_message = "The proxy's only direct rule must reach the VPN exit port on the ai VLAN."
  }

  # The proxy must not be reachable from all of internal — only the agent VLAN,
  # or anything on the estate could borrow it as an open relay.
  assert {
    condition     = proxmox_virtual_environment_cluster_firewall_security_group.squid_proxy_services[0].rule[0].source == var.ai_network
    error_message = "squid-proxy-svc inbound source must be var.ai_network, got '${proxmox_virtual_environment_cluster_firewall_security_group.squid_proxy_services[0].rule[0].source}'"
  }

  assert {
    condition     = proxmox_virtual_environment_cluster_firewall_security_group.squid_proxy_services[0].rule[0].dport == tostring(var.pipeline_constants.service_ports.squid_proxy)
    error_message = "squid-proxy-svc dport must equal tostring(service_ports.squid_proxy), got '${proxmox_virtual_environment_cluster_firewall_security_group.squid_proxy_services[0].rule[0].dport}'"
  }
}

# --- grafana service rules (Grafana UI + VictoriaMetrics remote_write) ---

run "grafana_rules_track_constants_and_internal_scope" {
  command = plan

  variables {
    grafana_container_ids = { grafana = 410040 }
  }

  # Exactly three live rules: TCP grafana_web (3000), TCP victoriametrics
  # (8428) and TCP vmauth (8427), all from the internal networks only.
  assert {
    condition     = length(local.grafana_services_rules) == 3
    error_message = "grafana_services_rules must be exactly 3 (grafana_web + victoriametrics + vmauth), got ${length(local.grafana_services_rules)}"
  }

  assert {
    condition     = local.grafana_services_rules[0].dport == tostring(var.pipeline_constants.service_ports.grafana_web)
    error_message = "grafana UI rule must track the grafana_web service-port constant"
  }

  assert {
    condition     = local.grafana_services_rules[1].dport == tostring(var.pipeline_constants.service_ports.victoriametrics)
    error_message = "victoriametrics rule must track the victoriametrics service-port constant"
  }

  assert {
    condition     = local.grafana_services_rules[2].dport == tostring(var.pipeline_constants.service_ports.vmauth)
    error_message = "vmauth rule must track the vmauth service-port constant (8427)"
  }

  assert {
    condition     = alltrue([for r in local.grafana_services_rules : r.source == local.internal_src])
    error_message = "every grafana service rule must be scoped to the internal networks"
  }
}

# --- hindsight + agentgateway metrics scrape rules ---

run "hindsight_metrics_rule_tracks_constant_and_scraper_src" {
  command = plan

  variables {
    internal_networks              = ["192.168.10.0/24", "192.168.20.0/24"]
    prometheus_scraper_trusted_src = "192.168.20.30"
  }

  # API/MCP + CP UI (internal) + the dedicated metrics-from-scraper rule.
  assert {
    condition     = length(local.hindsight_services_rules) == 3
    error_message = "hindsight_services_rules must be exactly 3 (API+MCP, CP UI, metrics-from-scraper), got ${length(local.hindsight_services_rules)}"
  }

  assert {
    condition     = local.hindsight_services_rules[2].dport == tostring(var.pipeline_constants.memory_ports.hindsight_api)
    error_message = "hindsight metrics rule must track memory_ports.hindsight_api, got '${local.hindsight_services_rules[2].dport}'"
  }

  assert {
    condition     = local.hindsight_services_rules[2].source == var.prometheus_scraper_trusted_src
    error_message = "hindsight metrics rule source must be var.prometheus_scraper_trusted_src, got '${local.hindsight_services_rules[2].source}'"
  }

  assert {
    condition     = local.hindsight_services_rules[2].source != join(",", var.internal_networks)
    error_message = "hindsight metrics rule must be scoped to the scraper, not every internal network"
  }
}

run "hindsight_metrics_rule_inert_without_scraper" {
  command = plan

  variables {
    internal_networks              = ["192.168.0.0/16"]
    prometheus_scraper_trusted_src = ""
  }

  assert {
    condition     = local.hindsight_services_rules[2].source == ""
    error_message = "hindsight metrics rule must be inert (empty source) when no scraper address is available"
  }
}

run "agentgateway_admin_and_stats_answer_ingress_and_scraper_only" {
  command = plan

  variables {
    internal_networks              = ["192.168.10.0/24", "192.168.20.0/24"]
    hermes_webapp_ingress_src      = "192.0.2.10,192.0.2.11"
    prometheus_scraper_trusted_src = "192.168.20.30"
  }

  # The stats port is also the health check of the ingress routes.
  assert {
    condition = { for r in local.agentgateway_services_rules : r.dport => r.source... } == {
      tostring(var.pipeline_constants.service_ports.agentgateway_proxy)   = [local.internal_src]
      tostring(var.pipeline_constants.service_ports.agentgateway_admin)   = [var.hermes_webapp_ingress_src]
      tostring(var.pipeline_constants.service_ports.agentgateway_metrics) = [var.hermes_webapp_ingress_src, var.prometheus_scraper_trusted_src]
    }
    error_message = "agentgateway: proxy from internal, admin from the ingress, stats from the ingress and the scraper; got ${jsonencode(local.agentgateway_services_rules)}"
  }
}

run "agentgateway_admin_and_stats_have_no_rule_without_a_source" {
  command = plan

  variables {
    hermes_webapp_ingress_src      = ""
    prometheus_scraper_trusted_src = ""
  }

  assert {
    condition     = [for r in local.agentgateway_services_rules : r.dport] == [tostring(var.pipeline_constants.service_ports.agentgateway_proxy)]
    error_message = "a rule without a source accepts the port from anywhere, so it must be omitted"
  }
}

run "gpu_telemetry_group_tracks_dcgm_constant_and_scraper_source" {
  command = plan

  variables {
    gpu_telemetry_container_ids = {
      "llm-fast"     = 600
      "llm-classify" = 601
    }
    llm_fast_container_ids     = { "llm-fast" = 600 }
    llm_classify_container_ids = { "llm-classify" = 601 }
  }

  assert {
    condition = (
      length(proxmox_virtual_environment_cluster_firewall_security_group.gpu_telemetry) == 1 &&
      proxmox_virtual_environment_cluster_firewall_security_group.gpu_telemetry[0].rule[0].proto == "tcp" &&
      proxmox_virtual_environment_cluster_firewall_security_group.gpu_telemetry[0].rule[0].dport == tostring(var.pipeline_constants.service_ports.dcgm_exporter) &&
      proxmox_virtual_environment_cluster_firewall_security_group.gpu_telemetry[0].rule[0].source == var.prometheus_scraper_trusted_src
    )
    error_message = "GPU telemetry must open DCGM TCP only from the configured Prometheus scraper source."
  }

  assert {
    condition = contains(
      [for rule in proxmox_virtual_environment_firewall_rules.llm_fast_container["llm-fast"].rule : rule.security_group],
      proxmox_virtual_environment_cluster_firewall_security_group.gpu_telemetry[0].name
    )
    error_message = "A GPU fast guest must attach the GPU telemetry group in its existing firewall rule resource."
  }

  assert {
    condition = contains(
      [for rule in proxmox_virtual_environment_firewall_rules.llm_classify_container["llm-classify"].rule : rule.security_group],
      proxmox_virtual_environment_cluster_firewall_security_group.gpu_telemetry[0].name
    )
    error_message = "A GPU classifier guest must attach the GPU telemetry group in its existing firewall rule resource."
  }
}

run "gpu_telemetry_group_and_attachment_are_omitted_without_scraper" {
  command = plan

  variables {
    prometheus_scraper_trusted_src = ""
    gpu_telemetry_container_ids    = { "gpu-candidate" = 603 }
    llm_fast_container_ids         = { "llm-cpu-moe" = 604 }
  }

  assert {
    condition = (
      length(proxmox_virtual_environment_cluster_firewall_security_group.gpu_telemetry) == 0 &&
      alltrue([
        for rule in proxmox_virtual_environment_firewall_rules.llm_fast_container["llm-cpu-moe"].rule :
        rule.security_group != "gpu-telemetry"
      ])
    )
    error_message = "Without a Prometheus scraper source, the GPU telemetry group and all guest attachments must be omitted."
  }
}

run "clickhouse_metrics_rule_tracks_constant_and_scraper_src" {
  command = plan

  variables {
    prometheus_scraper_trusted_src = "192.168.20.30"
  }

  assert {
    condition     = length(local.clickhouse_services_rules) == 3
    error_message = "clickhouse_services_rules must include HTTP, native, and metrics ports"
  }

  assert {
    condition     = local.clickhouse_services_rules[2].dport == tostring(var.pipeline_constants.service_ports.clickhouse_metrics)
    error_message = "ClickHouse metrics must track service_ports.clickhouse_metrics"
  }

  assert {
    condition     = local.clickhouse_services_rules[2].source == var.prometheus_scraper_trusted_src
    error_message = "ClickHouse metrics must be scoped to the Prometheus scraper"
  }
}

run "clickhouse_metrics_rule_has_empty_source_when_scraper_is_unset" {
  command = plan

  variables {
    prometheus_scraper_trusted_src = ""
  }

  assert {
    condition     = local.clickhouse_services_rules[2].source == ""
    error_message = "ClickHouse metrics must use the empty-source form when no scraper is configured"
  }
}

run "phoenix_postgres_exporter_rule_tracks_constant_and_internal_scope" {
  command = plan

  assert {
    condition     = length(local.phoenix_services_rules) == 4
    error_message = "phoenix_services_rules must be exactly 4 (web, OTLP/gRPC, Phoenix metrics, and database exporter metrics)"
  }

  assert {
    condition     = local.phoenix_services_rules[3].proto == "tcp" && local.phoenix_services_rules[3].dport == tostring(var.pipeline_constants.service_ports.phoenix_postgres_exporter)
    error_message = "Phoenix database exporter rule must be TCP and track service_ports.phoenix_postgres_exporter"
  }

  assert {
    condition     = local.phoenix_services_rules[3].source == local.internal_src
    error_message = "Phoenix database exporter rule must be scoped to internal networks"
  }
}

run "langfuse_redis_exporter_rule_tracks_constant_and_scraper_scope" {
  command = plan

  assert {
    condition     = local.langfuse_services_rules[1].proto == "tcp" && local.langfuse_services_rules[1].dport == tostring(var.pipeline_constants.service_ports.langfuse_redis_exporter)
    error_message = "Langfuse queue metrics rule must be TCP and track service_ports.langfuse_redis_exporter"
  }

  assert {
    condition     = local.langfuse_services_rules[1].source == var.prometheus_scraper_trusted_src
    error_message = "Langfuse queue metrics must be scoped to the Prometheus scraper"
  }
}

run "herdr_client_rules_track_constants_and_internal_scope" {
  command = plan

  variables {
    herdr_client_container_ids = { herdr-ui = 515102 }
  }

  # Exactly one live rule: the herdr-remote relay/dashboard, from internal
  # networks only. The Slack bridge shares this container set but needs no
  # inbound rule at all — Socket Mode is an outbound WebSocket — so a second
  # entry appearing here means someone opened a port that nothing dials.
  assert {
    condition     = length(local.herdr_client_services_rules) == 1
    error_message = "herdr_client_services_rules must be exactly 1 (the relay), got ${length(local.herdr_client_services_rules)}"
  }

  assert {
    condition     = local.herdr_client_services_rules[0].dport == tostring(var.pipeline_constants.service_ports.herdr_relay_ws)
    error_message = "herdr relay rule must track the herdr_relay_ws service-port constant"
  }

  assert {
    condition     = alltrue([for r in local.herdr_client_services_rules : r.source == local.internal_src])
    error_message = "every herdr client service rule must be scoped to the internal networks"
  }
}

run "herdr_runtime_rules_track_constants_and_internal_scope" {
  command = plan

  # Exactly one live rule: the Orca server port on the herdr runtime, from
  # internal networks only.
  assert {
    condition     = length(local.herdr_runtime_services_rules) == 1
    error_message = "herdr_runtime_services_rules must be exactly 1 (the Orca server), got ${length(local.herdr_runtime_services_rules)}"
  }

  assert {
    condition     = local.herdr_runtime_services_rules[0].dport == tostring(var.pipeline_constants.service_ports.orca_server)
    error_message = "Orca server rule must track the orca_server service-port constant"
  }

  assert {
    condition     = alltrue([for r in local.herdr_runtime_services_rules : r.source == local.internal_src])
    error_message = "every herdr runtime service rule must be scoped to the internal networks"
  }
}

# --- agent-sandbox VM profile ---

run "ai_sandbox_ingress_rule_scoped_to_ingress_src" {
  command = plan

  variables {
    ai_sandbox_ingress_src = "192.168.10.7,192.168.10.8"
  }

  assert {
    condition     = length(local.ai_sandbox_ingress_rules) == 1
    error_message = "ai_sandbox_ingress_rules must be exactly one rule (HTTPS from ingress), got ${length(local.ai_sandbox_ingress_rules)}"
  }

  assert {
    condition     = local.ai_sandbox_ingress_rules[0].proto == "tcp" && local.ai_sandbox_ingress_rules[0].dport == "443"
    error_message = "ai_sandbox ingress rule must be TCP 443, got proto='${local.ai_sandbox_ingress_rules[0].proto}' dport='${local.ai_sandbox_ingress_rules[0].dport}'"
  }

  assert {
    condition     = local.ai_sandbox_ingress_rules[0].source == var.ai_sandbox_ingress_src
    error_message = "ai_sandbox ingress source must be var.ai_sandbox_ingress_src, got '${local.ai_sandbox_ingress_rules[0].source}'"
  }

  assert {
    condition     = local.ai_sandbox_ingress_rules[0].source != local.internal_src
    error_message = "ai_sandbox ingress source must NOT be the internal networks — it is scoped to the ingress instances"
  }
}

# A sourceless inbound rule would accept the port from anywhere.
run "ai_sandbox_ingress_rule_omitted_without_ingress_src" {
  command = plan

  assert {
    condition     = length(local.ai_sandbox_ingress_rules) == 0
    error_message = "with no ingress address the ai_sandbox inbound rule must be omitted, got ${length(local.ai_sandbox_ingress_rules)}"
  }
}

# Default deny both ways; the profile reaches WAN only through the shared
# outbound groups and never opens a blanket inbound.
run "ai_sandbox_vm_denies_by_default_and_attaches_the_profile_groups" {
  command = plan

  variables {
    ai_sandbox_vm_ids          = { "ai-sandbox-01" = 515100 }
    package_cache_destinations = ["cache-guest-primary"]
  }

  assert {
    condition     = proxmox_virtual_environment_firewall_options.ai_sandbox_vm["ai-sandbox-01"].input_policy == "DROP" && proxmox_virtual_environment_firewall_options.ai_sandbox_vm["ai-sandbox-01"].output_policy == "DROP"
    error_message = "the ai_sandbox VM must default-deny in and out"
  }

  assert {
    condition = toset([for r in proxmox_virtual_environment_firewall_rules.ai_sandbox_vm["ai-sandbox-01"].rule : r.security_group]) == toset([
      proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name,
      proxmox_virtual_environment_cluster_firewall_security_group.ai_proxied_egress[0].name,
      proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name,
      proxmox_virtual_environment_cluster_firewall_security_group.outbound_http[0].name,
      proxmox_virtual_environment_cluster_firewall_security_group.ai_sandbox_ingress[0].name,
      proxmox_virtual_environment_cluster_firewall_security_group.package_cache_egress["active"].name,
      proxmox_virtual_environment_cluster_firewall_security_group.ai_sandbox_syslog[0].name,
    ])
    error_message = "the ai_sandbox VM must attach exactly internal_access, ai_proxied_egress, outbound_https, outbound_http, ai_sandbox_ingress, package_cache_egress and ai_sandbox_syslog"
  }

  assert {
    condition = (
      length(proxmox_virtual_environment_cluster_firewall_security_group.ai_sandbox_syslog[0].rule) == 1 &&
      alltrue([for rule in proxmox_virtual_environment_cluster_firewall_security_group.ai_sandbox_syslog[0].rule : rule.type == "out" && rule.proto == "tcp" && rule.dport == "1517"])
    )
    error_message = "ai_sandbox_syslog must hold one outbound TCP rule for the Linux syslog pipeline port"
  }

  assert {
    condition = (
      length(proxmox_virtual_environment_cluster_firewall_security_group.package_cache_egress["active"].rule) == 4 &&
      alltrue([for rule in proxmox_virtual_environment_cluster_firewall_security_group.package_cache_egress["active"].rule : rule.type == "out" && rule.dest == "cache-guest-primary"])
    )
    error_message = "with no Pepper container, the ai_sandbox VM alone must create the package-cache egress group with its four rules to the cache guests only"
  }
}

# --- per-agent roster firewall ---

run "agent_owned_system_access_is_scoped_to_owners_and_ingress_vip" {
  command = plan

  variables {
    agent_ingress_vip = "192.0.2.9"
    agent_system_ports = {
      splunk = [8089, 8000]
      cribl  = [9000]
    }
    agent_system_hosts = {
      splunk = ["192.0.2.200", "192.0.2.201"]
      cribl  = ["192.0.2.202"]
    }
    agent_containers = {
      "research-scout" = { vm_id = 240, owns = ["splunk", "cribl"] }
      "support-guide"  = { vm_id = 241, owns = [] }
    }
  }

  assert {
    condition = contains(
      [for rule in proxmox_virtual_environment_firewall_rules.agent_container["research-scout"].rule : rule.security_group],
      proxmox_virtual_environment_cluster_firewall_security_group.agent_owned_system["splunk"].name,
    )
    error_message = "The Splunk owner must attach the owned-splunk group."
  }

  assert {
    condition = !contains(
      [for rule in proxmox_virtual_environment_firewall_rules.agent_container["support-guide"].rule : rule.security_group],
      proxmox_virtual_environment_cluster_firewall_security_group.agent_owned_system["splunk"].name,
    )
    error_message = "A non-owner must not attach the owned-splunk group."
  }

  assert {
    condition = (
      toset([for rule in proxmox_virtual_environment_cluster_firewall_security_group.agent_owned_system["splunk"].rule : rule.dport]) == toset([
        tostring(var.pipeline_constants.service_ports.splunk_mgmt),
        tostring(var.pipeline_constants.service_ports.splunk_web),
      ]) &&
      alltrue([for rule in proxmox_virtual_environment_cluster_firewall_security_group.agent_owned_system["splunk"].rule : (
        rule.type == "out" && rule.action == "ACCEPT" && rule.proto == "tcp" &&
        rule.dest == join(",", var.agent_system_hosts["splunk"]) && rule.dest != local.internal_src
      )])
    )
    error_message = "owned-splunk must ACCEPT its cataloged TCP ports only to its joined host addresses."
  }

  assert {
    condition = (
      proxmox_virtual_environment_cluster_firewall_security_group.agent_owned_system["cribl"].rule[0].dport == tostring(var.pipeline_constants.service_ports.cribl_stream_api) &&
      proxmox_virtual_environment_cluster_firewall_security_group.agent_owned_system["cribl"].rule[0].dest == join(",", var.agent_system_hosts["cribl"]) &&
      proxmox_virtual_environment_cluster_firewall_security_group.agent_owned_system["cribl"].rule[0].dest != local.internal_src
    )
    error_message = "owned-cribl must ACCEPT its cataloged port only to Cribl Stream hosts."
  }

  assert {
    condition = (
      proxmox_virtual_environment_cluster_firewall_security_group.agent_ingress_https["agents"].rule[0].dport == "443" &&
      proxmox_virtual_environment_cluster_firewall_security_group.agent_ingress_https["agents"].rule[0].dest == var.agent_ingress_vip &&
      proxmox_virtual_environment_cluster_firewall_security_group.agent_ingress_https["agents"].rule[0].dest != "0.0.0.0/0" &&
      !contains(
        [for rule in proxmox_virtual_environment_firewall_rules.agent_container["research-scout"].rule : rule.security_group],
        proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name,
      ) &&
      !contains(
        [for rule in proxmox_virtual_environment_firewall_rules.agent_container["support-guide"].rule : rule.security_group],
        proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name,
      )
    )
    error_message = "Roster agents must use TCP 443 to the ingress VIP and must not attach 443-to-any."
  }

  assert {
    condition = (
      proxmox_virtual_environment_firewall_options.agent_container["research-scout"].container_id == 240 &&
      proxmox_virtual_environment_firewall_options.agent_container["research-scout"].dhcp
    )
    error_message = "Agent firewall options must use the roster vm_id and allow DHCP."
  }
}

run "legacy_hermes_denies_owned_systems_first" {
  command = plan

  variables {
    agent_ingress_vip          = "192.0.2.9"
    hermes_agent_container_ids = { "hermes-agent" = 242 }
    agent_system_ports = {
      splunk = [8089, 8000]
      cribl  = [9000]
    }
    agent_system_hosts = {
      splunk = ["192.0.2.200", "192.0.2.201"]
      cribl  = ["192.0.2.202"]
    }
    agent_containers = {
      "research-scout" = { vm_id = 240, owns = ["splunk", "cribl"] }
    }
  }

  assert {
    condition = (
      proxmox_virtual_environment_firewall_rules.hermes_agent_container["hermes-agent"].rule[0].security_group ==
      proxmox_virtual_environment_cluster_firewall_security_group.hermes_agent_deny_owned_systems["active"].name
    )
    error_message = "The legacy Hermes deny-owned-systems group must be its first firewall rule."
  }

  assert {
    condition = (
      toset([for rule in proxmox_virtual_environment_cluster_firewall_security_group.hermes_agent_deny_owned_systems["active"].rule : rule.dport]) == toset([
        tostring(var.pipeline_constants.service_ports.splunk_mgmt),
        tostring(var.pipeline_constants.service_ports.splunk_web),
        tostring(var.pipeline_constants.service_ports.cribl_stream_api),
      ]) &&
      alltrue([for rule in proxmox_virtual_environment_cluster_firewall_security_group.hermes_agent_deny_owned_systems["active"].rule : (
        rule.type == "out" && rule.action == "DROP" && rule.proto == "tcp" &&
        rule.dest != local.internal_src && (
          (contains([
            tostring(var.pipeline_constants.service_ports.splunk_mgmt),
            tostring(var.pipeline_constants.service_ports.splunk_web),
          ], rule.dport) && rule.dest == join(",", var.agent_system_hosts["splunk"])) ||
          (rule.dport == tostring(var.pipeline_constants.service_ports.cribl_stream_api) && rule.dest == join(",", var.agent_system_hosts["cribl"]))
        )
      )])
    )
    error_message = "The Hermes deny group must DROP each owned system port only to that system's joined host addresses."
  }
}

run "empty_agent_roster_creates_no_agent_firewall_objects" {
  command = plan

  assert {
    condition = (
      length(proxmox_virtual_environment_firewall_options.agent_container) == 0 &&
      length(proxmox_virtual_environment_firewall_rules.agent_container) == 0 &&
      length(proxmox_virtual_environment_cluster_firewall_security_group.agent_owned_system) == 0 &&
      length(proxmox_virtual_environment_cluster_firewall_security_group.agent_ingress_https) == 0 &&
      length(proxmox_virtual_environment_cluster_firewall_security_group.hermes_agent_deny_owned_systems) == 0
    )
    error_message = "An empty roster must create no agent-specific firewall objects."
  }
}

run "legacy_hermes_rules_are_unchanged_without_owned_systems" {
  command = plan

  variables {
    hermes_agent_container_ids = { "hermes-agent" = 242 }
  }

  assert {
    condition = (
      length(proxmox_virtual_environment_cluster_firewall_security_group.hermes_agent_deny_owned_systems) == 0 &&
      [for rule in proxmox_virtual_environment_firewall_rules.hermes_agent_container["hermes-agent"].rule : rule.security_group] == [
        proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name,
        proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name,
        proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name,
        proxmox_virtual_environment_cluster_firewall_security_group.hermes_webhook_services[0].name,
      ]
    )
    error_message = "Without an owned system, Hermes must keep its existing group list and order."
  }
}

# --- per-guest node resolution for container firewall resources ---

run "container_firewall_resolves_the_placement_node_per_guest" {
  command = plan

  variables {
    youtrack_container_ids = {
      "placed-guest"   = 301
      "unlisted-guest" = 302
    }
    container_nodes = {
      "301" = "node-two"
    }
  }

  assert {
    condition     = proxmox_virtual_environment_firewall_options.youtrack_container["placed-guest"].node_name == "node-two" && proxmox_virtual_environment_firewall_rules.youtrack_container["placed-guest"].node_name == "node-two"
    error_message = "A guest whose VM ID is in container_nodes must get its firewall options and rules on that node."
  }

  assert {
    condition     = proxmox_virtual_environment_firewall_options.youtrack_container["unlisted-guest"].node_name == var.node_name && proxmox_virtual_environment_firewall_rules.youtrack_container["unlisted-guest"].node_name == var.node_name
    error_message = "A guest whose VM ID is absent from container_nodes must keep the stack node_name."
  }
}

# --- Splunk VM node targeting and point-to-point source rules ---

run "splunk_vm_firewall_uses_its_configured_node" {
  command = plan

  variables {
    splunk_vm_ids    = { "splunk-vm" = 200 }
    splunk_node_name = "node-two"
  }

  assert {
    condition = (
      proxmox_virtual_environment_firewall_options.splunk_vm["splunk-vm"].node_name == "node-two" &&
      proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].node_name == "node-two"
    )
    error_message = "Splunk VM firewall options and rules must use splunk_node_name when it differs from node_name."
  }
}

run "empty_splunk_sources_keep_existing_service_group" {
  command = plan

  variables {
    splunk_vm_ids = { "splunk-vm" = 200 }
  }

  assert {
    condition = [
      for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule.security_group
      ] == [
      proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name,
      proxmox_virtual_environment_cluster_firewall_security_group.splunk_services[0].name,
      proxmox_virtual_environment_cluster_firewall_security_group.syslog[0].name,
      proxmox_virtual_environment_cluster_firewall_security_group.splunk_cluster[0].name,
      proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name,
    ]
    error_message = "Empty Splunk source lists must preserve the existing firewall group list and order."
  }
}

run "configured_splunk_sources_render_scoped_per_port_rules" {
  command = plan

  variables {
    splunk_vm_ids             = { "splunk-vm" = 200 }
    splunk_subnet_sources     = ["192.0.2.0/24"]
    splunk_web_sources        = ["198.51.100.0/24"]
    splunk_mgmt_sources       = ["198.51.100.0/24"]
    splunk_hec_sources        = ["192.0.2.0/24"]
    splunk_forwarding_sources = ["192.0.2.0/24"]
  }

  assert {
    condition = !contains(
      [for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule.security_group],
      proxmox_virtual_environment_cluster_firewall_security_group.splunk_services[0].name
    )
    error_message = "A configured Splunk service source must remove the shared internal-wide service group."
  }

  assert {
    condition = (
      length([for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule if rule.dport == "8000"]) == 1 &&
      one([for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule if rule.dport == "8000"]).proto == "tcp" &&
      one([for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule if rule.dport == "8000"]).source == "198.51.100.0/24"
    )
    error_message = "Splunk Web must have one TCP rule from its configured sources."
  }

  assert {
    condition = (
      length([for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule if rule.dport == "8089"]) == 1 &&
      one([for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule if rule.dport == "8089"]).proto == "tcp" &&
      one([for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule if rule.dport == "8089"]).source == "198.51.100.0/24"
    )
    error_message = "The Splunk REST API must have one TCP rule from its configured sources."
  }

  assert {
    condition = (
      length([for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule if rule.dport == "8088"]) == 1 &&
      one([for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule if rule.dport == "8088"]).proto == "tcp" &&
      one([for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule if rule.dport == "8088"]).source == "192.0.2.0/24"
    )
    error_message = "Splunk HEC must have one TCP rule from its configured sources."
  }

  assert {
    condition = (
      length([for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule if rule.dport == "9997"]) == 1 &&
      one([for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule if rule.dport == "9997"]).proto == "tcp" &&
      one([for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule if rule.dport == "9997"]).source == "192.0.2.0/24"
    )
    error_message = "Splunk forwarding must have one TCP rule from its configured sources."
  }

  assert {
    condition = (
      length([for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule if rule.comment == "Splunk subnet TCP from configured CIDRs"]) == 1 &&
      one([for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule if rule.comment == "Splunk subnet TCP from configured CIDRs"]).proto == "tcp" &&
      length([for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule if rule.comment == "Splunk subnet UDP from configured CIDRs"]) == 1 &&
      one([for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule if rule.comment == "Splunk subnet UDP from configured CIDRs"]).proto == "udp" &&
      length([for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule if rule.comment == "Splunk subnet ICMP from configured CIDRs"]) == 1 &&
      one([for rule in proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-vm"].rule : rule if rule.comment == "Splunk subnet ICMP from configured CIDRs"]).proto == "icmp"
    )
    error_message = "The Splunk subnet must receive named TCP, UDP, and ICMP rules."
  }
}

run "splunk_source_lists_reject_invalid_cidr" {
  command = plan

  variables {
    splunk_vm_ids      = { "splunk-vm" = 200 }
    splunk_hec_sources = ["invalid-cidr"]
  }

  expect_failures = [var.splunk_hec_sources]
}

run "ingress_guest_sends_and_receives_vrrp_and_answers_the_scraper" {
  command = plan

  variables {
    internal_networks              = ["192.168.0.0/16"]
    prometheus_scraper_trusted_src = "192.0.2.30"
    ingress_container_ids          = { traefik = 130 }
  }

  assert {
    condition = toset([
      for rule in proxmox_virtual_environment_firewall_rules.ingress_container["traefik"].rule : rule.type if rule.proto == "vrrp" && rule.action == "ACCEPT"
    ]) == toset(["in", "out"])
    error_message = "VRRP must be allowed in both directions, or two instances can hold the virtual IP."
  }

  assert {
    condition = [
      for rule in proxmox_virtual_environment_firewall_rules.ingress_container["traefik"].rule : rule.source if rule.dport == "8082"
    ] == [var.prometheus_scraper_trusted_src]
    error_message = "Traefik metrics must be open to the Prometheus scraper only."
  }
}

run "dns_guest_answers_dns_on_both_protocols_and_the_console" {
  command = plan

  variables {
    internal_networks = ["192.168.0.0/16"]
    dns_container_ids = { resolver = 131 }
  }

  assert {
    condition = toset([
      for rule in proxmox_virtual_environment_firewall_rules.dns_container["resolver"].rule : "${rule.proto}/${rule.dport} ${rule.source}"
      if rule.type == "in" && rule.action == "ACCEPT"
      ]) == toset([
      "tcp/53 192.168.0.0/16",
      "udp/53 192.168.0.0/16",
      "tcp/${var.pipeline_constants.service_ports.technitium_web} 192.168.0.0/16",
    ])
    error_message = "A DNS guest must accept DNS over TCP and UDP and the web console, from internal only."
  }
}

run "prometheus_web_is_open_to_mgmt_on_the_prometheus_guest_only" {
  command = plan

  variables {
    monitoring_container_ids = { "prometheus" = 301, "other-monitor" = 302 }
    network_cidrs            = { mgmt = "192.0.2.0/24" }
  }

  assert {
    condition = {
      for guest, rules in proxmox_virtual_environment_firewall_rules.monitoring_container : guest => [
        for rule in rules.rule : "${rule.type} ${rule.action} ${rule.proto} ${rule.dport} ${rule.source}" if rule.dport != null
      ]
      } == {
      "prometheus"    = ["in ACCEPT tcp ${var.pipeline_constants.service_ports.prometheus_web} 192.0.2.0/24"]
      "other-monitor" = []
    }
    error_message = "Only the prometheus guest accepts the Prometheus web port, and only from the mgmt network."
  }

  assert {
    condition     = !contains(local.monitoring_services_rules[*].dport, tostring(var.pipeline_constants.service_ports.prometheus_web))
    error_message = "The shared monitoring group must not open the Prometheus web port."
  }
}
