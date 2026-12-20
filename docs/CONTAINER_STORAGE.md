# Container storage and stateful data

Long-form storage requirements for container fields in
`modules/proxmox-stack/variables-containers.tf`.

## `mount_points` — additional volumes

Mount points (additional volumes mounted into the container)
Omit `size` for host-directory bind-mounts (volume = host path such as
"/example-pool/media"); set it to allocate a new managed volume.
`backup` defaults to TRUE here, inverting the provider's default. A volume
mount point is where a container's data lives, so false silently produces
a rootfs-only backup and a vzdump job that reports success having captured
none of it. Set false only for contents that are reproducible or backed up
by their own writer, and say which in a comment there.

NOTE: `mount_point` is in this module's ignore_changes (see
modules/proxmox-container/main.tf), so mounts are effectively set-once.
This default governs newly created containers; an existing one needs the
flag set out of band, landing in its pending config until it next stops.

## `stateful` — growing data

Set `stateful = true` when the container holds growing data; it defaults to
`false`. A stateful container must declare at least one `mount_points` entry
on storage separate from its root disk. Growing data never lives on a guest's
OS disk.
