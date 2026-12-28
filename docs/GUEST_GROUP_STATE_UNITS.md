# One state per group

`guest_groups` selects the containers and VMs of the named groups; `null` keeps
every group in scope. `excluded_guest_groups` leaves out the groups that another
instance owns. Address and ingress calculations continue to use all guests.

A scoped instance sets `manage_shared = false`: pools, storage, templates, ISO
downloads, guards and the cluster and node firewall stay with the full instance.
The Splunk VM belongs to `observability` and moves with it. A scoped instance
publishes no inventory, because consumers expect every guest in one document.
