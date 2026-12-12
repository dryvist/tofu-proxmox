# Splunk container firewall resources live in modules/firewall/splunk_container_rules.tf
# Pipeline container firewall resources live in modules/firewall/pipeline_container_rules.tf
# (both extracted so container_rules.tf stays under the shared _file-size
# workflow's 12 KB error threshold — same reason s3_rules.tf was split out).

# Cribl Stream containers (receives from Edge, routes to Splunk HEC)

resource "proxmox_virtual_environment_firewall_options" "cribl_stream_container" {
  for_each = var.container_ids_in_scope == null ? var.cribl_stream_container_ids : {
    for key, guest in var.cribl_stream_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name     = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id  = each.value
  enabled       = local.firewall_defaults.enabled
  input_policy  = local.firewall_defaults.input_policy
  output_policy = local.firewall_defaults.output_policy
  log_level_in  = local.firewall_defaults.log_level_in
  log_level_out = local.firewall_defaults.log_level_out

  # DHCP-first guests sit behind DROP policies: the dhcp allow lets their
  # DISCOVER/OFFER exchange through, or a fresh lease request never completes.
  dhcp = true

  depends_on = [proxmox_virtual_environment_cluster_firewall.main]
}

resource "proxmox_virtual_environment_firewall_rules" "cribl_stream_container" {
  for_each = var.container_ids_in_scope == null ? var.cribl_stream_container_ids : {
    for key, guest in var.cribl_stream_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.cribl_stream_services[0].name, "cribl-stream-svc")
    comment        = "Cribl Stream API and HEC input"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.syslog[0].name, "syslog")
    comment        = "Syslog ingestion (TCP/UDP 514, 1514-1518)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.netflow[0].name, "netflow")
    comment        = "NetFlow/IPFIX ingestion (UDP 2055)"
  }

  # HAProxy balances every ai_log_routing frontend PORT-TO-PORT onto this
  # pair (backend ai_backend_<port> -> stream:<port>), so the per-source
  # in_ai_* listeners need the same accepts the HAProxy frontends carry.
  # Without this every AI family except the 10300 S2S path is dropped here
  # while HAProxy's tcp-check marks the backend down and resets senders.
  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.ai_log_ingest[0].name, "ai-log-ingest")
    comment        = "AI/LLM log-ingest backends (HAProxy -> per-port in_ai_* listeners)"
  }

  # OTLP trace ingest. The OTLP listener lives on Stream, not Edge — trace
  # fan-out (Splunk plus the LLM-observability backend) consolidated here and
  # the Edge input was removed. The accept did not move with it, so exporters
  # resolved the right host, connected to nothing, and retried until their
  # batches aged out. That failure is invisible from both ends: an OTLP
  # exporter reports export failure only in its own service log, and a
  # listener nothing reaches has nothing to log.
  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.otlp_ingest[0].name, "otlp-ingest")
    comment        = "OTLP trace ingest (producers -> in_otel listener)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name, "outbound-internal")
    comment        = "Outbound to internal only (reaches Splunk HEC 8088)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name, "outbound-https")
    comment        = "Outbound HTTPS (Cribl license telemetry)"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.cribl_stream_container]
}

# Notification containers (Mailpit, ntfy)

resource "proxmox_virtual_environment_firewall_options" "notification_container" {
  for_each = var.container_ids_in_scope == null ? var.notification_container_ids : {
    for key, guest in var.notification_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name     = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id  = each.value
  enabled       = local.firewall_defaults.enabled
  input_policy  = local.firewall_defaults.input_policy
  output_policy = "ACCEPT"
  log_level_in  = local.firewall_defaults.log_level_in
  log_level_out = local.firewall_defaults.log_level_out

  depends_on = [proxmox_virtual_environment_cluster_firewall.main]
}

resource "proxmox_virtual_environment_firewall_rules" "notification_container" {
  for_each = var.container_ids_in_scope == null ? var.notification_container_ids : {
    for key, guest in var.notification_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.notification_services[0].name, "notification-svc")
    comment        = "Notification services (Mailpit SMTP/Web, ntfy HTTP)"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.notification_container]
}

# Package caches (outbound ACCEPT for upstream mirrors)

