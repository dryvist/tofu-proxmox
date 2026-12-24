# Covers the desired-state sources (local file, OpenBao KV, object store) plus
# the guards that gate them. Every run targets only these, because a plan of the
# whole module also has to satisfy the stack's own arguments.

mock_provider "aws" {}

mock_provider "vault" {}

# Every run below that overrides the object-store source needs that backend; the
# KV runs select theirs.
variables {
  proxmox_ssh_host        = "n1.example.com"
  proxmox_ssh_private_key = "-----BEGIN TEST SAMPLE-----\ntest\n-----END TEST SAMPLE-----"
  deployment_backend      = "s3"
}

run "file_absent_falls_back_to_s3" {
  command = plan

  plan_options {
    target = [
      data.aws_s3_object.deployment,
      data.vault_kv_secret_v2.deployment,
      output.deployment_validated,
    ]
  }

  # override_data's `values` block accepts no function calls, so this is a
  # literal, not a read of tests/fixtures/deployment.json.example.
  override_data {
    target = data.aws_s3_object.deployment
    values = {
      body = <<-JSON
        {
          "containers": {"c1": {"vm_id": 100, "hostname": "c1", "vlan": "lan_main", "node_name": "n1"}},
          "nodes": {"n1": {"role": "node-1", "cluster_roles": ["storage"]}},
          "pools": {"p1": {}},
          "proxmox_node": "n1",
          "proxmox_user": "terraform@pve",
          "domain": "file-source.example",
          "network_cidrs": {"ai": "198.18.0.0/24", "siem": "203.0.113.0/24", "lan_main": "192.0.2.0/24"},
          "vm_ssh_public_key": "ssh-ed25519 AAAAtest fixture"
        }
      JSON
      etag = "mock-etag-value"
    }
  }

  assert {
    condition     = length(data.aws_s3_object.deployment) == 1
    error_message = "without a local deployment.json, the RustFS data source must still be planned (count must be 1)."
  }

  assert {
    condition     = local.deployment.domain == "file-source.example"
    error_message = "the RustFS object's body should have reached local.deployment through the shared precondition path."
  }

  assert {
    condition     = local.desired_state_etag == "mock-etag-value"
    error_message = "desired_state_etag should be the RustFS object's own ETag on this path, not a content hash."
  }
}

run "kv_backend_reads_the_document_and_stamps_its_revision" {
  command = plan

  variables {
    deployment_backend = "kv"
  }

  plan_options {
    target = [
      data.aws_s3_object.deployment,
      data.vault_kv_secret_v2.deployment,
      output.deployment_validated,
    ]
  }

  override_data {
    target = data.vault_kv_secret_v2.deployment
    values = {
      data = {
        json = <<-JSON
          {
            "containers": {"c1": {"vm_id": 100, "hostname": "c1", "vlan": "lan_main", "node_name": "n1"}},
            "nodes": {"n1": {"role": "node-1", "cluster_roles": ["storage"]}},
            "pools": {"p1": {}},
            "proxmox_node": "n1",
            "proxmox_user": "terraform@pve",
            "domain": "kv-source.example",
            "network_cidrs": {"ai": "198.18.0.0/24", "siem": "203.0.113.0/24", "lan_main": "192.0.2.0/24"},
            "vm_ssh_public_key": "ssh-ed25519 AAAAtest fixture"
          }
        JSON
      }
      created_time = "2026-12-19T07:08:49.369391473Z"
    }
  }

  assert {
    condition     = length(data.vault_kv_secret_v2.deployment) == 1 && length(data.aws_s3_object.deployment) == 0
    error_message = "with the kv backend and no local file, only the KV document must be planned."
  }

  assert {
    condition     = local.deployment.domain == "kv-source.example"
    error_message = "the KV document's json field should have reached local.deployment through the shared precondition path."
  }

  assert {
    condition     = local.desired_state_etag == "kv:2026-12-19T07:08:49.369391473Z"
    error_message = "desired_state_etag should name the KV document's current revision time on this path."
  }
}

