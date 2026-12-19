# The defaults are the contract the guest modules and docs/CONTAINER_SCHEMA.md
# state; none may be 0, which Proxmox reads as "unlimited".

run "defaults_are_set_and_never_unlimited" {
  command = plan

  assert {
    condition = (
      output.defaults.cpu_units == 100 &&
      output.defaults.network_rate_limit == 100 &&
      output.defaults.disk_iops == 15000 &&
      output.defaults.disk_mbps == 250
    )
    error_message = "The guest cap defaults changed: update docs/CONTAINER_SCHEMA.md with them."
  }

  assert {
    condition     = alltrue([for v in values(output.defaults) : v > 0])
    error_message = "A default of 0 would leave a guest uncapped."
  }
}
