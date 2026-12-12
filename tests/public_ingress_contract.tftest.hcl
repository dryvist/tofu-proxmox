mock_provider "aws" {}
mock_provider "cloudflare" {}
mock_provider "cloudflare" {
  alias = "dns"

  mock_resource "cloudflare_dns_record" {
    defaults = { id = "dns-record-1" }
  }
}
mock_provider "vault" {
  mock_resource "vault_kv_secret_v2" {
    defaults = {
      data = { CLOUDFLARE_API_TOKEN = "mock-cloudflare-token" }
      path = "root-provider"
    }
  }
}
mock_provider "vault" {
  alias = "ingress"

  mock_resource "vault_kv_secret_v2" {
    defaults = {
      data = { CLOUDFLARE_API_TOKEN = "mock-cloudflare-token" }
      path = "ingress-provider"
    }
  }
}

run "public_ingress_off_keeps_module_count_zero" {
  command = plan

  variables {
    deployment_file = "tests/fixtures/deployment.json.example"
  }

  plan_options {
    target = [data.aws_s3_object.deployment, output.deployment_validated, output.public_ingress_hostnames]
  }

  assert {
    condition     = length(module.public_ingress) == 0
    error_message = "Without public_ingress, the published module has no instance."
  }
}

run "public_routes_keep_their_access_and_path_settings" {
  command = plan

  variables {
    deployment_file           = "tests/fixtures/deployment-public-ingress.json.example"
    openbao_ingress_namespace = "fixture-ingress"
  }

  plan_options {
    target = [
      data.aws_s3_object.deployment,
      data.cloudflare_zero_trust_access_identity_providers.public_ingress[0],
      module.homelab,
      output.deployment_validated,
      output.public_ingress_hostnames,
    ]
  }

  override_module {
    target = module.homelab
    outputs = {
      public_routes = [
        { name = "protected", public_fqdn = "protected.pub.example", path_prefix = null, access = true },
        { name = "protected-admin", public_fqdn = "protected.pub.example", path_prefix = "/admin", access = false },
        { name = "open", public_fqdn = "open.pub.example", path_prefix = null, access = false },
        { name = "open-admin", public_fqdn = "open.pub.example", path_prefix = "/admin", access = true },
      ]
      ansible_inventory = {
        public_ingress = { domain = "pub.example", origin_port = 8480 }
      }
    }
  }

  override_data {
    target = data.cloudflare_zero_trust_access_identity_providers.public_ingress[0]
    values = {
      result = [{
        id                      = "idp-github"
        name                    = "GitHub"
        type                    = "github"
        config                  = null
        read_only               = false
        saml_certificate_set    = null
        saml_certificate_set_id = null
        scim_config             = null
      }]
    }
  }

  assert {
    condition = (
      length(local.public_ingress_hostnames) == 2 &&
      contains(local.public_ingress_hostnames, "open.pub.example") &&
      contains(local.public_ingress_hostnames, "protected.pub.example")
    )
    error_message = "The root exposes a sorted, distinct hostname list."
  }

  assert {
    condition = (
      length(local.public_ingress_services) == 4 &&
      local.public_ingress_services["protected.pub.example"].origin_service == "http://127.0.0.1:8480" &&
      local.public_ingress_services["protected.pub.example/admin"].path == "/admin" &&
      local.public_ingress_services["protected.pub.example/admin"].access_application_include_path
    )
    error_message = "Each public route keeps its host/path key and loopback Traefik origin."
  }

  assert {
    condition = (
      local.public_ingress_services["protected.pub.example"].access_on_ingress.team_name == "example" &&
      length(local.public_ingress_services["protected.pub.example"].access_application.allowed_idps) == 1 &&
      local.public_ingress_services["protected.pub.example"].access_application.allowed_idps[0] == "idp-github" &&
      local.public_ingress_services["protected.pub.example"].access_application.session_duration == "24h" &&
      local.public_ingress_services["protected.pub.example"].oauth_configuration.dynamic_client_registration.allowed_uris[0] == "https://claude.ai/api/mcp/auth_callback" &&
      local.public_ingress_services["protected.pub.example"].policies.org.include.github_organizations[0].name == "example-org" &&
      local.public_ingress_services["protected.pub.example"].policies.org.include.github_organizations[0].identity_provider_id == "idp-github"
    )
    error_message = "Protected routes keep GitHub organization access, ingress audience enforcement, session settings and OAuth registration."
  }

  assert {
    condition = (
      local.public_ingress_services["protected.pub.example/admin"].access_on_ingress == null &&
      local.public_ingress_services["protected.pub.example/admin"].oauth_configuration == null &&
      local.public_ingress_services["protected.pub.example/admin"].policies.app_login.decision == "bypass" &&
      local.public_ingress_services["protected.pub.example/admin"].policies.app_login.include.everyone
    )
    error_message = "App-login routes bypass Access at the path-specific app and do not require an Access token at the tunnel."
  }

  assert {
    condition = (
      local.public_ingress_services["open.pub.example"].access_on_ingress == null &&
      local.public_ingress_services["open.pub.example"].policies.app_login.decision == "bypass" &&
      local.public_ingress_services["open.pub.example/admin"].access_on_ingress.team_name == "example" &&
      local.public_ingress_services["open.pub.example/admin"].policies.org.include.github_organizations[0].identity_provider_id == "idp-github"
    )
    error_message = "Host-wide bypass and protected path routes keep independent Access outcomes."
  }
}

