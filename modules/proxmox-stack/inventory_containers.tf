# The `containers` map of the published Ansible inventory.
#
# Hoisted out of inventory_assembly.tf for the same reason that file was itself
# split out of inventory_publish.tf: the assembly reached the repository's 12 KB
# per-file gate, and this was its largest single block. The split is purely
# physical — a local is module-scoped regardless of which file declares it — and
# it keeps a diff to the container shape readable on its own.
#
# Consumed by local.ansible_inventory in inventory_assembly.tf.

locals {
  inventory_containers = {
    for k, v in(length(local.scoped_containers) > 0 ? module.containers[0].container_details : {}) : k => merge({
      vmid     = v.id
      hostname = local.guest_hostname_containers[k]
      ip       = local.container_address[k] # static: per-VLAN cidrhost IP (CIDR stripped); DHCP guests: FQDN (DNS-first)
      # The guest's live MAC, published for EVERY container.
      #
      # DHCP-first guests carry the deterministic MAC from local.container_mac,
      # which keeps the lease — and therefore the address and the lease-table DNS
      # name — stable across a rebuild. It is NOT a reservation key: this
      # inventory no longer publishes a reserved address, because a leased
      # guest's address exists only in the lease. Consumers address these guests
      # by the FQDN in `ip`, which is the single name for them.
      #
      # Static guests used to publish null here, which left them unnameable
      # downstream: a static guest never sends DHCP option 12, so the network
      # controller learns no hostname and lists it by MAC. A client alias keyed
      # on the MAC is the only fix, and it needs this field populated. The value
      # is READ from the provider, never assigned, so no live guest is touched.
      mac  = v.mac_address
      node = v.node_name
      # The node holding this guest's replica, published so the HA layer can
      # derive its relocation target from the desired state instead of carrying
      # a node name of its own. A PLAIN read, not try(): reading it here is what
      # keeps the attribute DECLARED, and an undeclared attribute is silently
      # stripped from the desired state rather than erroring.
      ha_replication_target = var.containers[k].ha_replication_target
      # Connection method: "community.proxmox.proxmox_pct_remote" (default, via
      # the node's pct CLI) or "ssh" once this specific container's sshd is
      # verified CA-trust-ready. See variables-containers.tf. Every other host
      # stays on pct_remote until explicitly flipped — this is a per-container,
      # not per-fleet, switch.
      ansible_connection = var.containers[k].ansible_connection
      ansible_pct_vmid   = v.id
      # The guest's stable DNS name, published unconditionally (unlike `ip`,
      # which is the raw address for a static guest). This is what a direct
      # OpenSSH connection targets once ansible_connection = "ssh": the SSH-CA
      # cert is issued for the guest's hostname, not whichever address it
      # happens to hold, and a name survives a DHCP lease change that an IP
      # would not.
      fqdn = (
        local.guest_domain[var.containers[k].vlan] != ""
        ? "${local.guest_hostname_containers[k]}.${local.guest_domain[var.containers[k].vlan]}"
        : local.guest_hostname_containers[k]
      )
      tags                                  = v.tags
      os_type                               = var.containers[k].os_type
      pool_id                               = v.pool_id
      llm_gpu_engine_identity               = local.containers_with_engine_runtime[k].llm_gpu_engine_identity
      llm_gpu_engine_legacy_runtime_managed = contains(keys(local.llm_gpu_engine_legacy_members), k)
      started                               = local.containers_with_engine_runtime[k].started
      start_on_boot                         = local.containers_with_engine_runtime[k].start_on_boot
      # Declared sizing, published so Nautobot can be the SSoT for it.
      # VirtualMachine.vcpus/memory/disk were null for every guest because
      # nothing carried these downstream — the desired state has them, the
      # inventory did not, so the seed bundle could not either.
      #
      # Plain attribute reads, not try(): exactly like the `started` field in
      # the vms block, reading them here is what keeps them DECLARED. An
      # undeclared attribute is silently stripped from the desired state, so a
      # try() would turn a dropped field into a null that looks like "this guest
      # has no sizing" rather than breaking the plan.
      #
      # Units are the guest's own: cores as a count, memory in MB, disk in GB.
      # Nautobot's VirtualMachine uses MB for memory and GB for disk, so these
      # map across without conversion — do not "helpfully" rescale them.
      cpu_cores = var.containers[k].cpu_cores
      memory_mb = var.containers[k].memory_dedicated
      disk_gb   = var.containers[k].root_disk.size
      # WHERE the root disk lives, not just how big it is. A consumer that
      # snapshots a guest's dataset needs its pool; without this it must
      # hardcode one, which stops being true the moment the guest moves tier
      # -- silently, because a move retains the source volume.
      #
      # coalesce, not a plain read: datastore_id is optional and null for every
      # guest taking the node default, so a raw read would publish null for most
      # guests. Resolves the EFFECTIVE datastore exactly as
      # modules/proxmox-container/main.tf does when it creates the disk.
      #
      # A VM's equivalent in the vms block is a PLAIN read, because
      # boot_disk.datastore_id carries a default and is therefore never null.
      datastore = coalesce(var.containers[k].root_disk.datastore_id, var.datastore_default)
      # Generic, storage-backed mount allocations for Ansible reconciliation.
      # A mount with no size is a host bind mount (its volume is a host path),
      # so it is deliberately excluded. mp_index preserves the provider's
      # ordered mpN assignment from the same resolved list used at creation.
      storage_mount_points = [
        for mp_index, mp in local.container_mount_points[k] : {
          mp_index = mp_index
          path     = mp.path
          size     = mp.size
          volume   = mp.volume
        } if mp.size != null
      ]
      # The shared models mount's spec for THIS guest, if it declares one at
      # var.llm_models_mount_path — null on every field when it doesn't (e.g.
      # a node with no fast/bulk pool, which serves models from its root disk
      # by design). All four fields read local.container_mount_points
      # (locals-llm-fabric.tf), the SAME resolved list
      # modules/proxmox-container is built from, so the ansible_inventory and
      # the container's actual mount can never name a different path, storage,
      # size, or read_only. The llama_cpp role derives llama_cpp_models_dir
      # from models_mount_path instead of a second, independently-maintained
      # default.
      #
      # `storage`/`size` are the desired ALLOCATION request (e.g. "fast",
      # "120G") — NOT the live backing path, which only exists once Proxmox
      # has actually allocated it and must still be resolved live via
      # pvesh/pvesm (see llm_model_store_seed's own README), which is also
      # what reads these fields to create a not-yet-live mount natively
      # (`pct set`) — `mount_point` is in
      # modules/proxmox-container/main.tf's ignore_changes (root@pam-only),
      # so terraform never applies a mount_points change to an
      # already-created container.
      #
      # one(): a container can have at most one mount at this exact path —
      # zero matches returns null, more than one is a desired-state error the
      # provider itself would already reject (duplicate mount path).
      models_mount_path = one([
        for mp in local.container_mount_points[k] : mp.path
        if mp.path == var.llm_models_mount_path
      ])
      models_mount_storage = one([
        for mp in local.container_mount_points[k] : mp.volume
        if mp.path == var.llm_models_mount_path
      ])
      models_mount_size = one([
        for mp in local.container_mount_points[k] : mp.size
        if mp.path == var.llm_models_mount_path
      ])
      models_mount_read_only = one([
        for mp in local.container_mount_points[k] : mp.read_only
        if mp.path == var.llm_models_mount_path
      ])
      # Keep the NFS model origin distinct from the shared serving mount and
      # writable cache; publish only a path declared in this guest's mounts.
      models_origin_mount_path = one([
        for mp in local.container_mount_points[k] : mp.path
        if mp.path == var.llm_models_origin_mount_path
      ])
      models_origin_mount_read_only = one([
        for mp in local.container_mount_points[k] : mp.read_only
        if mp.path == var.llm_models_origin_mount_path
      ])
      # The GPU serving role has a separate writable cache. Publish the path
      # from the LXC's actual mount_points instead of guessing it downstream.
      models_cache_mount_path = one([
        for mp in local.container_mount_points[k] : mp.path
        if mp.path == var.llm_models_cache_mount_path
      ])
      },
      # Published only when declared: the contract types it as a string.
      { for lane in compact([var.containers[k].llm_gpu_accelerator]) : "llm_gpu_accelerator" => lane },
    )
  }
}
