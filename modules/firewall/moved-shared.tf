moved {
  from = proxmox_node_firewall.node
  to   = proxmox_node_firewall.node[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall.main
  to   = proxmox_virtual_environment_cluster_firewall.main[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.agentgateway_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.agentgateway_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.ai_full_net_egress
  to   = proxmox_virtual_environment_cluster_firewall_security_group.ai_full_net_egress[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.ai_github_egress
  to   = proxmox_virtual_environment_cluster_firewall_security_group.ai_github_egress[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.ai_log_ingest
  to   = proxmox_virtual_environment_cluster_firewall_security_group.ai_log_ingest[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.ai_orchestration_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.ai_orchestration_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.ai_proxied_egress
  to   = proxmox_virtual_environment_cluster_firewall_security_group.ai_proxied_egress[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.ai_sandbox_ingress
  to   = proxmox_virtual_environment_cluster_firewall_security_group.ai_sandbox_ingress[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.ai_sandbox_syslog
  to   = proxmox_virtual_environment_cluster_firewall_security_group.ai_sandbox_syslog[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.ai_terrakube_egress
  to   = proxmox_virtual_environment_cluster_firewall_security_group.ai_terrakube_egress[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.apt_cacher_ng_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.apt_cacher_ng_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.authelia_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.authelia_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.clickhouse_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.clickhouse_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.crawl4ai_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.crawl4ai_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.cribl_stream_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.cribl_stream_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.firecrawl_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.firecrawl_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.git_mirror_access
  to   = proxmox_virtual_environment_cluster_firewall_security_group.git_mirror_access[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.git_mirror_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.git_mirror_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.glance_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.glance_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.grafana_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.grafana_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.herdr_client_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.herdr_client_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.herdr_runtime_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.herdr_runtime_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.hermes_ui_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.hermes_ui_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.hermes_webhook_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.hermes_webhook_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.hindsight_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.hindsight_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.homarr_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.homarr_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.homebox_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.homebox_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.homepage_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.homepage_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.honeypot_notify_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.honeypot_notify_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.honeypot_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.honeypot_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.idrac_kvm_svc
  to   = proxmox_virtual_environment_cluster_firewall_security_group.idrac_kvm_svc[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.internal_access
  to   = proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.langfuse_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.langfuse_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.leantime_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.leantime_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.llm_classify_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.llm_classify_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.llm_fast_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.llm_fast_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.llm_gpu_small_router_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.llm_gpu_small_router_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.llm_redis_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.llm_redis_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.llm_router_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.llm_router_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.mcp_gateway_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.mcp_gateway_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.monitoring_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.monitoring_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.nautobot_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.nautobot_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.netflow
  to   = proxmox_virtual_environment_cluster_firewall_security_group.netflow[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.next_ai_drawio_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.next_ai_drawio_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.node_exporter
  to   = proxmox_virtual_environment_cluster_firewall_security_group.node_exporter[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.notification_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.notification_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.ntp_server
  to   = proxmox_virtual_environment_cluster_firewall_security_group.ntp_server[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.openbao_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.openbao_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.otel_ingest
  to   = proxmox_virtual_environment_cluster_firewall_security_group.otel_ingest[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.otlp_ingest
  to   = proxmox_virtual_environment_cluster_firewall_security_group.otlp_ingest[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.outbound_http
  to   = proxmox_virtual_environment_cluster_firewall_security_group.outbound_http[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.outbound_https
  to   = proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal
  to   = proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.phoenix_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.phoenix_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.pipeline_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.pipeline_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.postgres_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.postgres_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.rdp_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.rdp_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.s3_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.s3_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.splunk_cluster
  to   = proxmox_virtual_environment_cluster_firewall_security_group.splunk_cluster[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.splunk_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.splunk_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.squid_proxy_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.squid_proxy_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.status_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.status_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.syslog
  to   = proxmox_virtual_environment_cluster_firewall_security_group.syslog[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.vectordb_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.vectordb_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.vikunja_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.vikunja_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.wall_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.wall_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.youtrack_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.youtrack_services[0]
}

moved {
  from = proxmox_virtual_environment_cluster_firewall_security_group.zammad_services
  to   = proxmox_virtual_environment_cluster_firewall_security_group.zammad_services[0]
}

moved {
  from = proxmox_virtual_environment_firewall_rules.node
  to   = proxmox_virtual_environment_firewall_rules.node[0]
}