run "reserved_public_hostname_fails_at_the_root" {
  command = plan

  variables {
    deployment_file           = "tests/fixtures/deployment-public-ingress.json.example"
    openbao_ingress_namespace = "fixture-ingress"
  }

  plan_options {
    target = [
      data.aws_s3_object.deployment,
      data.cloudflare_zero_trust_access_identity_providers.public_ingress[0],
      module.homelab,
      output.deployment_validated,
      output.public_ingress_hostnames,
    ]
  }

  override_module {
    target = module.homelab
    outputs = {
      public_routes     = [{ name = "docs", public_fqdn = "docs.pub.example", path_prefix = null, access = true }]
      ansible_inventory = { public_ingress = { domain = "pub.example", origin_port = 8480 } }
    }
  }

  override_data {
    target = data.cloudflare_zero_trust_access_identity_providers.public_ingress[0]
    values = {
      result = [{
        id                      = "idp-github"
        name                    = "GitHub"
        type                    = "github"
        config                  = null
        read_only               = false
        saml_certificate_set    = null
        saml_certificate_set_id = null
        scim_config             = null
      }]
    }
  }

  expect_failures = [output.public_ingress_hostnames]
}

run "hostname_outside_public_domain_fails_at_the_root" {
  command = plan

  variables {
    deployment_file           = "tests/fixtures/deployment-public-ingress.json.example"
    openbao_ingress_namespace = "fixture-ingress"
  }

  plan_options {
    target = [
      data.aws_s3_object.deployment,
      data.cloudflare_zero_trust_access_identity_providers.public_ingress[0],
      module.homelab,
      output.deployment_validated,
      output.public_ingress_hostnames,
    ]
  }

  override_module {
    target = module.homelab
    outputs = {
      public_routes     = [{ name = "other", public_fqdn = "other.example.net", path_prefix = null, access = true }]
      ansible_inventory = { public_ingress = { domain = "pub.example", origin_port = 8480 } }
    }
  }

  override_data {
    target = data.cloudflare_zero_trust_access_identity_providers.public_ingress[0]
    values = {
      result = [{
        id                      = "idp-github"
        name                    = "GitHub"
        type                    = "github"
        config                  = null
        read_only               = false
        saml_certificate_set    = null
        saml_certificate_set_id = null
        scim_config             = null
      }]
    }
  }

  expect_failures = [output.public_ingress_hostnames]
}

run "duplicate_hostname_path_fails_at_the_root" {
  command = plan

  variables {
    deployment_file           = "tests/fixtures/deployment-public-ingress.json.example"
    openbao_ingress_namespace = "fixture-ingress"
  }

  plan_options {
    target = [
      data.aws_s3_object.deployment,
      data.cloudflare_zero_trust_access_identity_providers.public_ingress[0],
      module.homelab,
      output.deployment_validated,
      output.public_ingress_hostnames,
    ]
  }

  override_module {
    target = module.homelab
    outputs = {
      public_routes = [
        { name = "same", public_fqdn = "same.pub.example", path_prefix = "/api", access = true },
        { name = "same-again", public_fqdn = "same.pub.example", path_prefix = "/api", access = false },
      ]
      ansible_inventory = { public_ingress = { domain = "pub.example", origin_port = 8480 } }
    }
  }

  override_data {
    target = data.cloudflare_zero_trust_access_identity_providers.public_ingress[0]
    values = {
      result = [{
        id                      = "idp-github"
        name                    = "GitHub"
        type                    = "github"
        config                  = null
        read_only               = false
        saml_certificate_set    = null
        saml_certificate_set_id = null
        scim_config             = null
      }]
    }
  }

  expect_failures = [output.public_ingress_hostnames]
}

