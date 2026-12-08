mock_provider "vault" {}

mock_provider "vault" {
  alias = "ingress"
}

mock_provider "aws" {}

mock_provider "proxmox" {}

run "ingress_namespace_is_required_when_public_ingress_is_enabled" {
  command = plan

  variables {
    deployment_file           = "tests/fixtures/deployment-public-ingress.json.example"
    openbao_ingress_namespace = ""
  }

  plan_options {
    target = [ephemeral.vault_kv_secret_v2.cloudflare_ingress["ingress"]]
  }

  expect_failures = [var.openbao_ingress_namespace]
}
