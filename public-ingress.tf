# Public ingress (Cloudflare Tunnel + Access), driven by deployment.json
# public_ingress. The published module builds the tunnel, ingress rules, and
# Access applications; this root keeps the separately scoped DNS and connector
# token write beside that call. When public_ingress is absent, nothing here
# plans and no Cloudflare credential is read.

locals {
  public_ingress = try(local.deployment.public_ingress, null)
}

# The ingress token (Cloudflare Tunnel and Access permissions) is read in the
# dedicated ingress namespace. The DNS token remains in the root namespace.
ephemeral "vault_kv_secret_v2" "cloudflare_ingress" {
  provider = vault.ingress
  for_each = (
    local.public_ingress == null
    ? {}
    : { ingress = local.cloudflare_token_mounts.ingress }
  )
  mount = each.value
  name  = var.openbao_cloudflare_api_path
}

ephemeral "vault_kv_secret_v2" "cloudflare_dns" {
  for_each = (
    local.public_ingress == null
    ? {}
    : { dns = local.cloudflare_token_mounts.dns }
  )
  mount = each.value
  name  = var.openbao_cloudflare_api_path
}

locals {
  cloudflare_token_mounts = {
    ingress = var.openbao_cloudflare_ingress_mount
    dns     = var.openbao_cloudflare_dns_mount
  }
  # Providers are configured even when no resource uses them, so each gets a
  # well-formed placeholder when public ingress is off; it makes no API call.
  cloudflare_tokens = {
    ingress = (
      local.public_ingress == null
      ? "0000000000000000000000000000000000000000"
      : ephemeral.vault_kv_secret_v2.cloudflare_ingress["ingress"].data.CLOUDFLARE_API_TOKEN
    )
    dns = (
      local.public_ingress == null
      ? "0000000000000000000000000000000000000000"
      : ephemeral.vault_kv_secret_v2.cloudflare_dns["dns"].data.CLOUDFLARE_API_TOKEN
    )
  }

  public_ingress_settings = local.public_ingress == null ? null : merge(
    local.public_ingress,
    module.homelab.ansible_inventory.public_ingress,
  )
  public_ingress_routes = local.public_ingress == null ? [] : module.homelab.public_routes
  public_ingress_route_groups = {
    for route in local.public_ingress_routes :
    "${route.public_fqdn}${route.path_prefix == null ? "" : route.path_prefix}" => route...
  }
  public_ingress_hostnames = local.public_ingress == null ? [] : sort(tolist(toset([
    for route in local.public_ingress_routes : route.public_fqdn
  ])))
  public_ingress_hostname_set = toset(local.public_ingress_hostnames)
  public_ingress_reserved_hostnames = local.public_ingress == null ? [] : [
    for label in coalesce(try(local.public_ingress_settings.reserved_hostnames, null), []) :
    "${label}.${local.public_ingress_settings.domain}"
  ]
  public_ingress_identity_provider_name = coalesce(
    try(local.public_ingress_settings.identity_provider_name, null),
    "GitHub",
  )
  public_ingress_oauth_redirect_uris = coalesce(
    try(local.public_ingress_settings.oauth_redirect_uris, null),
    ["https://claude.ai/api/mcp/auth_callback"],
  )
  public_ingress_identity_provider_ids = local.public_ingress == null ? [] : [
    for identity_provider in data.cloudflare_zero_trust_access_identity_providers.public_ingress[0].result :
    identity_provider.id
    if identity_provider.name == local.public_ingress_identity_provider_name
  ]

  # Stable keys identify each host and optional path. Group duplicates so the
  # caller's hostname/path guard reports them before the module input fails.
  public_ingress_services = {
    for route_key, grouped_routes in local.public_ingress_route_groups : route_key => {
      hostname                        = grouped_routes[0].public_fqdn
      origin_service                  = "http://127.0.0.1:${local.public_ingress_settings.origin_port}"
      path                            = grouped_routes[0].path_prefix
      access_application_include_path = grouped_routes[0].path_prefix != null
      access_on_ingress = grouped_routes[0].access ? {
        team_name = local.public_ingress_settings.team_name
      } : null
      access_application = {
        name                      = "Homelab ${grouped_routes[0].name}${grouped_routes[0].access ? "" : " (app login only)"}"
        session_duration          = grouped_routes[0].access ? "24h" : null
        auto_redirect_to_identity = grouped_routes[0].access ? true : null
        allowed_idps              = grouped_routes[0].access ? local.public_ingress_identity_provider_ids : null
        app_launcher_visible      = false
      }
      oauth_configuration = grouped_routes[0].access ? {
        enabled = true
        dynamic_client_registration = {
          enabled      = true
          allowed_uris = local.public_ingress_oauth_redirect_uris
        }
      } : null
      policies = {
        (grouped_routes[0].access ? "org" : "app_login") = {
          name     = grouped_routes[0].access ? "${local.public_ingress_settings.github_org}-org-members" : "homelab-app-login-only"
          decision = grouped_routes[0].access ? "allow" : "bypass"
          include = {
            everyone = !grouped_routes[0].access
            github_organizations = grouped_routes[0].access ? [{
              name                 = local.public_ingress_settings.github_org
              identity_provider_id = try(one(local.public_ingress_identity_provider_ids), "")
            }] : []
          }
        }
      }
    }
  }
}