run "identity_provider_must_match_exactly_once" {
  command = plan

  variables {
    deployment_file           = "tests/fixtures/deployment-public-ingress.json.example"
    openbao_ingress_namespace = "fixture-ingress"
  }

  plan_options {
    target = [
      data.aws_s3_object.deployment,
      data.cloudflare_zero_trust_access_identity_providers.public_ingress[0],
      module.homelab,
      output.deployment_validated,
      output.public_ingress_hostnames,
    ]
  }

  override_module {
    target = module.homelab
    outputs = {
      public_routes     = [{ name = "app", public_fqdn = "app.pub.example", path_prefix = null, access = true }]
      ansible_inventory = { public_ingress = { domain = "pub.example", origin_port = 8480 } }
    }
  }

  override_data {
    target = data.cloudflare_zero_trust_access_identity_providers.public_ingress[0]
    values = { result = [] }
  }

  expect_failures = [data.cloudflare_zero_trust_access_identity_providers.public_ingress[0]]
}

run "root_keeps_dns_and_connector_writes" {
  command = plan

  variables {
    deployment_file           = "tests/fixtures/deployment-public-ingress.json.example"
    openbao_ingress_namespace = "fixture-ingress"
  }

  plan_options {
    target = [
      data.aws_s3_object.deployment,
      data.cloudflare_zero_trust_access_identity_providers.public_ingress[0],
      module.homelab,
      module.public_ingress,
      cloudflare_dns_record.public_ingress,
      terraform_data.public_ingress_tunnel,
      vault_kv_secret_v2.connector,
      output.deployment_validated,
    ]
  }

  override_module {
    target = module.homelab
    outputs = {
      public_routes = [
        { name = "app", public_fqdn = "app.pub.example", path_prefix = null, access = true },
        { name = "api", public_fqdn = "app.pub.example", path_prefix = "/api", access = false },
      ]
      ansible_inventory = { public_ingress = { domain = "pub.example", origin_port = 8480 } }
    }
  }

  override_module {
    target = module.public_ingress
    outputs = {
      tunnel_id         = "tunnel-1"
      tunnel_token      = "mock-tunnel-token"
      hostnames         = { "app.pub.example" = "app.pub.example" }
      dns_record_target = "tunnel-1.cfargotunnel.com"
      access_application_ids = {
        "app.pub.example"     = "app-1"
        "app.pub.example/api" = "app-2"
      }
    }
  }

  override_data {
    target = data.cloudflare_zero_trust_access_identity_providers.public_ingress[0]
    values = {
      result = [{
        id                      = "idp-github"
        name                    = "GitHub"
        type                    = "github"
        config                  = null
        read_only               = false
        saml_certificate_set    = null
        saml_certificate_set_id = null
        scim_config             = null
      }]
    }
  }

  assert {
    condition = (
      length(cloudflare_dns_record.public_ingress) == 1 &&
      cloudflare_dns_record.public_ingress["app.pub.example"].name == "app.pub.example" &&
      cloudflare_dns_record.public_ingress["app.pub.example"].zone_id == "fedcba9876543210fedcba9876543210" &&
      cloudflare_dns_record.public_ingress["app.pub.example"].content == "tunnel-1.cfargotunnel.com" &&
      cloudflare_dns_record.public_ingress["app.pub.example"].type == "CNAME" &&
      cloudflare_dns_record.public_ingress["app.pub.example"].proxied &&
      cloudflare_dns_record.public_ingress["app.pub.example"].ttl == 1
    )
    error_message = "The root writes one proxied CNAME per distinct host to the published tunnel target."
  }

  assert {
    condition = (
      terraform_data.public_ingress_tunnel[0].input == "tunnel-1" &&
      vault_kv_secret_v2.connector[0].path == "ingress-provider" &&
      vault_kv_secret_v2.connector[0].mount == "ext-critical-ingress" &&
      vault_kv_secret_v2.connector[0].name == "cloudflare/tunnel-connector/rw" &&
      vault_kv_secret_v2.connector[0].disable_read &&
      vault_kv_secret_v2.connector[0].data_json_wo_version == 1
    )
    error_message = "The root writes the tunnel token through the ingress provider with write-only state and tunnel replacement tracking."
  }
}
