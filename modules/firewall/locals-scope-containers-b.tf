# Per-guest maps limited to the guests this instance owns; a null scope keeps
# every guest. Peer-address sets keep using the full maps.
locals {
  scoped_dns_container_ids = var.container_ids_in_scope == null ? var.dns_container_ids : {
    for key, guest in var.dns_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_icons_container_ids = var.container_ids_in_scope == null ? var.icons_container_ids : {
    for key, guest in var.icons_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_ingress_container_ids = var.container_ids_in_scope == null ? var.ingress_container_ids : {
    for key, guest in var.ingress_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_langfuse_container_ids = var.container_ids_in_scope == null ? var.langfuse_container_ids : {
    for key, guest in var.langfuse_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_leantime_container_ids = var.container_ids_in_scope == null ? var.leantime_container_ids : {
    for key, guest in var.leantime_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_llm_classify_container_ids = var.container_ids_in_scope == null ? var.llm_classify_container_ids : {
    for key, guest in var.llm_classify_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_llm_redis_container_ids = var.container_ids_in_scope == null ? var.llm_redis_container_ids : {
    for key, guest in var.llm_redis_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_llm_router_container_ids = var.container_ids_in_scope == null ? var.llm_router_container_ids : {
    for key, guest in var.llm_router_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_mcp_gateway_container_ids = var.container_ids_in_scope == null ? var.mcp_gateway_container_ids : {
    for key, guest in var.mcp_gateway_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_media_container_ids = var.container_ids_in_scope == null ? var.media_container_ids : {
    for key, guest in var.media_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_monitoring_container_ids = var.container_ids_in_scope == null ? var.monitoring_container_ids : {
    for key, guest in var.monitoring_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_nautobot_container_ids = var.container_ids_in_scope == null ? var.nautobot_container_ids : {
    for key, guest in var.nautobot_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_notification_container_ids = var.container_ids_in_scope == null ? var.notification_container_ids : {
    for key, guest in var.notification_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_openbao_container_ids = var.container_ids_in_scope == null ? var.openbao_container_ids : {
    for key, guest in var.openbao_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_phoenix_container_ids = var.container_ids_in_scope == null ? var.phoenix_container_ids : {
    for key, guest in var.phoenix_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_pipeline_container_ids = var.container_ids_in_scope == null ? var.pipeline_container_ids : {
    for key, guest in var.pipeline_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_postgres_container_ids = var.container_ids_in_scope == null ? var.postgres_container_ids : {
    for key, guest in var.postgres_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_rag_container_ids = var.container_ids_in_scope == null ? var.rag_container_ids : {
    for key, guest in var.rag_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_s3_container_ids = var.container_ids_in_scope == null ? var.s3_container_ids : {
    for key, guest in var.s3_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_specialist_eval_container_ids = var.container_ids_in_scope == null ? var.specialist_eval_container_ids : {
    for key, guest in var.specialist_eval_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_splunk_container_ids = var.container_ids_in_scope == null ? var.splunk_container_ids : {
    for key, guest in var.splunk_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_squid_proxy_container_ids = var.container_ids_in_scope == null ? var.squid_proxy_container_ids : {
    for key, guest in var.squid_proxy_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_status_container_ids = var.container_ids_in_scope == null ? var.status_container_ids : {
    for key, guest in var.status_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_vectordb_container_ids = var.container_ids_in_scope == null ? var.vectordb_container_ids : {
    for key, guest in var.vectordb_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_vikunja_container_ids = var.container_ids_in_scope == null ? var.vikunja_container_ids : {
    for key, guest in var.vikunja_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_wall_container_ids = var.container_ids_in_scope == null ? var.wall_container_ids : {
    for key, guest in var.wall_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_youtrack_container_ids = var.container_ids_in_scope == null ? var.youtrack_container_ids : {
    for key, guest in var.youtrack_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_zammad_container_ids = var.container_ids_in_scope == null ? var.zammad_container_ids : {
    for key, guest in var.zammad_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_llm_gpu_serving_container_ids = var.container_ids_in_scope == null ? local.llm_gpu_serving_container_ids : {
    for key, guest in local.llm_gpu_serving_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
}
