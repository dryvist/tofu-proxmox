mock_provider "proxmox" {}

variables {
  node_name                      = "node-example"
  management_network             = "192.0.2.0/24"
  splunk_network                 = "192.0.2.200"
  internal_networks              = ["192.0.2.0/24"]
  ai_network                     = "198.51.100.0/24"
  llm_router_trusted_src         = "192.0.2.7,192.0.2.8,192.0.2.30"
  prometheus_scraper_trusted_src = "192.0.2.30"
  pipeline_constants = {
    service_ports = {
      haproxy_stats             = 8404, splunk_web = 8000, splunk_hec = 8088, splunk_mgmt = 8089
      splunk_forwarding         = 9997, cribl_edge_api = 9420, cribl_stream_api = 9000
      cribl_s2s                 = 10300, cribl_s2s_metrics = 10360, cribl_pve_metrics = 10370, vikunja_task_events = 10371
      cribl_prometheus_rw       = 9201, apt_cacher_ng = 3142, squid_proxy = 3128
      pypi_cache                = 3141, npm_cache = 4873, raw_cache = 8081
      object_storage_s3         = 9000, object_storage_console = 9001, openbao_api = 8200
      openbao_cluster           = 8201, postgres_default = 5432, pgbackrest_exporter = 9854, redis_default = 6379
      nautobot_web              = 8080, vikunja_web = 3456, homebox_web = 7745, immich_web = 2283, immich_ml = 3003, immich_valkey = 6379, homarr_web = 7575, homepage_web = 3000
      youtrack_web              = 8080, leantime_web = 80
      glance_web                = 8080, wall_web = 8080, gatus_web = 8080, uptime_kuma_web = 3001
      grafana_web               = 3000, victoriametrics = 8428, vmauth = 8427, authelia_portal = 9091, zammad_web = 8080
      mcp_gateway_web           = 4444, ntp = 123, idrac_kvm_r410 = 5410, idrac_kvm_r710 = 5710
      smokeping_web             = 80, speedtest_exporter = 9798, smokeping_prober = 9374
      blackbox_exporter         = 9115, atlas_exporter = 9400, dcgm_exporter = 9400, irtt = 2112, prometheus_web = 9090, node_exporter = 9100, zfs_exporter = 9134
      llm_fast_api              = 10434, llm_gpu_serving_api = 10440, llm_fast_trial_api = 10436, llm_classify_api = 8000, llm_router_api = 4000, agentgateway_proxy = 8080
      agentgateway_admin        = 15000, agentgateway_metrics = 15020, hermes_webhook = 8644
      hermes_api                = 8642, hermes_a2a = 9901, hermes_dashboard = 8080, hermes_ui_workspace = 3000
      hermes_ui_mission_control = 3001, herdr_relay_ws = 8375, orca_server = 6768
      hermes_webapp             = 9120, n8n_web = 5678, crawl4ai_api = 11235, searxng_api = 8080, vpn_exit_proxy = 8888, hatchet_web = 8090, hatchet_grpc = 7072, hatchet_health = 8733
      dify_web                  = 80, langflow_web = 7860, sim_web = 3000
      langfuse_web              = 3000, phoenix_web = 6006, phoenix_grpc = 4317, phoenix_metrics = 9090
      phoenix_postgres_exporter = 9187
      langfuse_redis_exporter   = 9121
      clickhouse_http           = 8123, clickhouse_native = 9000, clickhouse_metrics = 9363, langgraph_api = 8124
      agent_chat_ui_web         = 3000, docling_serve_api = 5001, otel_traces_grpc = 4317
      otel_traces_http          = 4318, otel_metrics_grpc = 4327, otel_metrics_http = 4328
      otel_logs_grpc            = 4337, otel_logs_http = 4338
    }
    syslog_ports = { default = 514, unifi = 1514, palo_alto = 1515, cisco_asa = 1516, linux = 1517, windows = 1518 }
    syslog_port_map = {
      unifi     = { standard = 514, high = 1514, index = "unifi", sourcetype = "ubiquiti:unifi" }
      palo_alto = { standard = 515, high = 1515, index = "firewall", sourcetype = "pan:firewall" }
      cisco_asa = { standard = 516, high = 1516, index = "firewall", sourcetype = "cisco:asa" }
      linux     = { standard = 517, high = 1517, index = "os", sourcetype = "syslog" }
      windows   = { standard = 518, high = 1518, index = "os", sourcetype = "syslog" }
    }
    netflow_ports      = { unifi = 2055 }
    notification_ports = { mailpit_smtp = 1025, mailpit_web = 8025, ntfy_http = 8080 }
    vector_db_ports    = { qdrant_http = 6333, qdrant_grpc = 6334 }
    memory_ports       = { hindsight_api = 8888, hindsight_cp = 9999 }
    extract_ports      = { firecrawl_api = 3002 }
    ai_log_ports = {
      claude_code   = 10311, codex_cli = 10312, agy_cli = 10313, copilot_cli = 10314
      vscode        = 10315, macstudio_llm = 10321, macstudio_gate = 10322, homelab_llm = 10323
      openbao_audit = 10331
    }
    media_ports = {
      qbittorrent_web = 8080, prowlarr_web = 9696, sonarr_web = 8989, radarr_web = 7878
      plex_web        = 32400, seerr_web = 5055, sortarr_web = 8787
      lidarr_web      = 8686, audiobookshelf_web = 13378
    }
    honeypot_ports = {
      apprise_api = 8000, ftp = 21, telnet = 23, http = 80, https = 443, smb = 445
      tftp        = 69, snmp = 161, ntp = 123, sip = 5060, mssql = 1433, mysql = 3306
      postgres    = 5432, rdp = 3389, vnc = 5900, redis = 6379, git = 9418, http_proxy = 8080
    }
    iac_platform_ports = {
      terrakube_ui  = 28080, terrakube_api = 28081, terrakube_registry = 28082
      terrakube_dex = 28083, semaphore_web = 28084
    }
  }
}

