# One state per group

`guest_groups` selects the containers and VMs of the named groups; `null` keeps
every group in scope. `excluded_guest_groups` leaves out the groups that another
instance owns. Address and ingress calculations continue to use all guests.

A scoped instance sets `manage_shared = false`: pools, storage, templates, ISO
downloads, guards and the cluster and node firewall stay with the full instance.
`manage_firewall` gives the security groups and the cluster and node firewall an
instance of their own; unset, it follows `manage_shared`.
The Splunk VM belongs to `observability` and moves with it.

## One inventory

The instance without `guest_groups` publishes the inventory with every guest, also
those that another instance owns:

- A scoped instance stores a part per group next to the inventory secret, under
  `<inventory_kv_name>/<group>`. A part holds what the provider reports about the
  live guests: id, node, pool, tags, MAC address and volume names. Every other
  field comes from the desired state.
- The publishing instance reads the part of every group in
  `excluded_guest_groups`. A part that is missing, or that names other guests
  than the desired state, stops the plan.
- The output `inventory_parts` shows when each part last changed.

Apply the scoped instance first, then the publishing one. A rebuilt guest of a
group reaches the inventory with the next apply of the publishing instance.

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