provider "cloudflare" {
  api_token = local.cloudflare_tokens.ingress
}

provider "cloudflare" {
  alias     = "dns"
  api_token = local.cloudflare_tokens.dns
}

data "cloudflare_zero_trust_access_identity_providers" "public_ingress" {
  count      = local.public_ingress == null ? 0 : 1
  account_id = local.public_ingress_settings.account_id

  lifecycle {
    postcondition {
      condition = length([
        for identity_provider in self.result : identity_provider.id
        if identity_provider.name == local.public_ingress_identity_provider_name
      ]) == 1
      error_message = "Exactly one Access identity provider must be named ${local.public_ingress_identity_provider_name}; found ${length([
        for identity_provider in self.result : identity_provider.id
        if identity_provider.name == local.public_ingress_identity_provider_name
      ])}."
    }
  }
}

module "public_ingress" {
  count  = local.public_ingress == null ? 0 : 1
  source = "git::https://github.com/jpe-opentofu/terraform-cloudflare-tunnel-access.git?ref=v0"
  providers = {
    cloudflare = cloudflare
  }

  account_id         = local.public_ingress_settings.account_id
  zone_id            = local.public_ingress_settings.zone_id
  tunnel_name        = "homelab-public-ingress"
  create_dns_records = false
  services           = local.public_ingress_services
}

# The module returns names keyed by service. Keep the root output as a sorted,
# distinct hostname list, matching one public DNS name per host and path set.
output "public_ingress_hostnames" {
  description = "Names published on the public domain through the tunnel. Empty when public ingress is off."
  value       = local.public_ingress_hostnames

  precondition {
    condition = local.public_ingress == null || length(setintersection(
      toset(local.public_ingress_hostnames),
      toset(local.public_ingress_reserved_hostnames),
    )) == 0
    error_message = local.public_ingress == null ? "No public ingress hostnames are being published." : "These public names are managed elsewhere (settings.reserved_hostnames); give the route another hostname or set public = false: ${join(", ", setintersection(toset(local.public_ingress_hostnames), toset(local.public_ingress_reserved_hostnames)))}."
  }

  precondition {
    condition = local.public_ingress == null || alltrue([
      for hostname in local.public_ingress_hostnames : endswith(hostname, ".${local.public_ingress_settings.domain}")
    ])
    error_message = local.public_ingress == null ? "No public ingress hostnames are being published." : "Every public name must sit under ${local.public_ingress_settings.domain}."
  }

  precondition {
    condition = local.public_ingress == null || alltrue([
      for grouped_routes in values(local.public_ingress_route_groups) : length(grouped_routes) == 1
    ])
    error_message = local.public_ingress == null ? "No public ingress hostnames are being published." : "Two rows publish the same host and path; give one of them another hostname or path: ${join(", ", [for route_key, grouped_routes in local.public_ingress_route_groups : route_key if length(grouped_routes) > 1])}."
  }

}

# DNS stays under the DNS-only token. One proxied CNAME is written per distinct
# public hostname, targeting the tunnel created by the published module.
resource "cloudflare_dns_record" "public_ingress" {
  provider = cloudflare.dns
  for_each = local.public_ingress_hostname_set

  zone_id = local.public_ingress_settings.zone_id
  name    = each.key
  type    = "CNAME"
  content = module.public_ingress[0].dns_record_target
  proxied = true
  ttl     = 1
  comment = "Homelab public ingress (tofu-proxmox)"
}

# Keep the tunnel ID as a replacement trigger because the connector token is
# write-only in OpenBao and must be written again when Cloudflare replaces it.
resource "terraform_data" "public_ingress_tunnel" {
  count = local.public_ingress == null ? 0 : 1
  input = module.public_ingress[0].tunnel_id
}

# The connector token is written, never read back (disable_read). Its provider
# alias is the ingress namespace, separate from DNS credentials.
resource "vault_kv_secret_v2" "connector" {
  provider = vault.ingress
  count    = local.public_ingress == null ? 0 : 1

  mount                = var.openbao_cloudflare_ingress_mount
  name                 = var.openbao_cloudflare_connector_path
  disable_read         = true
  data_json_wo         = jsonencode({ TUNNEL_TOKEN = module.public_ingress[0].tunnel_token })
  data_json_wo_version = 1

  lifecycle {
    replace_triggered_by = [terraform_data.public_ingress_tunnel]
  }
}
