# Guest tier state units

`guests_tiers` selects containers and VMs whose `tier` is in the list; `null` keeps
all guests in scope. Tier runs set `manage_shared = false`, while the platform
run owns shared modules, templates, guards, and cluster or node firewall
resources. Peer-address and inventory calculations continue to use all guests.

`proxmox_download_file.virtio_iso`, `win10_iso`, `win11_iso`, `win25_iso`, and
`module.splunk_vm` are shared, ungated: the platform unit owns them; a tier unit
must not be planned until their import blocks move.
