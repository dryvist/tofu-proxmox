resource "proxmox_virtual_environment_vm" "vms" {
  for_each = var.vms

  vm_id     = each.value.vm_id
  node_name = each.value.node_name
  # Governs what a node_name change means: migrate the guest, or destroy and
  # recreate it. The provider forces replacement unless this is true.
  migrate     = coalesce(each.value.migrate, each.value.ha_replication_target != null)
  name        = each.value.name
  description = each.value.description != null ? each.value.description : "TF VM ${each.value.name} - ${var.environment}"

  tags = concat(
    each.value.tags,
    [var.environment]
  )

  pool_id    = each.value.pool_id
  protection = each.value.protection

  reboot_after_update = each.value.reboot_after_update

  bios    = each.value.bios
  machine = each.value.machine

  # Startup configuration. `on_boot` covers a node reboot; `started` is the run
  # state asserted at create. The `try()` this replaced silently swallowed the
  # fact that the calling stack never declared on_boot at all, so every VM was
  # pinned to the default no matter what the desired state asked for.
  on_boot = each.value.on_boot
  started = each.value.started

  # Startup order derives from the VMID itself: the 6-digit scheme's thousands
  # prefix already encodes dependency priority (e.g. 303000 postgres starts
  # before 517000 hermes), and legacy 3-digit IDs (<1000) are used directly.
  # Lower order starts first. INC-17124/INC-17125: the prior `256 - vm_id`
  # scheme clamped every 6-digit-VMID guest to the same order (0), leaving
  # Proxmox's tiebreak among them undefined.
  startup {
    # An explicit startup_order wins; the VMID derivation stays the fallback for
    # every guest whose boot position does not matter.
    order    = coalesce(each.value.startup_order, each.value.vm_id < 1000 ? each.value.vm_id : floor(each.value.vm_id / 1000))
    up_delay = var.startup_delay
  }

  agent {
    enabled = each.value.agent_enabled
    timeout = "15m"
    trim    = true
    type    = "virtio"
  }

  # CPU configuration: "host" by default for single-node homelab stability
  # Exposes all host CPU features with zero emulation overhead
  cpu {
    cores      = each.value.cpu_cores
    type       = each.value.cpu_type
    limit      = local.guest_caps[each.key].cpu_limit
    units      = local.guest_caps[each.key].cpu_units
    hotplugged = 0
    numa       = each.value.memory_hotplug # NUMA is memory hotplug's prerequisite
  }

  # PVE default (network,disk,usb) unless memory_hotplug opts in "cpu,memory" too.
  hotplug = each.value.memory_hotplug ? "network,disk,usb,memory,cpu" : null

  vga {
    type = each.value.vga_type
  }

  memory {
    dedicated = each.value.memory_dedicated
    floating  = each.value.memory_floating != null ? each.value.memory_floating : each.value.memory_dedicated
  }

  # replicate defaults to true: an unreplicated guest (e.g. an ephemeral CI
  # runner) must set it false per disk, or its churn piles up in replication
  # snapshots. Likewise ssd=false/discard="ignore" on SSD storage never TRIMs,
  # so a ZFS pool behind high-churn disks fills and fragments.
  disk {
    datastore_id = coalesce(
      each.value.boot_disk.datastore_id,
      var.default_datastore
    )
    interface = coalesce(each.value.boot_disk.interface, "scsi0")
    # An imported disk image carries its own size; declaring one here would
    # ask the provider to resize it on top of the import.
    size        = each.value.disk_image == null ? coalesce(each.value.boot_disk.size, 32) : null
    file_format = coalesce(each.value.boot_disk.file_format, "raw")
    iothread    = coalesce(each.value.boot_disk.iothread, true)
    ssd         = coalesce(each.value.boot_disk.ssd, false)
    discard     = coalesce(each.value.boot_disk.discard, "ignore")
    replicate   = coalesce(each.value.boot_disk.replicate, true)
    speed {
      iops_read  = local.guest_caps[each.key].disk_iops
      iops_write = local.guest_caps[each.key].disk_iops
      read       = local.guest_caps[each.key].disk_mbps
      write      = local.guest_caps[each.key].disk_mbps
    }
    # Referencing the download resource's attribute (not a literal string)
    # gives Terraform an implicit dependency edge, same as
    # base_templates.tf's debian_cloudimg import.
    import_from = each.value.disk_image != null ? "${proxmox_download_file.disk_image[each.key].datastore_id}:import/${proxmox_download_file.disk_image[each.key].file_name}" : null
  }

  dynamic "disk" {
    for_each = each.value.additional_disks
    content {
      datastore_id = disk.value.datastore_id
      interface    = disk.value.interface
      size         = disk.value.size
      file_format  = coalesce(disk.value.file_format, "raw")
      iothread     = disk.value.iothread != null ? disk.value.iothread : true
      ssd          = disk.value.ssd != null ? disk.value.ssd : false
      discard      = coalesce(disk.value.discard, "ignore")
      replicate    = disk.value.replicate != null ? disk.value.replicate : true
      speed {
        iops_read  = local.guest_caps[each.key].disk_iops
        iops_write = local.guest_caps[each.key].disk_iops
        read       = local.guest_caps[each.key].disk_mbps
        write      = local.guest_caps[each.key].disk_mbps
      }
    }
  }

  dynamic "network_device" {
    for_each = each.value.network_interfaces
    content {
      bridge      = network_device.value.bridge
      model       = coalesce(network_device.value.model, "virtio")
      vlan_id     = network_device.value.vlan_id
      firewall    = network_device.value.firewall != null ? network_device.value.firewall : false
      mac_address = network_device.value.mac_address
      rate_limit  = local.guest_caps[each.key].network_rate_limit
    }
  }

  # The provider allows exactly one cdrom block, so this carries a single
  # install disc for the ISO-installed appliances (pbs). Guests that need
  # several discs at once - Windows wants installer, drivers and answer file -
  # are built as Packer templates instead and cloned; see the packer-proxmox
  # repository.
  dynamic "cdrom" {
    for_each = each.value.cdrom_file_id != null ? [each.value.cdrom_file_id] : []
    content {
      file_id = cdrom.value
    }
  }

  dynamic "clone" {
    for_each = each.value.clone_template != null ? [each.value.clone_template] : []
    content {
      vm_id = clone.value.template_id
      full  = clone.value.full
      # Null means "same node as the guest", which is the provider's own
      # default and how every same-node clone here already behaves.
      node_name = clone.value.node_name
    }
  }

  dynamic "tpm_state" {
    for_each = each.value.tpm_state != null ? [each.value.tpm_state] : []
    content {
      version      = tpm_state.value.version
      datastore_id = tpm_state.value.datastore_id
    }
  }

  dynamic "efi_disk" {
    for_each = each.value.efi_disk != null ? [each.value.efi_disk] : []
    content {
      type              = efi_disk.value.type
      pre_enrolled_keys = efi_disk.value.pre_enrolled_keys
      datastore_id      = efi_disk.value.datastore_id
    }
  }

  initialization {
    datastore_id = var.default_datastore

    # DNS search domain + resolver, explicit: a guest that inherits the node's
    # resolvers keeps them forever (that drift broke docker-host DNS,
    # 2026-06-10). The resolver is the guest's own VLAN gateway, which forwards
    # the internal zone to the resolver fleet — listing fleet addresses would
    # go stale the same way on a renumber. New VMs only: lifecycle ignores dns.
    dynamic "dns" {
      for_each = var.domain != "" || each.value.ip_config.ipv4_gateway != null ? [1] : []
      content {
        domain  = var.domain != "" ? var.domain : null
        servers = each.value.ip_config.ipv4_gateway != null ? [each.value.ip_config.ipv4_gateway] : null
      }
    }

    dynamic "ip_config" {
      for_each = each.value.ip_config.ipv4_address != null || each.value.ip_config.ipv6_address != null ? [1] : []
      content {
        ipv4 {
          address = each.value.ip_config.ipv4_address
          gateway = each.value.ip_config.ipv4_gateway
        }

        dynamic "ipv6" {
          for_each = each.value.ip_config.ipv6_address != null ? [1] : []
          content {
            address = each.value.ip_config.ipv6_address
            gateway = each.value.ip_config.ipv6_gateway
          }
        }
      }
    }

    user_account {
      username = each.value.user_account.username
      password = each.value.user_account.password
      keys     = each.value.user_account.keys
    }

    vendor_data_file_id = try(var.ssh_ca_vendor_data_file_ids[each.value.node_name], null)
  }

  operating_system {
    type = each.value.os_type
  }

  # Timeout configurations - operation-level timeouts
  timeout_clone  = 1800 # 30 min - disk copy can be slow
  timeout_create = 1800 # 30 min - cloud-init execution
  # A migration moves the disks, so it scales with disk size: 150 GB does not
  # finish in 15 min on 1 GbE. An upper bound, not a delay — generous is free
  # on fast paths and prevents a half-migrated guest.
  timeout_migrate = 7200 # 2 h

  timeout_reboot      = 900 # 15 min - standard
  timeout_shutdown_vm = 900 # 15 min - standard
  timeout_start_vm    = 900 # 15 min - standard
  timeout_stop_vm     = 900 # 15 min - standard
}
