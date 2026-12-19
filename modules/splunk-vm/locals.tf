# The Splunk guest is capped like every other guest. Keep these equal to the
# defaults in modules/proxmox-vm/locals.tf.
locals {
  guest_caps = {
    cpu_units          = 100
    network_rate_limit = 100
    disk_iops          = 15000
    disk_mbps          = 250
  }
}
