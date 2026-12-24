# Hard disks serve few operations per second, and every guest on the pool shares
# them. A guest that averages 1 MB/s or more therefore belongs on an SSD pool, or
# says why it does not in hdd_reason (bulk media, for example).
#
# Judged only when the guest declares expected_resources.avg and its pool
# declares media. A precondition fails the plan; a check block only warns.
locals {
  guest_disk_datastores = merge(
    { for name, guest in local.containers : "containers.${name}" => {
      guest = guest
      datastores = concat(
        [try(guest.root_disk.datastore_id, null)],
        # A mount point without a size is a host path, not a datastore.
        [for mount in try(guest.mount_points, []) : mount.volume if try(mount.size, null) != null],
      )
    } },
    { for name, guest in try(local.deployment.vms, {}) : "vms.${name}" => {
      guest = guest
      datastores = concat(
        [try(guest.boot_disk.datastore_id, null)],
        [for disk in try(guest.additional_disks, []) : try(disk.datastore_id, null)],
      )
    } },
  )

  # Datastore ids backed by hard disks on each node: the pool and its datasets.
  hdd_datastores = {
    for node, storage in try(local.deployment.node_storage, {}) : node => flatten([
      for name, pool in try(storage.pools, {}) : concat(
        [name], [for dataset in values(try(pool.datasets, {})) : try(dataset.pvesm_id, null)],
      ) if try(pool.media, null) == "hdd"
    ])
  }

  busy_guests_on_hdd = sort([
    for key, entry in local.guest_disk_datastores : "${key} on ${entry.guest.node_name}"
    if try(entry.guest.hdd_reason, null) == null
    && try(entry.guest.expected_resources.avg.io_read_mbps, 0) + try(entry.guest.expected_resources.avg.io_write_mbps, 0) >= 1
    && length(setintersection(compact(entry.datastores), compact(try(local.hdd_datastores[entry.guest.node_name], [])))) > 0
  ])
}

resource "terraform_data" "guest_disk_placement" {
  lifecycle {
    precondition {
      condition     = length(local.busy_guests_on_hdd) == 0
      error_message = "Guests averaging 1 MB/s or more on a hard-disk pool: ${join(", ", local.busy_guests_on_hdd)}. Move the disk to an SSD pool, or set hdd_reason."
    }
  }
}
