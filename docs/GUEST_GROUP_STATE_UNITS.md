# One state per group

`guest_groups` selects the containers and VMs of the named groups; `null` keeps
every group in scope. `excluded_guest_groups` leaves out the groups that another
instance owns. Address and ingress calculations continue to use all guests.

A scoped instance sets `manage_shared = false`: pools, storage, templates, ISO
downloads, guards and the cluster and node firewall stay with the full instance.
The Splunk VM belongs to `observability` and moves with it. A scoped instance
publishes no inventory, because consumers expect every guest in one document.

## Calling it from another repository

```hcl
module "observability" {
  source = "git::https://github.com/dryvist/tofu-proxmox.git//modules/homelab?ref=v3"

  guest_groups            = ["observability"]
  manage_shared           = false
  proxmox_ssh_host        = ephemeral.vault_kv_secret_v2.proxmox.data.PROXMOX_VE_HOSTNAME
  proxmox_ssh_private_key = ephemeral.vault_kv_secret_v2.proxmox.data.PROXMOX_SSH_PRIVATE_KEY
}
```
