# Every guest is capped: an unset field takes the shared default
# (modules/guest-caps), so no guest can be uncapped by omission.
module "caps" {
  source = "../guest-caps"
}

locals {
  guest_caps = {
    for k, v in var.vms : k => {
      cpu_limit          = coalesce(v.cpu_limit, v.cpu_cores)
      cpu_units          = coalesce(v.cpu_units, module.caps.defaults.cpu_units)
      network_rate_limit = coalesce(v.network_rate_limit, module.caps.defaults.network_rate_limit)
      disk_iops          = coalesce(v.disk_iops, module.caps.defaults.disk_iops)
      disk_mbps          = coalesce(v.disk_mbps, module.caps.defaults.disk_mbps)
    }
  }

  # Startup order derives from the VMID itself: the 6-digit scheme's thousands
  # prefix already encodes dependency priority (e.g. 303000 postgres starts
  # before 517000 hermes), and legacy 3-digit IDs (<1000) are used directly.
  # Lower order starts first. INC-17124/INC-17125: the prior `256 - vm_id`
  # scheme clamped every 6-digit-VMID guest to the same order (0), leaving
  # Proxmox's tiebreak among them undefined. An explicit startup_order wins; the
  # VMID derivation stays the fallback for every guest whose boot position does
  # not matter.
  startup_order = {
    for k, v in var.vms : k => coalesce(v.startup_order, v.vm_id < 1000 ? v.vm_id : floor(v.vm_id / 1000))
  }
}
