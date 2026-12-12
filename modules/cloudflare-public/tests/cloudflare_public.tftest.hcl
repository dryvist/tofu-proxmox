# The Cloudflare side is derived from the published rows alone: one DNS record
# per public name, one tunnel rule per row (path rules first), and one Access
# app per row whose policy follows the row's access flag. Nothing outside the
# table, reserved names included, gets an Access app. Mocked providers;
# command = apply so computed IDs resolve.

mock_provider "cloudflare" {
  mock_resource "cloudflare_zero_trust_tunnel_cloudflared" {
    defaults = { id = "tunnel-1" }
  }
  mock_resource "cloudflare_zero_trust_access_application" {
    defaults = { id = "app-1", aud = "aud-1" }
  }
  mock_data "cloudflare_zero_trust_access_identity_providers" {
    defaults = { result = [{ id = "idp-github", name = "GitHub", type = "github", config = null, read_only = false, saml_certificate_set = null, saml_certificate_set_id = null, scim_config = null }] }
  }
  mock_data "cloudflare_zero_trust_tunnel_cloudflared_token" {
    defaults = { token = "mock-token" }
  }
}

mock_provider "cloudflare" {
  alias = "dns"
}

mock_provider "vault" {
  mock_resource "vault_kv_secret_v2" {
    defaults = { path = "root-provider" }
  }
}

mock_provider "vault" {
  alias = "ingress"
  mock_resource "vault_kv_secret_v2" {
    defaults = { path = "ingress-provider" }
  }
}

variables {
  settings = {
    domain             = "example.com"
    origin_port        = 8480
    account_id         = "0123456789abcdef0123456789abcdef"
    zone_id            = "fedcba9876543210fedcba9876543210"
    team_name          = "example"
    github_org         = "example-org"
    reserved_hostnames = ["docs"]
  }
  connector_secret = { mount = "ingress-kv-mount", name = "cloudflare/tunnel-connector/rw" }
  routes = [
    { name = "vikunja", public_fqdn = "vikunja.example.com", access = true },
    { name = "mcp", public_fqdn = "mcp.example.com", access = true },
    { name = "mcp-hook", public_fqdn = "mcp.example.com", path_prefix = "/hook", access = false },
  ]
}

run "rows_drive_dns_tunnel_and_access" {
  command = apply

  assert {
    condition     = vault_kv_secret_v2.connector.path == "ingress-provider"
    error_message = "the connector secret must use the ingress Vault provider alias"
  }

  assert {
    condition     = toset(keys(cloudflare_dns_record.public)) == toset(["vikunja.example.com", "mcp.example.com"])
    error_message = "one DNS record per distinct public name"
  }

  assert {
    condition     = alltrue([for r in cloudflare_dns_record.public : r.content == "tunnel-1.cfargotunnel.com" && r.proxied])
    error_message = "every record is a proxied CNAME to the tunnel"
  }

  assert {
    condition = (
      cloudflare_zero_trust_tunnel_cloudflared_config.this.config.ingress[0].hostname == "mcp.example.com" &&
      cloudflare_zero_trust_tunnel_cloudflared_config.this.config.ingress[0].path == "^/hook" &&
      cloudflare_zero_trust_tunnel_cloudflared_config.this.config.ingress[0].origin_request == null
    )
    error_message = "a path rule comes before its host-wide rule, and an access = false row has no Access check at the connector"
  }

  assert {
    condition = alltrue([
      for rule in slice(cloudflare_zero_trust_tunnel_cloudflared_config.this.config.ingress, 1, 3) :
      rule.service == "http://127.0.0.1:8480" && rule.origin_request.access.required && one(rule.origin_request.access.aud_tag) == "aud-1"
    ])
    error_message = "access = true rows reach the loopback entrypoint and require their Access app's token"
  }

  assert {
    condition     = cloudflare_zero_trust_tunnel_cloudflared_config.this.config.ingress[3].service == "http_status:404"
    error_message = "the rule list ends in a 404 catch-all"
  }

  assert {
    condition     = toset(keys(cloudflare_zero_trust_access_application.row)) == toset(["vikunja.example.com", "mcp.example.com", "mcp.example.com/hook"])
    error_message = "one Access app per row and none beyond the table: no wildcard over reserved names"
  }

  assert {
    condition = (
      one(cloudflare_zero_trust_access_application.row["mcp.example.com/hook"].policies).id == cloudflare_zero_trust_access_policy.app_login.id &&
      cloudflare_zero_trust_access_application.row["mcp.example.com/hook"].oauth_configuration == null
    )
    error_message = "an access = false row's app bypasses Access for the app's own login"
  }

  assert {
    condition = alltrue([
      for k in ["vikunja.example.com", "mcp.example.com"] :
      one(cloudflare_zero_trust_access_application.row[k].policies).id == cloudflare_zero_trust_access_policy.org.id &&
      cloudflare_zero_trust_access_application.row[k].oauth_configuration.dynamic_client_registration.enabled
    ])
    error_message = "access = true rows require GitHub org sign-in and let MCP clients register themselves"
  }
}

