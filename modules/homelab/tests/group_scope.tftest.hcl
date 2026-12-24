# A caller that names its group plans the guests of that group and nothing
# shared, from the same desired state as every other caller.

mock_provider "aws" {}
mock_provider "null" {}
mock_provider "proxmox" {}
mock_provider "random" {}
mock_provider "tls" {}
mock_provider "vault" {}

run "one_group_plans_only_its_guests" {
  command = plan

  variables {
    deployment_backend      = "s3"
    guest_groups            = ["media"]
    manage_shared           = false
    proxmox_ssh_host        = "n1.example.com"
    proxmox_ssh_private_key = "-----BEGIN TEST SAMPLE-----\ntest\n-----END TEST SAMPLE-----"
  }

  override_data {
    target = data.aws_s3_object.deployment
    values = {
      body = <<-JSON
        {
          "containers": {
            "logging-a": {"vm_id": 182, "group": "observability", "vlan": "apps", "node_name": "n1", "expected_resources": {"avg": {}, "peak": {}}},
            "media-a": {"vm_id": 180, "group": "media", "vlan": "apps", "node_name": "n1", "expected_resources": {"avg": {}, "peak": {}}}
          },
          "vms": {
            "apps-vm": {"vm_id": 185, "group": "productivity", "vlan": "apps", "node_name": "n1", "expected_resources": {"avg": {}, "peak": {}}}
          },
          "nodes": {"n1": {"role": "node-1", "cluster_roles": ["storage"]}},
          "pools": {"p1": {}},
          "proxmox_node": "n1",
          "proxmox_user": "terraform@pve",
          "domain": "example.com",
          "network_cidrs": {
            "lan_main": "192.0.2.0/24", "ai": "198.18.0.0/24", "apps": "203.0.113.0/24", "compute": "198.18.1.0/24",
            "dns": "198.51.100.0/24", "mgmt": "198.18.2.0/24", "siem": "198.18.3.0/24"
          },
          "vm_ssh_public_key": "ssh-ed25519 AAAAtest fixture"
        }
      JSON
      etag = "mock-group-etag"
    }
  }

  assert {
    condition     = join(",", keys(output.containers)) == "media-a" && length(output.vms) == 0
    error_message = "Only the guests of the named group may be planned, got: ${join(",", concat(keys(output.containers), keys(output.vms)))}."
  }

  assert {
    condition     = length(output.pools) == 0
    error_message = "A caller of one group must not plan shared resources."
  }

  assert {
    condition     = length(output.containers_desired) == 2
    error_message = "The full desired state must stay readable for references."
  }
}
