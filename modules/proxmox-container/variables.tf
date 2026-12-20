variable "containers" {
  description = "Map of containers to create"
  type = map(object({
    vm_id     = number
    node_name = string
    # Null lets the target-aware default resolve in locals.tf.
    migrate               = optional(bool)
    ha_replication_target = optional(string)
    description           = optional(string)
    tags                  = optional(list(string), ["terraform", "container"])
    pool_id               = optional(string)

    # Container specific
    hostname         = string
    template_file_id = string
    os_type          = optional(string, "debian")

    # Runtime environment variables for the container init process.
    environment_variables = optional(map(string))

    # OCI-image guests: the image init command. Proxmox copies it from the image
    # at create, so an update that leaves it unset clears it.
    entrypoint = optional(string)

    # Resource configuration
    cpu_cores        = optional(number, 1)
    cpu_profile      = optional(string, "standard")
    memory_dedicated = optional(number, 512)
    memory_swap      = optional(number)
    # Null cpu_limit resolves to the profile-adjusted core count; null cpu_units
    # takes the cpu_profile weight from modules/guest-caps. network_rate_limit
    # (MB/s per NIC) is opt-in: null leaves the NIC uncapped, and setting it
    # reboots a running container. An explicit 0 is rejected.
    cpu_limit          = optional(number)
    cpu_units          = optional(number)
    network_rate_limit = optional(number)

    # Storage
    # Requires a mount point when true; this flag does not alter the container resource.
    stateful = optional(bool, false)
    root_disk = optional(object({
      datastore_id = optional(string)
      size         = optional(number, 8)
    }), {})

    # Mount points
    # `size` is optional: omit it for host-directory bind-mounts (volume is a
    # host path like "/example-pool/media"), set it to allocate a new managed volume.
    # `backup` defaults to true, inverting the provider's default of false —
    # a data mount excluded from backups produces an archive holding only the
    # rootfs, and the backup job still reports success.
    mount_points = optional(list(object({
      volume = string
      size   = optional(string)
      path   = string
      backup = optional(bool, true)
      # Mounts the path read-only inside the guest (pct's `ro=1`). A guest that
      # must never write to a shared dataset — e.g. model weights the llama_cpp
      # role asserts are read-only — sets this rather than relying on the
      # source dataset's own permissions, which the guest's root can still
      # remount rw from inside.
      read_only = optional(bool, false)
    })), [])

    # Device passthrough (e.g. /dev/net/tun for WireGuard inside an LXC).
    # Each entry maps a host device node into the container. `mode` is a
    # 4-digit octal string (e.g. "0666"). Requires root@pam-capable auth.
    device_passthrough = optional(list(object({
      path       = string
      mode       = optional(string)
      uid        = optional(number)
      gid        = optional(number)
      deny_write = optional(bool)
    })), [])

    # Network
    network_interfaces = optional(list(object({
      name     = optional(string, "eth0")
      bridge   = optional(string, "vmbr0")
      firewall = optional(bool, true)
      # The root module resolves this name through network_cidrs and vlan_ids;
      # null keeps the container's primary VLAN.
      vlan = optional(string)
      # Explicit host number inside the NIC's VLAN CIDR for a static extra leg.
      host_octet = optional(number)
      vlan_id    = optional(number)
      # Deterministic MAC for DHCP-first guests (set by the root module from
      # local.container_mac). Null for static guests, so the provider keeps
      # auto-generating their MAC and existing containers are not disrupted.
      mac_address = optional(string)
      # Host runs DHCP for the interface (PVE 9.1+): OCI app images carry no DHCP
      # client. Null leaves existing interfaces untouched.
      host_managed = optional(bool)
    })), [{ name = "eth0", bridge = "vmbr0", firewall = true }])

    # Initialization
    ip_config = optional(object({
      ipv4_address = optional(string)
      ipv4_gateway = optional(string)
    }), {})

    # Ordered IPv4 configuration, one entry per network interface. Null keeps
    # compatibility with callers that still provide the original single block.
    ip_configs = optional(list(object({
      ipv4_address = optional(string)
      ipv4_gateway = optional(string)
    })))

    user_account = optional(object({
      password = optional(string, "")
      keys     = optional(list(string), [])
    }), {})

    # Features
    unprivileged  = optional(bool, false)
    protection    = optional(bool, false)
    start_on_boot = optional(bool, true)
    # Runtime lifecycle is managed only for the explicitly engine-identified GPU pair.
    started                 = optional(bool, true)
    llm_gpu_engine_identity = optional(string)

    # Boot ORDER override; lower starts first. Unset keeps the VMID-derived
    # order in modules/proxmox-container/main.tf, so this is a no-op until a
    # guest sets it. See docs/CONTAINER_SCHEMA.md.
    startup_order = optional(number)

    # LXC features (nesting required for Docker-in-LXC)
    features = optional(object({
      nesting = optional(bool, true)
      keyctl  = optional(bool, false)
      fuse    = optional(bool, false)
      mount   = optional(list(string), [])
    }), { nesting = true, keyctl = false, fuse = false, mount = [] })
  }))
  default = {}

  validation {
    # Keep the supported profile names in step with modules/guest-caps.
    condition = alltrue([
      for k, v in var.containers : contains(["standard", "critical"], v.cpu_profile)
    ])
    error_message = "containers.<name>.cpu_profile must be one of standard or critical (modules/guest-caps)."
  }

  validation {
    condition = alltrue([
      for container in values(var.containers) : !container.stateful || length(container.mount_points) > 0
    ])
    error_message = format(
      "Stateful containers must declare at least one mount point separate from the root disk. Missing mounts: %s.",
      join(", ", [for name, container in var.containers : name if container.stateful && length(container.mount_points) == 0]),
    )
  }

  validation {
    condition = alltrue([
      for k, v in var.containers : v.cpu_limit == null || (v.cpu_limit > 0 && v.cpu_limit <= v.cpu_cores)
    ])
    error_message = "containers.<name>.cpu_limit must be above 0 and at most cpu_cores; 0 would remove the cap."
  }

  validation {
    condition = alltrue([
      for k, v in var.containers :
      v.cpu_units == null || (floor(v.cpu_units) == v.cpu_units && v.cpu_units >= 1 && v.cpu_units <= 10000)
    ])
    error_message = "containers.<name>.cpu_units must be a whole number from 1 to 10000 (Proxmox CPU weight under cgroup v2)."
  }

  validation {
    condition = alltrue([
      for k, v in var.containers : v.network_rate_limit == null || v.network_rate_limit > 0
    ])
    error_message = "containers.<name>.network_rate_limit must be above 0 MB/s; 0 would remove the cap."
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
  description = "Default datastore for container storage (passed from root module)"
  type        = string
  default     = "local-zfs"
}

variable "startup_delay" {
  description = "Delay in seconds after this tier starts before the next tier starts"
  type        = number
  default     = 10
}