run "postgres_pgbackrest_exporter_rule_uses_scraper_source" {
  command = plan

  assert {
    condition = (
      length([
        for rule in local.postgres_services_rules : rule
        if rule.dport == tostring(var.pipeline_constants.service_ports.pgbackrest_exporter)
      ]) == 1 &&
      alltrue([
        for rule in local.postgres_services_rules :
        rule.proto == "tcp" &&
        rule.dport == tostring(var.pipeline_constants.service_ports.pgbackrest_exporter) &&
        rule.source == var.prometheus_scraper_trusted_src
        if rule.dport == tostring(var.pipeline_constants.service_ports.pgbackrest_exporter)
      ])
    )
    error_message = "Postgres must allow the pgBackRest exporter port over TCP from the Prometheus scraper only."
  }
}

run "postgres_pgbackrest_exporter_rule_omitted_without_scraper" {
  command = plan

  variables {
    prometheus_scraper_trusted_src = ""
  }

  assert {
    condition = length([
      for rule in local.postgres_services_rules : rule
      if rule.dport == tostring(var.pipeline_constants.service_ports.pgbackrest_exporter)
    ]) == 0
    error_message = "The pgBackRest exporter rule must be absent when no Prometheus scraper source is configured."
  }
}

run "node_storage_exporters_accept_only_the_scraper" {
  command = plan

  variables {
    manage_shared = true
  }

  assert {
    condition = [
      for rule in proxmox_virtual_environment_firewall_rules.node[0].rule :
      "${rule.action} ${rule.proto} from ${coalesce(rule.source, "anywhere")}" if rule.dport == "9256,9633"
    ] == ["ACCEPT tcp from 192.0.2.30", "DROP tcp from anywhere"]
    error_message = "The node must accept the storage exporter ports from the Prometheus scraper, then drop them for everyone else."
  }
}

run "node_storage_exporters_stay_closed_without_scraper" {
  command = plan

  variables {
    manage_shared                  = true
    prometheus_scraper_trusted_src = ""
  }

  assert {
    condition = [
      for rule in proxmox_virtual_environment_firewall_rules.node[0].rule : rule.action if rule.dport == "9256,9633"
    ] == ["DROP"]
    error_message = "Without a scraper source the storage exporter ports must stay closed."
  }
}

