# Every guest is capped: an unset field takes the default, so no guest can be
# uncapped by omission. Keep the defaults equal to modules/proxmox-container/locals.tf.
locals {
  guest_caps = {
    for k, v in var.vms : k => {
      cpu_limit          = coalesce(v.cpu_limit, v.cpu_cores)
      cpu_units          = coalesce(v.cpu_units, 100)
      network_rate_limit = coalesce(v.network_rate_limit, 100)
      disk_iops          = coalesce(v.disk_iops, 15000)
      disk_mbps          = coalesce(v.disk_mbps, 250)
    }
  }
}
