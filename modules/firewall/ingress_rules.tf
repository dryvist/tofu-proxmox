# Ingress (Traefik HA) containers — the reverse-proxy instances behind the
# keepalived VRRP virtual IP (see ingress.tf `ingress_vip` / the keepalived role).
#
# Enforcement is switched on per guest in local.ingress_fw_enabled_guests. The
# rules below are always declared, so they can be read in a plan before a guest
# is added to that list.
#
# ponytail: 80/443 (entrypoints) and 8082 (metrics) are inlined rather than
# promoted to pipeline_constants; add a constant only if a second consumer
# needs them.

resource "proxmox_virtual_environment_firewall_options" "ingress_container" {
  for_each = local.scoped_ingress_container_ids

  node_name     = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id  = each.value
  enabled       = contains(local.ingress_fw_enabled_guests, each.key)
  input_policy  = local.firewall_defaults.input_policy
  output_policy = local.firewall_defaults.output_policy
  log_level_in  = local.firewall_defaults.log_level_in
  log_level_out = local.firewall_defaults.log_level_out

  depends_on = [proxmox_virtual_environment_cluster_firewall.main]
}

resource "proxmox_virtual_environment_firewall_rules" "ingress_container" {
  for_each = local.scoped_ingress_container_ids

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.internal_access[0].name, "internal-access")
    comment        = "Internal access (SSH, ICMP)"
  }

  # HTTPS + HTTP reverse-proxy entrypoints from internal (Traefik terminates TLS
  # and redirects :80 -> :443).
  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "443"
    source  = local.internal_src
    comment = "Ingress HTTPS (Traefik) from internal"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "80"
    source  = local.internal_src
    comment = "Ingress HTTP->HTTPS redirect (Traefik) from internal"
  }

  # Traefik's own metrics, read by the Prometheus scraper only.
  dynamic "rule" {
    for_each = var.prometheus_scraper_trusted_src == "" ? [] : [var.prometheus_scraper_trusted_src]
    content {
      type    = "in"
      action  = "ACCEPT"
      proto   = "tcp"
      dport   = "8082"
      source  = rule.value
      comment = "Traefik metrics from the Prometheus scraper"
    }
  }

  # keepalived unicast VRRP (IP protocol 112) between the ingress instances.
  # Every instance sends and receives adverts, so both directions are needed: an
  # instance that hears no adverts claims the virtual IP as well. outbound-internal
  # covers TCP, UDP and ICMP only.
  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "vrrp"
    source  = local.internal_src
    comment = "keepalived VRRP (proto 112) from the other ingress instances"
  }

  rule {
    type    = "out"
    action  = "ACCEPT"
    proto   = "vrrp"
    dest    = local.internal_src
    comment = "keepalived VRRP (proto 112) to the other ingress instances"
  }

  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_internal[0].name, "outbound-internal")
    comment        = "Outbound to internal only"
  }

  # Traefik fetches + renews its ACME cert via the Route53 DNS-01 solver, so it
  # needs outbound HTTPS to the ACME CA + AWS Route53 API (CDN-fronted, no stable
  # dest CIDR — reuses the same open-443 group as the Cribl license telemetry).
  rule {
    security_group = try(proxmox_virtual_environment_cluster_firewall_security_group.outbound_https[0].name, "outbound-https")
    comment        = "Outbound HTTPS (ACME DNS-01: Let's Encrypt + Route53 API)"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.ingress_container]
}
