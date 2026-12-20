variable "vms" {
  description = "Map of VMs to create"
  type = map(object({
    vm_id       = number
    name        = string
    description = optional(string)
    tags        = optional(list(string), ["terraform"])
    pool_id     = optional(string)

    # Node configuration
    node_name = string

    # Null lets ha_replication_target select the default at the resource.
    migrate               = optional(bool)
    ha_replication_target = optional(string)

    # Resource configuration
    cpu_cores   = optional(number, 2)
    cpu_profile = optional(string, "standard")
    # cpu_type: "host" for single-node homelab stability (zero CPU emulation overhead)
    # VMs inherit all host CPU features. Not portable across different CPUs.
    cpu_type = optional(string, "host")
    # Proxmox CPU weight relative to other guests on a busy node (cgroup v2
    # range 1-10000); unset takes the cpu_profile weight from modules/guest-caps.
    cpu_units = optional(number)
    # Caps. Null takes the module default (cpu_limit = cpu_cores, 100 MB/s per NIC,
    # 15000 IOPS and 250 MB/s per disk and direction). 0 means "unlimited" to
    # Proxmox and is rejected.
    cpu_limit          = optional(number)
    network_rate_limit = optional(number)
    disk_iops          = optional(number)
    disk_mbps          = optional(number)
    memory_dedicated   = optional(number, 1024)
    memory_floating    = optional(number)
    # Enables reboot-free memory raises: PVE only skips the reboot on a
    # memory_dedicated increase when "memory" is in the hotplug set AND NUMA
    # is on (memory hotplug's own prerequisite). Defaults false so no
    # existing guest changes; enabling it on an existing VM is itself an
    # in-place update that only takes effect at that VM's next reboot.
    memory_hotplug = optional(bool, false)

    # false: apply a non-hotpluggable change without rebooting the guest.
    reboot_after_update = optional(bool, true)

    # Storage configuration
    boot_disk = optional(object({
      datastore_id = optional(string, "local-lvm")
      interface    = optional(string, "scsi0")
      size         = optional(number, 32)
      file_format  = optional(string, "raw")
      iothread     = optional(bool, true)
      ssd          = optional(bool, false)
      discard      = optional(string, "ignore")
      # false for a guest that carries no data worth a replica (e.g. an
      # ephemeral CI runner rebuilt every job) — otherwise every write
      # (image-build churn, docker cache) is pinned in replication
      # snapshots the guest will never be restored from.
      replicate = optional(bool, true)
    }), {})

    # Additional disks
    additional_disks = optional(list(object({
      datastore_id = string
      interface    = string
      size         = number
      file_format  = optional(string, "raw")
      iothread     = optional(bool, true)
      ssd          = optional(bool, false)
      discard      = optional(string, "ignore")
      replicate    = optional(bool, true)
    })), [])
    # Requires separate data storage when true; this flag does not alter the VM resource.
    stateful = optional(bool, false)

    # Network configuration
    network_interfaces = optional(list(object({
      bridge      = optional(string, "vmbr0")
      model       = optional(string, "virtio")
      vlan_id     = optional(number)
      firewall    = optional(bool, false)
      mac_address = optional(string)
    })), [{ bridge = "vmbr0" }])

    # Initialization
    ip_config = optional(object({
      ipv4_address = optional(string)
      ipv4_gateway = optional(string)
      ipv6_address = optional(string)
      ipv6_gateway = optional(string)
    }), {})

    # Cloud-init / OS configuration
    cdrom_file_id = optional(string)
    clone_template = optional(object({
      template_id = number
      # false = linked clone (copy-on-write). See the same field in
      # modules/proxmox-stack/variables-vms.tf for the trade-offs.
      full = optional(bool, true)
      # Node holding the template, when it differs from the target node. See
      # the same field in modules/proxmox-stack/variables-vms.tf. This type
      # must stay in step with that one: the value is passed through as a
      # whole object, so a field declared there and not here is silently
      # dropped rather than rejected.
      node_name = optional(string)
    }))
    user_account = object({
      username = string
      password = string
      keys     = list(string)
    })

    # Cloud-init user data
    cloud_init_user_data = optional(string)

    # Agent and features
    agent_enabled = optional(bool, true)
    protection    = optional(bool, false)

    # Operating system
    os_type = optional(string, "l26")
    # "seabios" or "ovmf". Windows 11+ requires "ovmf" (UEFI) alongside
    # tpm_state/efi_disk to pass hardware install checks.
    bios = optional(string, "seabios")
    # QEMU machine type, "q35" or "pc"; unset keeps the Proxmox default.
    machine = optional(string)

    # Display configuration
    vga_type = optional(string, "std")

    # Startup configuration
    on_boot = optional(bool, true)
    started = optional(bool, true)

    # Boot ORDER override; lower starts first. Unset keeps the VMID-derived
    # order above, so this is a no-op until a guest sets it. Ordering is PER
    # NODE — see docs/CONTAINER_SCHEMA.md.
    startup_order = optional(number)

    # Windows features
    tpm_state = optional(object({
      version      = optional(string, "v2.0")
      datastore_id = string
    }))
    efi_disk = optional(object({
      type              = optional(string, "4m")
      pre_enrolled_keys = optional(bool, false)
      datastore_id      = string
    }))

    # Boot a vendor-built disk image (e.g. an appliance OVA/qcow2) instead of
    # installing from cdrom_file_id or cloning clone_template. The module
    # downloads `url` onto the VM's own node as a PVE `import`-type volume,
    # then imports it as the boot disk (disk.import_from) at first creation.
    #
    # Mutually exclusive with clone_template — see the validation below.
    #
    # decompression_algorithm is limited by the provider's download_file
    # resource to gz | lzo | zst | bz2. It does NOT support xz, so a
    # .xz-compressed vendor image (e.g. Home Assistant OS's published qcow2.xz)
    # must be decompressed or recompressed to one of those before the url is
    # set here.
    disk_image = optional(object({
      url                     = string
      file_name               = string
      checksum                = optional(string)
      checksum_algorithm      = optional(string)
      decompression_algorithm = optional(string)
    }))

  }))
  default = {}

  validation {
    # Keep the supported profile names in step with modules/guest-caps.
    condition = alltrue([
      for k, v in var.vms : contains(["standard", "critical"], v.cpu_profile)
    ])
    error_message = "vms.<name>.cpu_profile must be one of standard or critical (modules/guest-caps)."
  }

  validation {
    condition = alltrue([
      for vm in values(var.vms) : !vm.stateful || length(vm.additional_disks) > 0
    ])
    error_message = format(
      "Stateful VMs must declare at least one additional disk separate from the OS disk. Missing disks: %s.",
      join(", ", [for name, vm in var.vms : name if vm.stateful && length(vm.additional_disks) == 0]),
    )
  }

  # VGA type is validated against allowed types
  # Allowed values: std, cirrus, vmware, qxl

  validation {
    condition = alltrue([
      for k, v in var.vms : v.cpu_limit == null || (v.cpu_limit > 0 && v.cpu_limit <= v.cpu_cores)
    ])
    error_message = "vms.<name>.cpu_limit must be above 0 and at most cpu_cores; 0 would remove the cap."
  }

  validation {
    condition = alltrue([
      for k, v in var.vms :
      alltrue([for cap in [v.network_rate_limit, v.disk_iops, v.disk_mbps] : cap == null || cap > 0])
    ])
    error_message = "vms.<name>.network_rate_limit, disk_iops and disk_mbps must be above 0; 0 would remove the cap."
  }

  validation {
    condition = alltrue([
      for k, v in var.vms :
      v.cpu_units == null || (floor(v.cpu_units) == v.cpu_units && v.cpu_units >= 1 && v.cpu_units <= 10000)
    ])
    error_message = "vms.<name>.cpu_units must be a whole number from 1 to 10000 — Proxmox's CPU weight range under cgroup v2."
  }

  validation {
    condition = alltrue([
      for k, v in var.vms : v.disk_image == null || v.clone_template == null
    ])
    error_message = "vms.<name>.disk_image and clone_template are mutually exclusive — a VM either clones a template or imports a vendor disk image, never both."
  }

  validation {
    condition = alltrue([
      for k, v in var.vms :
      v.disk_image == null || v.disk_image.decompression_algorithm == null ||
      contains(["gz", "lzo", "zst", "bz2"], v.disk_image.decompression_algorithm)
    ])
    error_message = "vms.<name>.disk_image.decompression_algorithm must be one of gz, lzo, zst, bz2 — the provider's download_file resource does not support xz."
  }
}

variable "domain" {
  description = "Internal domain for FQDN resolution (e.g., example.com)"
  type        = string
  default     = ""
}

variable "environment" {
  description = "Environment name for resource tagging"
  type        = string
  default     = "homelab"
}

variable "default_datastore" {
  description = "Default datastore for VM storage"
  type        = string
  default     = "local-zfs"
}

# Note: BPG provider authentication is read from PROXMOX_VE_* environment variables
# These module variables are not needed for provider auth

variable "proxmox_user" {
  description = "The Proxmox login user for SSH and UI auth (bare user, no realm)"
  type        = string
}

variable "proxmox_ssh_private_key" {
  description = "Ephemeral SSH private key content for connecting to the Proxmox node"
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "startup_delay" {
  description = "Delay in seconds after this tier starts before the next tier starts"
  type        = number
  default     = 10
}

variable "ssh_ca_vendor_data_file_ids" {
  description = "node_name -> cloud-init vendor-data snippet file id. A node with no entry leaves vendor_data_file_id null."
  type        = map(string)
  default     = {}
}
