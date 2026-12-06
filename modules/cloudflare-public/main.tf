# Public ingress through one Cloudflare Tunnel, derived from the ingress table.
#
#   DNS     one proxied CNAME per public hostname -> the tunnel
#   Access  one wildcard app over the whole domain (GitHub org sign-in, OAuth
#           dynamic client registration for MCP clients), plus a bypass app
#           for each row that set access = false
#   Tunnel  remotely managed config: one rule per row, all to the loopback
#           Traefik entrypoint on the ingress hosts, which routes by Host
#
# Nothing here is per service. A row's public/access keys decide it, in
# modules/proxmox-stack/ingress-public.tf.

locals {
  hostnames = toset([for r in var.routes : r.public_fqdn])

  # Rules are matched in order: a host's path rules come before its
  # host-wide rule. Paths are prefixes, as in Traefik's PathPrefix.
  tunnel_rules = concat(
    [for r in var.routes : r if r.path_prefix != null],
    [for r in var.routes : r if r.path_prefix == null],
  )

  # Access matches the most specific app, so these win over the wildcard.
  bypass = {
    for r in var.routes : "${r.public_fqdn}${coalesce(r.path_prefix, "")}" => r.name
    if !r.access
  }

  reserved = [for label in var.settings.reserved_hostnames : "${label}.${var.settings.domain}"]

  idp_ids = [
    for p in data.cloudflare_zero_trust_access_identity_providers.this.result : p.id
    if p.name == var.settings.identity_provider_name
  ]
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "this" {
  account_id = var.settings.account_id
  name       = "homelab-public-ingress"
  config_src = "cloudflare"

  lifecycle {
    precondition {
      condition     = length(setintersection(local.hostnames, local.reserved)) == 0
      error_message = "These public names are managed elsewhere (settings.reserved_hostnames); give the route another hostname or set public = false: ${join(", ", setintersection(local.hostnames, local.reserved))}."
    }
    precondition {
      condition     = alltrue([for h in local.hostnames : endswith(h, ".${var.settings.domain}")])
      error_message = "Every public name must sit under ${var.settings.domain}."
    }
  }
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "this" {
  account_id = var.settings.account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.this.id

  config = {
    ingress = concat(
      [for r in local.tunnel_rules : {
        hostname = r.public_fqdn
        path     = r.path_prefix == null ? null : "^${r.path_prefix}"
        service  = "http://127.0.0.1:${var.settings.origin_port}"
        # The connector also checks the Access token, so a request that
        # reached the tunnel any other way is refused.
        origin_request = r.access ? {
          access = {
            required  = true
            team_name = var.settings.team_name
            aud_tag   = [cloudflare_zero_trust_access_application.public.aud]
          }
        } : null
      }],
      [{ service = "http_status:404" }],
    )
  }
}

resource "cloudflare_dns_record" "public" {
  for_each = local.hostnames

  zone_id = var.settings.zone_id
  name    = each.key
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.this.id}.cfargotunnel.com"
  proxied = true
  ttl     = 1
  comment = "Homelab public ingress (tofu-proxmox)"
}

data "cloudflare_zero_trust_access_identity_providers" "this" {
  account_id = var.settings.account_id
}

resource "cloudflare_zero_trust_access_application" "public" {
  account_id                = var.settings.account_id
  name                      = "Homelab (*.${var.settings.domain})"
  type                      = "self_hosted"
  domain                    = "*.${var.settings.domain}"
  session_duration          = "24h"
  app_launcher_visible      = false
  auto_redirect_to_identity = true
  allowed_idps              = local.idp_ids

  policies = [{
    name       = "${var.settings.github_org}-org-members"
    decision   = "allow"
    precedence = 1
    include = [{
      github_organization = {
        identity_provider_id = one(local.idp_ids)
        name                 = var.settings.github_org
      }
    }]
  }]

  oauth_configuration = {
    enabled = true
    dynamic_client_registration = {
      enabled      = true
      allowed_uris = var.settings.oauth_redirect_uris
    }
  }

  lifecycle {
    precondition {
      condition     = length(local.idp_ids) == 1
      error_message = "Exactly one Access identity provider must be named ${var.settings.identity_provider_name}; found ${length(local.idp_ids)}."
    }
  }
}

resource "cloudflare_zero_trust_access_application" "bypass" {
  for_each = local.bypass

  account_id           = var.settings.account_id
  name                 = "Homelab ${each.value} (app login only)"
  type                 = "self_hosted"
  domain               = each.key
  app_launcher_visible = false

  policies = [{
    name       = "everyone"
    decision   = "bypass"
    precedence = 1
    include    = [{ everyone = {} }]
  }]
}

# The connector token is the only secret the ingress hosts need. It is
# written, never read back (disable_read), so the writer's grant is
# create/update only and the value is not refreshed into state from OpenBao.
data "cloudflare_zero_trust_tunnel_cloudflared_token" "this" {
  account_id = var.settings.account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.this.id
}

resource "vault_kv_secret_v2" "connector" {
  mount                = var.connector_secret.mount
  name                 = var.connector_secret.name
  disable_read         = true
  data_json_wo         = jsonencode({ TUNNEL_TOKEN = data.cloudflare_zero_trust_tunnel_cloudflared_token.this.token })
  data_json_wo_version = 1

  lifecycle {
    replace_triggered_by = [cloudflare_zero_trust_tunnel_cloudflared.this.id]
  }
}
