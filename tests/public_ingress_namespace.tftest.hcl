mock_provider "vault" {}

mock_provider "vault" {
  alias = "ingress"
}

mock_provider "aws" {}

variables {
  deployment_backend = "s3"
}

mock_provider "proxmox" {}

run "ingress_namespace_is_required_when_public_ingress_is_enabled" {
  command = plan

  variables {
    deployment_file           = "tests/fixtures/deployment-public-ingress.json.example"
    openbao_ingress_namespace = ""
  }

  plan_options {
    # Match the other root suites: plan the deployment source and guard while
    # evaluating namespace validation before any ingress provider operations.
    target = [
      module.homelab.data.aws_s3_object.deployment,
      module.homelab.data.vault_kv_secret_v2.deployment,
      output.deployment_validated,
    ]
  }

  expect_failures = [var.openbao_ingress_namespace]
}

run "ingress_namespace_accepts_fixture_value" {
  command = plan

  variables {
    deployment_file           = "tests/fixtures/deployment-public-ingress.json.example"
    openbao_ingress_namespace = "fixture-ingress"
  }

  plan_options {
    target = [
      module.homelab.data.aws_s3_object.deployment,
      module.homelab.data.vault_kv_secret_v2.deployment,
      output.deployment_validated,
    ]
  }

  assert {
    condition     = var.openbao_ingress_namespace == "fixture-ingress"
    error_message = "A non-empty fixture namespace must satisfy the public ingress namespace validation."
  }
}