resource "proxmox_virtual_environment_firewall_options" "apt_cacher_ng_container" {
  for_each = var.container_ids_in_scope == null ? var.apt_cacher_ng_container_ids : {
    for key, guest in var.apt_cacher_ng_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name     = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id  = each.value
  enabled       = local.firewall_defaults.enabled
  input_policy  = local.firewall_defaults.input_policy
  output_policy = "ACCEPT"
  log_level_in  = local.firewall_defaults.log_level_in
  log_level_out = local.firewall_defaults.log_level_out

  # DHCP-first guests sit behind DROP policies: the dhcp allow lets their
  # DISCOVER/OFFER exchange through, or a fresh lease request never completes.
  dhcp = true

  depends_on = [proxmox_virtual_environment_cluster_firewall.main]
}

resource "proxmox_virtual_environment_firewall_rules" "apt_cacher_ng_container" {
  for_each = var.container_ids_in_scope == null ? var.apt_cacher_ng_container_ids : {
    for key, guest in var.apt_cacher_ng_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.apt_cacher_ng_services[0].name, "apt-cacher-ng-svc")
    comment        = "Package cache service ports"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.apt_cacher_ng_container]
}

# Git mirror listeners accept requests only from the ingress proxies.
resource "proxmox_virtual_environment_firewall_options" "git_mirror_container" {
  for_each = var.container_ids_in_scope == null ? var.git_mirror_container_ids : {
    for key, guest in var.git_mirror_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name     = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id  = each.value
  enabled       = local.firewall_defaults.enabled
  input_policy  = local.firewall_defaults.input_policy
  output_policy = local.firewall_defaults.output_policy
  log_level_in  = local.firewall_defaults.log_level_in
  log_level_out = local.firewall_defaults.log_level_out

  depends_on = [proxmox_virtual_environment_cluster_firewall.main]
}

resource "proxmox_virtual_environment_firewall_rules" "git_mirror_container" {
  for_each = var.container_ids_in_scope == null ? var.git_mirror_container_ids : {
    for key, guest in var.git_mirror_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.git_mirror_access[0].name, "git-mirror-access")
    comment        = "Trusted administration and monitoring access"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.git_mirror_services[0].name, "git-mirror-svc")
    comment        = "Git mirror listeners from ingress proxies"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name, "outbound-internal")
    comment        = "Outbound internal access for OpenBao"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name, "outbound-https")
    comment        = "Outbound HTTPS for GitHub synchronization"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.git_mirror_container]
}

# Vector database containers (Qdrant — HTTP 6333, gRPC 6334)

resource "proxmox_virtual_environment_firewall_options" "vectordb_container" {
  for_each = var.container_ids_in_scope == null ? var.vectordb_container_ids : {
    for key, guest in var.vectordb_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name     = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id  = each.value
  enabled       = local.firewall_defaults.enabled
  input_policy  = local.firewall_defaults.input_policy
  output_policy = local.firewall_defaults.output_policy
  log_level_in  = local.firewall_defaults.log_level_in
  log_level_out = local.firewall_defaults.log_level_out

  # DHCP-first guest behind DROP policies (same reason as llm_fabric_rules.tf).
  dhcp = true

  depends_on = [proxmox_virtual_environment_cluster_firewall.main]
}

resource "proxmox_virtual_environment_firewall_rules" "vectordb_container" {
  for_each = var.container_ids_in_scope == null ? var.vectordb_container_ids : {
    for key, guest in var.vectordb_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.vectordb_services[0].name, "vectordb-svc")
    comment        = "Vector database (Qdrant HTTP, gRPC)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name, "outbound-internal")
    comment        = "Outbound to internal only"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name, "outbound-https")
    comment        = "Outbound HTTPS (Docker install/images)"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.vectordb_container]
}

# RAG engine containers (LlamaIndex — no service ports, outbound-internal only)

resource "proxmox_virtual_environment_firewall_options" "rag_container" {
  for_each = var.container_ids_in_scope == null ? var.rag_container_ids : {
    for key, guest in var.rag_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name     = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id  = each.value
  enabled       = local.firewall_defaults.enabled
  input_policy  = local.firewall_defaults.input_policy
  output_policy = local.firewall_defaults.output_policy
  log_level_in  = local.firewall_defaults.log_level_in
  log_level_out = local.firewall_defaults.log_level_out

  # DHCP-first guest behind DROP policies (same reason as llm_fabric_rules.tf).
  dhcp = true

  depends_on = [proxmox_virtual_environment_cluster_firewall.main]
}

resource "proxmox_virtual_environment_firewall_rules" "rag_container" {
  for_each = var.container_ids_in_scope == null ? var.rag_container_ids : {
    for key, guest in var.rag_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name, "outbound-internal")
    comment        = "Outbound to internal only"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name, "outbound-https")
    comment        = "Outbound HTTPS (pip/PyPI installs)"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.rag_container]
}

# Object storage container firewall resources: modules/firewall/s3_rules.tf