run "file_present_skips_kv" {
  command = plan

  variables {
    deployment_backend = "kv"
    deployment_file    = "tests/fixtures/deployment.json.example"
  }

  plan_options {
    target = [
      data.aws_s3_object.deployment,
      data.vault_kv_secret_v2.deployment,
      output.deployment_validated,
    ]
  }

  assert {
    condition     = length(data.vault_kv_secret_v2.deployment) == 0
    error_message = "with a local deployment.json, the KV document must not be read."
  }
}

run "an_unknown_backend_is_rejected" {
  command = plan

  variables {
    deployment_backend = "rustfs"
  }

  plan_options {
    target = [
      data.aws_s3_object.deployment,
      data.vault_kv_secret_v2.deployment,
      output.deployment_validated,
    ]
  }

  expect_failures = [var.deployment_backend]
}

run "file_present_skips_s3" {
  command = plan

  variables {
    deployment_file = "tests/fixtures/deployment.json.example"
  }

  plan_options {
    target = [
      data.aws_s3_object.deployment,
      data.vault_kv_secret_v2.deployment,
      output.deployment_validated,
    ]
  }

  assert {
    condition     = length(data.aws_s3_object.deployment) == 0
    error_message = "with a local deployment.json, the RustFS data source must not be planned (count must be 0)."
  }

  assert {
    condition     = local.deployment.domain == "file-source.example"
    error_message = "the local file's body should have reached local.deployment through the shared precondition path."
  }

  assert {
    condition     = local.desired_state_etag == filemd5("tests/fixtures/deployment.json.example")
    error_message = "desired_state_etag should be a content hash of the local file on this path, not an S3 ETag."
  }
}

run "file_present_empty_containers_fails_the_guard" {
  command = plan

  variables {
    deployment_file = "tests/fixtures/deployment-broken.json.example"
  }

  plan_options {
    target = [
      data.aws_s3_object.deployment,
      data.vault_kv_secret_v2.deployment,
      output.deployment_validated,
    ]
  }

  # Proves the guard actually fires — tofu validate cannot: preconditions
  # only evaluate at plan/apply.
  expect_failures = [output.deployment_validated]
}

# Per-node services enter the same complete container map passed to the stack.
run "generated_services_join_budgeted_containers" {
  command = plan
  plan_options { target = [data.aws_s3_object.deployment, data.vault_kv_secret_v2.deployment, output.deployment_validated] }
  override_data {
    target = data.aws_s3_object.deployment
    values = {
      body = <<-JSON
        {
          "containers": {"c1": {"vm_id": 100, "hostname": "c1", "vlan": "lan_main", "node_name": "n1", "memory_dedicated": 2048}},
          "nodes": {"n1": {"role": "node-1", "cluster_roles": ["storage"], "memory_budget_mb": 29761}},
          "node_services": {"service": {"vlan": "lan_main", "container_defaults": {"memory_dedicated": 1024}, "per_node": {"n1": {"vm_id": 101, "suffix": 10}}}},
          "pools": {"p1": {}},
          "proxmox_node": "n1",
          "proxmox_user": "root",
          "domain": "file-source.example",
          "network_cidrs": {"ai": "198.18.0.0/24", "siem": "203.0.113.0/24", "lan_main": "192.0.2.0/24"},
          "vm_ssh_public_key": "ssh-ed25519 AAAAtest fixture"
        }
      JSON
      etag = "mock-budget-etag"
    }
  }
  assert {
    condition     = local.containers["service-10"].memory_dedicated == 1024 && local.containers["c1"].memory_dedicated == 2048
    error_message = "Generated per-node allocations must join explicit containers before stack budgeting."
  }
  assert {
    condition     = local.deployment.nodes.n1.memory_budget_mb == 29761
    error_message = "The desired-state node budget must reach the stack input unchanged."
  }
}
