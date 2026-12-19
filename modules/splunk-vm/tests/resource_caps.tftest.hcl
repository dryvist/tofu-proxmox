# The Splunk guest is capped like every other guest: CPU limit and weight, one
# rate on the NIC, and an IOPS and bandwidth ceiling on every disk. Assertions
# read the attributes ON THE RESOURCE, so removing the wiring from main.tf fails.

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
  node_name      = "proxmox-3"
  ip_address     = "198.51.100.99/24"
  gateway        = "198.51.100.1"
  cpu_cores      = 6
  data_disk_size = 100
  tiered_disks = {
    fast = { datastore_id = "fast-splunk", interface = "virtio2", size = 100 }
  }
}

run "cpu_nic_and_every_disk_are_capped" {
  command = plan

  assert {
    condition = (
      proxmox_virtual_environment_vm.splunk_vm.cpu[0].limit == 6 &&
      proxmox_virtual_environment_vm.splunk_vm.cpu[0].units == 100
    )
    error_message = "The CPU limit must equal the core count and the weight must be 100."
  }

  assert {
    condition     = proxmox_virtual_environment_vm.splunk_vm.network_device[0].rate_limit == 100
    error_message = "The NIC must carry the 100 MB/s rate cap."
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
