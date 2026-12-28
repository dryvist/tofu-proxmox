# A guest that averages 1 MB/s or more must not sit on a hard-disk pool without
# a reason. Scoped to plan_options.target like the other root suites.

mock_provider "aws" {}

mock_provider "vault" {}

variables {
  proxmox_ssh_host        = "n1.example.com"
  proxmox_ssh_private_key = "-----BEGIN TEST SAMPLE-----\ntest\n-----END TEST SAMPLE-----"
  deployment_backend      = "s3"
}

run "busy_guests_on_hard_disks_fail" {
  command = plan

  plan_options {
    target = [data.aws_s3_object.deployment, data.vault_kv_secret_v2.deployment, terraform_data.guest_disk_placement]
  }

  override_data {
    target = data.aws_s3_object.deployment
    values = {
      body = <<-JSON
        {
          "nodes": {"n1": {"role": "node-1", "cluster_roles": ["storage"]}},
          "pools": {"p1": {}},
          "proxmox_node": "n1",
          "proxmox_user": "root",
          "domain": "placement.example",
          "network_cidrs": {"ai": "198.18.0.0/24", "siem": "203.0.113.0/24", "lan_main": "192.0.2.0/24"},
          "vm_ssh_public_key": "ssh-ed25519 AAAAtest fixture",
          "node_storage": {"n1": {"pools": {
            "slow": {"media": "hdd", "datasets": {"d": {"pvesm_id": "slow-data"}}},
            "quick": {"media": "ssd"}
          }}},
          "containers": {
            "busy-root": {"vm_id": 201, "vlan": "lan_main", "node_name": "n1", "root_disk": {"datastore_id": "slow"}, "expected_resources": {"avg": {"io_write_mbps": 1}}},
            "busy-mount": {"vm_id": 202, "vlan": "lan_main", "node_name": "n1", "mount_points": [{"volume": "slow-data", "size": "8G", "path": "/data"}], "expected_resources": {"avg": {"io_read_mbps": 0.5, "io_write_mbps": 0.5}}},
            "busy-bind": {"vm_id": 203, "vlan": "lan_main", "node_name": "n1", "mount_points": [{"volume": "slow", "path": "/data"}], "expected_resources": {"avg": {"io_write_mbps": 9}}},
            "busy-ssd": {"vm_id": 204, "vlan": "lan_main", "node_name": "n1", "root_disk": {"datastore_id": "quick"}, "expected_resources": {"avg": {"io_write_mbps": 9}}},
            "busy-reason": {"vm_id": 205, "vlan": "lan_main", "node_name": "n1", "root_disk": {"datastore_id": "slow"}, "hdd_reason": "bulk media", "expected_resources": {"avg": {"io_write_mbps": 9}}},
            "idle": {"vm_id": 206, "vlan": "lan_main", "node_name": "n1", "root_disk": {"datastore_id": "slow"}, "expected_resources": {"avg": {"io_write_mbps": 0.9}}},
            "undeclared": {"vm_id": 207, "vlan": "lan_main", "node_name": "n1", "root_disk": {"datastore_id": "slow"}}
          },
          "vms": {
            "busy-vm": {"vm_id": 208, "vlan": "lan_main", "node_name": "n1", "additional_disks": [{"datastore_id": "slow", "interface": "scsi1", "size": 8}], "expected_resources": {"avg": {"io_write_mbps": 2}}}
          }
        }
      JSON
      etag = "mock-placement-etag"
    }
  }

  expect_failures = [terraform_data.guest_disk_placement]

  assert {
    condition     = join(",", local.busy_guests_on_hdd) == "containers.busy-mount on n1,containers.busy-root on n1,vms.busy-vm on n1"
    error_message = "Only the unexplained busy guests on hard disks must be reported, got: ${join(", ", local.busy_guests_on_hdd)}"
  }
}

run "placed_guests_pass" {
  command = plan

  plan_options {
    target = [data.aws_s3_object.deployment, data.vault_kv_secret_v2.deployment, terraform_data.guest_disk_placement]
  }

  override_data {
    target = data.aws_s3_object.deployment
    values = {
      body = <<-JSON
        {
          "nodes": {"n1": {"role": "node-1", "cluster_roles": ["storage"]}},
          "pools": {"p1": {}},
          "proxmox_node": "n1",
          "proxmox_user": "root",
          "domain": "placement.example",
          "network_cidrs": {"ai": "198.18.0.0/24", "siem": "203.0.113.0/24", "lan_main": "192.0.2.0/24"},
          "vm_ssh_public_key": "ssh-ed25519 AAAAtest fixture",
          "node_storage": {"n1": {"pools": {"slow": {"media": "hdd"}, "quick": {"media": "ssd"}}}},
          "containers": {
            "busy-ssd": {"vm_id": 209, "vlan": "lan_main", "node_name": "n1", "root_disk": {"datastore_id": "quick"}, "expected_resources": {"avg": {"io_write_mbps": 9}}},
            "busy-reason": {"vm_id": 210, "vlan": "lan_main", "node_name": "n1", "root_disk": {"datastore_id": "slow"}, "hdd_reason": "bulk media", "expected_resources": {"avg": {"io_write_mbps": 9}}}
          }
        }
      JSON
      etag = "mock-placement-etag"
    }
  }

  assert {
    condition     = length(local.busy_guests_on_hdd) == 0
    error_message = "A guest on SSD, or one with a reason, must pass."
  }
}
