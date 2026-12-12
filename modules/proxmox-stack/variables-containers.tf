# Container variables: LXC container definitions

variable "containers" {
  description = "Map of containers to create"
  type = map(object({
    vm_id = number
    # Omit to get the generated name (<app>-<vm_id>, local.guest_hostname_containers
    # in locals-guest-naming.tf); a declared value is kept as-is until its
    # rename wave. See docs/GUEST_NAMING.md.
    hostname    = optional(string)
    description = optional(string)

    # One-line board subtitle. Not `description`: that is placement rationale
    # and far too long for a link.
    summary = optional(string)

    tags    = optional(list(string), ["terraform", "container"])
    pool_id = optional(string)
    # OpenTofu state unit that owns the guest (deployment.schema.json guest_tier).
    tier = optional(string)

    # Service VLAN name (required). Selects the guest's subnet + 802.1Q tag:
    # IP = cidrhost(network_cidrs[vlan], vm_id) (unless ip_config.ipv4_address
    # pins a static address, or dhcp = true); NIC vlan_id = vlan_ids[vlan].
    # Must be a key in network_cidrs; a key ABSENT from vlan_ids yields an
    # UNTAGGED NIC (native VLAN, e.g. mgmt_native).
    vlan = string

    # DNS-first addressing: the guest takes its address by DHCP and is
    # referenced by FQDN everywhere; the default for ordinary guests. Set
    # false ONLY for network/critical guests, which pin ip_config.ipv4_address.
    # See docs/CONTAINER_SCHEMA.md.
    dhcp = optional(bool, false)

    # Node placement is REQUIRED; the former silent fallback to var.proxmox_node
    # hid skipped decisions. No default is inherited.
    node_name  = string
    cpu_vendor = optional(string)
    # Defaults to ha_replication_target != null; explicit values win.
    migrate = optional(bool)

    # Resource configuration
    cpu_cores        = optional(number, 2)
    memory_dedicated = optional(number, 512)
    memory_swap      = optional(number)

    # Storage
    root_disk = optional(object({
      datastore_id = optional(string)
      size         = optional(number, 16)
    }), {})

    # Mount points (additional volumes mounted into the container). Omit `size`
    # for a host-directory bind-mount; set it to allocate a managed volume.
    # `backup` defaults to TRUE here, inverting the provider's default.
    # See docs/CONTAINER_SCHEMA.md.
    mount_points = optional(list(object({
      volume = string
      size   = optional(string)
      path   = string
      backup = optional(bool, true)
      # Nullable (no default): main.tf derives read_only for the llm fabric's
      # models mount when this is unset, so null must stay distinguishable
      # from an explicit false. See local.llm_fast_container_ids and
      # var.llm_models_mount_path.
      read_only = optional(bool)
    })), [])

    # Host device nodes mapped into the container. Used by download-vpn for
    # /dev/net/tun so WireGuard can create the wg0 interface inside the LXC.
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
      # Extra ingress leg only; guarded in checks-ingress-vlan-legs.tf.
      vlan = optional(string)
    })), [{ name = "eth0", bridge = "vmbr0", firewall = true }])

    # Initialization
    ip_config = optional(object({
      ipv4_address = optional(string)
      ipv4_gateway = optional(string)
    }), {})

    # User account configuration
    user_account = optional(object({
      username = string
      password = string
      keys     = list(string)
    }))

    unprivileged            = optional(bool, false)
    protection              = optional(bool, false)
    os_type                 = optional(string, "debian")
    start_on_boot           = optional(bool, true)
    started                 = optional(bool, true)
    llm_gpu_engine_identity = optional(string)
    llm_gpu_accelerator     = optional(string)

    # Boot order override; lower starts first. Unset = VMID order.
    startup_order = optional(number)

    # Bare vztmpl filename on var.datastore_iso; null = the shared Debian
    # template. Pair with os_type = "nixos" for NixOS. SET-ONCE: template_file_id
    # is in the container module's ignore_changes; ct_templates.tf carries the rest.
    ct_template = optional(string)

    # OCI-image guests: runtime env and init command, kept across updates.
    environment_variables = optional(map(string))
    entrypoint            = optional(string)

    # HA opt-in; enrolling also accepts the relocation hazard imports.tf
    # documents. ha_affinity_group keeps members on separate nodes via a
    # proxmox_harule and is meaningful only with ha = true. See ha.tf.
    ha                = optional(bool, false)
    ha_affinity_group = optional(string)

    # The node holding this guest's pvesr replica, and so the ONLY node HA may
    # relocate it to on node loss. Unset = no replica; consumers must read that
    # as "not replicated", never as a default node. See docs/CONTAINER_SCHEMA.md.
    ha_replication_target = optional(string)

    # A guest whose loss stops other services; needs a replica (checks-critical-replica.tf).
    critical = optional(bool, false)

    # Ansible connection method published in ansible_inventory
    # (inventory_publish.tf). Every container defaults to the pct transport; a
    # no-op until an sshd-ready container is flipped to "ssh" after SSH-CA trust
    # is verified. Mirrors var.vms[k].ansible_connection (variables-vms.tf).
    ansible_connection = optional(string, "community.proxmox.proxmox_pct_remote")

    # LXC features: nesting=true for Docker in an unprivileged LXC; setting any
    # flag requires root@pam.
    features = optional(object({
      nesting = optional(bool, false)
      keyctl  = optional(bool, false)
      fuse    = optional(bool, false)
      mount   = optional(list(string), [])
    }), { nesting = false, keyctl = false, fuse = false, mount = [] })
  }))
  default = {}
}
