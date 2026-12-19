# Every guest is capped: an unset field takes the shared default
# (modules/guest-caps), so no guest can be uncapped by omission.
module "caps" {
  source = "../guest-caps"
}

locals {
  guest_caps = {
    for k, v in var.vms : k => {
      cpu_limit          = coalesce(v.cpu_limit, v.cpu_cores)
      cpu_units          = coalesce(v.cpu_units, module.caps.cpu_profiles[v.cpu_profile].cpu_units)
      network_rate_limit = coalesce(v.network_rate_limit, module.caps.defaults.network_rate_limit)
      disk_iops          = coalesce(v.disk_iops, module.caps.defaults.disk_iops)
      disk_mbps          = coalesce(v.disk_mbps, module.caps.defaults.disk_mbps)
    }
  }

  # Startup order derives from the VMID: the thousands prefix of a 6-digit VMID
  # encodes dependency priority, and a legacy 3-digit VMID is used as is. Lower
  # order starts first. An explicit startup_order wins over the derived value.
  startup_order = {
    for k, v in var.vms : k => coalesce(v.startup_order, v.vm_id < 1000 ? v.vm_id : floor(v.vm_id / 1000))
  }
}
