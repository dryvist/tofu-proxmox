# Per-guest maps limited to the guests this instance owns; a null scope keeps
# every guest. Peer-address sets keep using the full maps.
locals {
  scoped_agent_containers = var.container_ids_in_scope == null ? var.agent_containers : {
    for key, guest in var.agent_containers : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_agentgateway_container_ids = var.container_ids_in_scope == null ? var.agentgateway_container_ids : {
    for key, guest in var.agentgateway_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_ai_full_net_container_ids = var.container_ids_in_scope == null ? var.ai_full_net_container_ids : {
    for key, guest in var.ai_full_net_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_ai_github_container_ids = var.container_ids_in_scope == null ? var.ai_github_container_ids : {
    for key, guest in var.ai_github_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_ai_orchestration_container_ids = var.container_ids_in_scope == null ? var.ai_orchestration_container_ids : {
    for key, guest in var.ai_orchestration_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_ai_proxied_container_ids = var.container_ids_in_scope == null ? var.ai_proxied_container_ids : {
    for key, guest in var.ai_proxied_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_ai_terrakube_container_ids = var.container_ids_in_scope == null ? var.ai_terrakube_container_ids : {
    for key, guest in var.ai_terrakube_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_apt_cacher_ng_container_ids = var.container_ids_in_scope == null ? var.apt_cacher_ng_container_ids : {
    for key, guest in var.apt_cacher_ng_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_authelia_container_ids = var.container_ids_in_scope == null ? var.authelia_container_ids : {
    for key, guest in var.authelia_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_clickhouse_container_ids = var.container_ids_in_scope == null ? var.clickhouse_container_ids : {
    for key, guest in var.clickhouse_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_crawl4ai_container_ids = var.container_ids_in_scope == null ? var.crawl4ai_container_ids : {
    for key, guest in var.crawl4ai_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_cribl_stream_container_ids = var.container_ids_in_scope == null ? var.cribl_stream_container_ids : {
    for key, guest in var.cribl_stream_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_firecrawl_container_ids = var.container_ids_in_scope == null ? var.firecrawl_container_ids : {
    for key, guest in var.firecrawl_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_git_mirror_container_ids = var.container_ids_in_scope == null ? var.git_mirror_container_ids : {
    for key, guest in var.git_mirror_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_glance_container_ids = var.container_ids_in_scope == null ? var.glance_container_ids : {
    for key, guest in var.glance_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_grafana_container_ids = var.container_ids_in_scope == null ? var.grafana_container_ids : {
    for key, guest in var.grafana_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_herdr_client_container_ids = var.container_ids_in_scope == null ? var.herdr_client_container_ids : {
    for key, guest in var.herdr_client_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_herdr_container_ids = var.container_ids_in_scope == null ? var.herdr_container_ids : {
    for key, guest in var.herdr_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_hermes_agent_container_ids = var.container_ids_in_scope == null ? var.hermes_agent_container_ids : {
    for key, guest in var.hermes_agent_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_hermes_ui_container_ids = var.container_ids_in_scope == null ? var.hermes_ui_container_ids : {
    for key, guest in var.hermes_ui_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_hindsight_container_ids = var.container_ids_in_scope == null ? var.hindsight_container_ids : {
    for key, guest in var.hindsight_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_homarr_container_ids = var.container_ids_in_scope == null ? var.homarr_container_ids : {
    for key, guest in var.homarr_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_homeassistant_containers = var.container_ids_in_scope == null ? var.homeassistant_containers : {
    for key, guest in var.homeassistant_containers : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_homebox_container_ids = var.container_ids_in_scope == null ? var.homebox_container_ids : {
    for key, guest in var.homebox_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_immich_container_ids = var.container_ids_in_scope == null ? var.immich_container_ids : {
    for key, guest in var.immich_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_homepage_container_ids = var.container_ids_in_scope == null ? var.homepage_container_ids : {
    for key, guest in var.homepage_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_honeypot_container_ids = var.container_ids_in_scope == null ? var.honeypot_container_ids : {
    for key, guest in var.honeypot_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
  scoped_idrac_kvm_container_ids = var.container_ids_in_scope == null ? var.idrac_kvm_container_ids : {
    for key, guest in var.idrac_kvm_container_ids : key => guest
    if contains(var.container_ids_in_scope, tostring(try(guest.vm_id, guest)))
  }
}
