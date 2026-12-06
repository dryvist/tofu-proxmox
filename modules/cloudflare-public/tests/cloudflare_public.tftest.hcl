# The Cloudflare side is derived from the published rows alone: one DNS record
# per public name, one tunnel rule per row (path rules first), the wildcard
# Access app over everything and a bypass app only where a row set
# access = false. Mocked providers; command = apply so computed IDs resolve.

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

mock_provider "vault" {}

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
  connector_secret = { mount = "ext-critical", name = "cloudflare/tunnel-connector/rw" }
  routes = [
    { name = "vikunja", public_fqdn = "vikunja.example.com", access = true },
    { name = "mcp", public_fqdn = "mcp.example.com", access = true },
    { name = "mcp-hook", public_fqdn = "mcp.example.com", path_prefix = "/hook", access = false },
  ]
}

run "rows_drive_dns_tunnel_and_access" {
  command = apply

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
    error_message = "access = true rows reach the loopback entrypoint and require the wildcard app's Access token"
  }

  assert {
    condition     = cloudflare_zero_trust_tunnel_cloudflared_config.this.config.ingress[3].service == "http_status:404"
    error_message = "the rule list ends in a 404 catch-all"
  }

  assert {
    condition     = toset(keys(cloudflare_zero_trust_access_application.bypass)) == toset(["mcp.example.com/hook"])
    error_message = "only the access = false row gets a bypass app"
  }

  assert {
    condition = (
      cloudflare_zero_trust_access_application.public.domain == "*.example.com" &&
      cloudflare_zero_trust_access_application.public.oauth_configuration.dynamic_client_registration.enabled
    )
    error_message = "the wildcard app covers the whole domain and lets MCP clients register themselves"
  }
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

  expect_failures = [cloudflare_zero_trust_access_application.public]
}
