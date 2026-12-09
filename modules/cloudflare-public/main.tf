# Public ingress through one Cloudflare Tunnel, derived from the ingress table.
#
#   DNS     one proxied CNAME per public hostname -> the tunnel
#   Access  one app per row, named by the row's host and path, so nothing
#           outside the table (reserved names included) is covered. A row's
#           access flag picks one of two shared policies: GitHub org sign-in
#           (with OAuth dynamic client registration for MCP clients), or
#           bypass for rows whose app has its own login. Access matches the
#           most specific app, so a path row overrides its host-wide row in
#           either direction.
#   Tunnel  remotely managed config: one rule per row, all to the loopback
#           Traefik entrypoint on the ingress hosts, which routes by Host
#
# Nothing here is per service. A row's public/access keys decide it, in
# modules/proxmox-stack/ingress-public.tf.

locals {
  # A row's key is what it covers: host plus optional path prefix. The tunnel
  # rule and the Access app for a row share it.
  rows      = [for r in var.routes : merge(r, { key = "${r.public_fqdn}${r.path_prefix == null ? "" : r.path_prefix}" })]
  hostnames = toset([for r in local.rows : r.public_fqdn])

  # Rules are matched in order, and Access picks the most specific app, so
  # the tunnel must too: longest path prefix first, host-wide rules last.
  # Otherwise /a would catch /a/b and check /a's audience against a token
  # Access issued for /a/b. Paths are prefixes, as in Traefik's PathPrefix.
  path_order = sort([
    for r in local.rows : format("%04d|%s", 9999 - length(r.path_prefix), r.key)
    if r.path_prefix != null
  ])
  tunnel_rules = concat(
    [for o in local.path_order : local.apps[split("|", o)[1]]],
    [for r in local.rows : r if r.path_prefix == null],
  )

  # One Access app per row. Grouped first so two rows on one key fail the
  # tunnel's precondition instead of a duplicate-key error.
  rows_by_key = { for r in local.rows : r.key => r... }
  apps        = { for k, rs in local.rows_by_key : k => rs[0] }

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
    precondition {
      condition     = alltrue([for rs in values(local.rows_by_key) : length(rs) == 1])
      error_message = "Two rows publish the same host and path; give one of them another hostname or path: ${join(", ", [for k, rs in local.rows_by_key : k if length(rs) > 1])}."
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
            aud_tag   = [cloudflare_zero_trust_access_application.row[r.key].aud]
          }
        } : null
      }],
      [{ service = "http_status:404" }],
    )
  }
}

resource "cloudflare_dns_record" "public" {
  provider = cloudflare.dns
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

resource "cloudflare_zero_trust_access_policy" "org" {
  account_id = var.settings.account_id
  name       = "${var.settings.github_org}-org-members"
  decision   = "allow"
  include = [{
    github_organization = {
      identity_provider_id = one(local.idp_ids)
      name                 = var.settings.github_org
    }
  }]

  lifecycle {
    precondition {
      condition     = length(local.idp_ids) == 1
      error_message = "Exactly one Access identity provider must be named ${var.settings.identity_provider_name}; found ${length(local.idp_ids)}."
    }
  }
}

resource "cloudflare_zero_trust_access_policy" "app_login" {
  account_id = var.settings.account_id
  name       = "homelab-app-login-only"
  decision   = "bypass"
  include    = [{ everyone = {} }]
}

resource "cloudflare_zero_trust_access_application" "row" {
  for_each = local.apps

  account_id           = var.settings.account_id
  name                 = "Homelab ${each.value.name}${each.value.access ? "" : " (app login only)"}"
  type                 = "self_hosted"
  domain               = each.key
  app_launcher_visible = false

  policies = [{
    id         = each.value.access ? cloudflare_zero_trust_access_policy.org.id : cloudflare_zero_trust_access_policy.app_login.id
    precedence = 1
  }]

  session_duration          = each.value.access ? "24h" : null
  auto_redirect_to_identity = each.value.access ? true : null
  allowed_idps              = each.value.access ? local.idp_ids : null

  oauth_configuration = each.value.access ? {
    enabled = true
    dynamic_client_registration = {
      enabled      = true
      allowed_uris = var.settings.oauth_redirect_uris
    }
  } : null
}

# The connector token is the only secret the ingress hosts need. It is
# written, never read back (disable_read), so the writer's grant is
# create/update only and the value is not refreshed into state from OpenBao.
data "cloudflare_zero_trust_tunnel_cloudflared_token" "this" {
  account_id = var.settings.account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.this.id
}

resource "vault_kv_secret_v2" "connector" {
  provider             = vault.ingress
  mount                = var.connector_secret.mount
  name                 = var.connector_secret.name
  disable_read         = true
  data_json_wo         = jsonencode({ TUNNEL_TOKEN = data.cloudflare_zero_trust_tunnel_cloudflared_token.this.token })
  data_json_wo_version = 1

  lifecycle {
    replace_triggered_by = [cloudflare_zero_trust_tunnel_cloudflared.this.id]
  }
}
