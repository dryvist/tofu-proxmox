# The Splunk guest's CPU and disks take the shared caps. Its NIC cap is opt-in:
# unset leaves the NIC uncapped. Assertions read the attributes ON THE RESOURCE,
# so removing the wiring from main.tf fails.

mock_provider "proxmox" {
  mock_resource "proxmox_virtual_environment_file" {
    defaults = {
      id = "local:snippets/splunk-test.yaml"
    }
  }
}

variables {
  vm_id          = 200
  name           = "splunk-test"
  group_tag      = "group-observability"
  node_name      = "proxmox-3"
  ip_address     = "198.51.100.99/24"
  gateway        = "198.51.100.1"
  cpu_cores      = 6
  data_disk_size = 100
  tiered_disks = {
    fast = { datastore_id = "fast-splunk", interface = "virtio2", size = 100 }
  }
}

run "cpu_and_every_disk_are_capped_nic_is_uncapped_by_default" {
  command = plan

  assert {
    condition = (
      proxmox_virtual_environment_vm.splunk_vm.cpu[0].limit == 6 &&
      proxmox_virtual_environment_vm.splunk_vm.cpu[0].units == 100
    )
    error_message = "The CPU limit must equal the core count and the weight must be 100."
  }

  assert {
    condition     = proxmox_virtual_environment_vm.splunk_vm.network_device[0].rate_limit == 0
    error_message = "A Splunk VM without network_rate_limit must leave its NIC uncapped."
  }

  assert {
    condition = length(proxmox_virtual_environment_vm.splunk_vm.disk) == 3 && alltrue([
      for d in proxmox_virtual_environment_vm.splunk_vm.disk :
      d.speed[0].iops_read == 15000 && d.speed[0].iops_write == 15000 &&
      d.speed[0].read == 250 && d.speed[0].write == 250
    ])
    error_message = "The boot, data and tiered disks must each carry the IOPS and MB/s caps."
  }
}

run "explicit_network_rate_limit_reaches_the_nic" {
  command = plan

  variables {
    network_rate_limit = 50
  }

  assert {
    condition     = proxmox_virtual_environment_vm.splunk_vm.network_device[0].rate_limit == 50
    error_message = "The configured network_rate_limit must reach the VM NIC."
  }
}