# A host-wide row that opts out of Access must not unprotect a path row on the
# same host that kept it: the path row gets its own, more specific app, and
# the connector still checks its token.
run "path_row_keeps_access_under_an_opted_out_host" {
  command = apply

  variables {
    routes = [
      { name = "wiki", public_fqdn = "wiki.example.com", access = false },
      { name = "wiki-admin", public_fqdn = "wiki.example.com", path_prefix = "/admin", access = true },
    ]
  }

  assert {
    condition = (
      one(cloudflare_zero_trust_access_application.row["wiki.example.com/admin"].policies).id == cloudflare_zero_trust_access_policy.org.id &&
      one(cloudflare_zero_trust_access_application.row["wiki.example.com"].policies).id == cloudflare_zero_trust_access_policy.app_login.id
    )
    error_message = "the path row's app requires sign-in and the host-wide app bypasses"
  }

  assert {
    condition = (
      cloudflare_zero_trust_tunnel_cloudflared_config.this.config.ingress[0].path == "^/admin" &&
      cloudflare_zero_trust_tunnel_cloudflared_config.this.config.ingress[0].origin_request.access.required &&
      cloudflare_zero_trust_tunnel_cloudflared_config.this.config.ingress[1].origin_request == null
    )
    error_message = "the connector checks the token on the protected path and not on the opted-out host"
  }
}

# Access picks the most specific app, so the tunnel must match the longest
# prefix first or it would check a shorter path's audience against the
# longer path's token.
run "longer_path_rules_match_first" {
  command = apply

  variables {
    routes = [
      { name = "api", public_fqdn = "app.example.com", path_prefix = "/api", access = true },
      { name = "api-hook", public_fqdn = "app.example.com", path_prefix = "/api/hook", access = false },
      { name = "app", public_fqdn = "app.example.com", access = true },
    ]
  }

  assert {
    condition = (
      jsonencode([for rule in cloudflare_zero_trust_tunnel_cloudflared_config.this.config.ingress : rule.path]) ==
      jsonencode(["^/api/hook", "^/api", null, null])
    )
    error_message = "path rules are ordered longest prefix first, then the host-wide rule, then the 404"
  }
}

run "two_rows_on_one_host_and_path_fail" {
  command = plan

  variables {
    routes = [
      { name = "a", public_fqdn = "a.example.com", access = true },
      { name = "a-again", public_fqdn = "a.example.com", access = false },
    ]
  }

  expect_failures = [cloudflare_zero_trust_tunnel_cloudflared.this]
}

run "reserved_name_fails" {
  command = plan

  variables {
    routes = [{ name = "docs", public_fqdn = "docs.example.com", access = true }]
  }

  expect_failures = [cloudflare_zero_trust_tunnel_cloudflared.this]
}

run "missing_identity_provider_fails" {
  command = plan

  override_data {
    target = data.cloudflare_zero_trust_access_identity_providers.this
    values = { result = [] }
  }

  expect_failures = [cloudflare_zero_trust_access_policy.org]
}
