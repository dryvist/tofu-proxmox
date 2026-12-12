# Root contract for public ingress: what the root still owns after the
# Cloudflare side moved into modules/cloudflare-public. The root keeps the
# wiring that publishes rows (module.homelab.public_routes into
# module.public_ingress), the credential reads that feed it, and the sorted
# hostname list relayed out; the row guards (reserved names, host and path
# domains, duplicate rows) and the Cloudflare writes live in the module and
# are covered in modules/cloudflare-public/tests. Mocked providers; command =
# plan.

# The runs plan the whole root graph without plan_options.target, so every
# assert below — the gated credential reads, the module call, the relayed
# output — is part of the plan. The imports.tf import blocks stay inert on the
# fixtures (no adopt keys and no traefik node_service entries). The settings
# the root feeds the module are asserted from the fixture, and the module's own
# preconditions prove the row guards fire.

mock_provider "aws" {}

mock_provider "vault" {}

mock_provider "vault" {
  alias = "ingress"
}

mock_provider "proxmox" {}

# The module reads a Cloudflare identity provider (the Access app audience tag)
# and the tunnel connector token. Mocked exactly as the module's own suite
# mocks them: the row guards and the Cloudflare writes are exercised there.
mock_provider "cloudflare" {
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

run "public_ingress_off_keeps_module_count_zero" {
  command = plan

  variables {
    deployment_file = "tests/fixtures/deployment.json.example"
  }

  # No plan_options.target here: the run must plan the whole root graph, so
  # the asserts on the gated ephemeral reads, the module call and the relayed
  # output below are all part of the plan. The imports.tf import blocks are
  # inert because the fixture declares no adopt keys and no traefik
  # node_service entries; with public ingress off, no Cloudflare object is
  # planned, so the provider configuration needs no API call.
  assert {
    condition     = length(ephemeral.vault_kv_secret_v2.cloudflare_ingress) == 0
    error_message = "Without public_ingress, the root must not read the ingress token."
  }

  assert {
    condition     = length(ephemeral.vault_kv_secret_v2.cloudflare_dns) == 0
    error_message = "Without public_ingress, the root must not read the DNS token."
  }

  assert {
    condition     = length(module.public_ingress) == 0
    error_message = "Without public_ingress, the published module has no instance."
  }

  assert {
    condition     = length(output.public_ingress_hostnames.value) == 0
    error_message = "Without public ingress, the root publishes no hostnames."
  }
}

run "root_reads_public_ingress_settings_from_the_fixture" {
  command = plan

  variables {
    deployment_file           = "tests/fixtures/deployment-public-ingress.json.example"
    openbao_ingress_namespace = "fixture-ingress"
  }

  # No plan_options.target: the module call is asserted, so the root graph
  # must plan with public ingress on. The fixture declares no ingress rows,
  # so the module's row preconditions see an empty row set and hold; the
  # Cloudflare data sources and writes are planned against the mocked
  # providers above.
  assert {
    condition     = local.public_ingress.domain == "pub.example"
    error_message = "The root reads the deployment's public_ingress block."
  }

  assert {
    condition     = local.public_ingress.account_id == "0123456789abcdef0123456789abcdef"
    error_message = "The root reads the deployment's public_ingress account id."
  }

  assert {
    condition     = local.public_ingress.github_org == "example-org"
    error_message = "The root reads the deployment's public_ingress GitHub org."
  }

  # The module call publishes one instance when public ingress is on; its
  # resource preconditions (reserved names, row domains, duplicate rows) are
  # exercised in the module's own suite.
  assert {
    condition     = length(module.public_ingress) == 1
    error_message = "With public ingress on, the root must publish the module."
  }
}

run "root_reads_credentials_from_the_fixture_mounts" {
  command = plan

  variables {
    deployment_file           = "tests/fixtures/deployment-public-ingress.json.example"
    openbao_ingress_namespace = "fixture-ingress"
  }

  # With public ingress on, both reads happen: the ingress token through the
  # dedicated ingress namespace provider, the DNS token through the default
  # one. Each lands on the KV mount the root's OpenBao variables declare.
  assert {
    condition     = one(keys(ephemeral.vault_kv_secret_v2.cloudflare_ingress)) == "ingress"
    error_message = "With public ingress on, the root must read the ingress token through the vault.ingress provider."
  }

  assert {
    condition     = one(keys(ephemeral.vault_kv_secret_v2.cloudflare_dns)) == "dns"
    error_message = "With public ingress on, the root must read the DNS token through the default provider."
  }

  assert {
    condition     = ephemeral.vault_kv_secret_v2.cloudflare_ingress["ingress"].mount == var.openbao_cloudflare_ingress_mount
    error_message = "The ingress token read must land on the ingress mount from the root's variables."
  }

  assert {
    condition     = ephemeral.vault_kv_secret_v2.cloudflare_dns["dns"].mount == var.openbao_cloudflare_dns_mount
    error_message = "The DNS token read must land on the DNS mount from the root's variables."
  }
}
