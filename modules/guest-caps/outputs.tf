# The one place the guest resource-cap defaults live. Every guest module reads
# them from here, so a container, a VM and the Splunk guest cannot drift apart.
# An unset cap on a guest takes these values; 0 (unlimited in Proxmox) is never
# a default.
output "defaults" {
  description = "Default caps: cpu_units (cgroup weight), network_rate_limit (MB/s per NIC), disk_iops and disk_mbps (per disk and direction, VMs only)."
  value = {
    cpu_units          = 100
    network_rate_limit = 100
    disk_iops          = 15000
    disk_mbps          = 250
  }
}