run "empty_database_consumers_preserve_the_existing_postgres_rules" {
  command = plan

  variables {
    manage_shared          = true
    database_consumers     = []
    postgres_container_ids = { "postgres-apps" = 602000 }
  }

  assert {
    condition = (
      local.postgres_services_rules == concat(
        [{
          proto   = "tcp"
          dport   = tostring(var.pipeline_constants.service_ports.postgres_default)
          source  = join(",", var.internal_networks)
          comment = "Postgres (TCP ${var.pipeline_constants.service_ports.postgres_default}) from internal"
        }],
        [{
          proto   = "tcp"
          dport   = tostring(var.pipeline_constants.service_ports.pgbackrest_exporter)
          source  = var.prometheus_scraper_trusted_src
          comment = "pgBackRest exporter scrape from the Prometheus scraper"
        }]
      ) &&
      length(proxmox_virtual_environment_cluster_firewall_security_group.postgres_consumer) == 0 &&
      [for rule in proxmox_virtual_environment_firewall_rules.postgres_container["postgres-apps"].rule : rule.comment] == [
        "Internal access (SSH, ICMP)",
        "Postgres (TCP/${local.svc_ports.postgres_default})",
        "Outbound to internal only",
        "HTTPS to Backblaze (offsite backup repository)",
      ]
    )
    error_message = "An empty database consumer list must keep the existing PostgreSQL allow rules and guest attachments unchanged."
  }
}

run "database_consumer_adds_one_area_rule_to_its_cluster_only" {
  command = plan

  variables {
    manage_shared = true
    database_consumers = [{
      name        = "synthetic_app"
      cluster     = "postgres-apps"
      source_area = "synthetic_area"
    }]
    network_cidrs = {
      synthetic_area = "198.18.40.0/24"
    }
    postgres_container_ids = {
      "postgres-apps" = 602000
      "postgres"      = 303000
    }
  }

  assert {
    condition = (
      length(proxmox_virtual_environment_cluster_firewall_security_group.postgres_consumer) == 1 &&
      length(proxmox_virtual_environment_cluster_firewall_security_group.postgres_consumer["postgres-apps"].rule) == 1 &&
      proxmox_virtual_environment_cluster_firewall_security_group.postgres_consumer["postgres-apps"].rule[0].type == "in" &&
      proxmox_virtual_environment_cluster_firewall_security_group.postgres_consumer["postgres-apps"].rule[0].action == "ACCEPT" &&
      proxmox_virtual_environment_cluster_firewall_security_group.postgres_consumer["postgres-apps"].rule[0].proto == "tcp" &&
      proxmox_virtual_environment_cluster_firewall_security_group.postgres_consumer["postgres-apps"].rule[0].dport == tostring(local.svc_ports.postgres_default) &&
      proxmox_virtual_environment_cluster_firewall_security_group.postgres_consumer["postgres-apps"].rule[0].source == "198.18.40.0/24" &&
      strcontains(proxmox_virtual_environment_cluster_firewall_security_group.postgres_consumer["postgres-apps"].rule[0].comment, "synthetic_area") &&
      length([for rule in proxmox_virtual_environment_firewall_rules.postgres_container["postgres-apps"].rule : rule if rule.comment == "Postgres consumer access (postgres-apps)"]) == 1 &&
      length([for rule in proxmox_virtual_environment_firewall_rules.postgres_container["postgres"].rule : rule if startswith(rule.comment, "Postgres consumer access")]) == 0
    )
    error_message = "A database consumer must add exactly one TCP/5432 area rule and attach it only to its named PostgreSQL cluster guest."
  }
}

run "postgres_reaches_backblaze_and_no_other_outside_address" {
  command = plan

  variables {
    postgres_container_ids = { "postgres-apps" = 602000 }
  }

  assert {
    condition = [
      for rule in proxmox_virtual_environment_firewall_rules.postgres_container["postgres-apps"].rule : rule.dest
      if rule.type == "out"
    ] == [join(",", var.backblaze_cidrs)]
    error_message = "The only outbound rule on a PostgreSQL guest itself must be limited to Backblaze's ranges."
  }
}
