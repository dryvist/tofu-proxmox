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
      # Optional additional VLAN leg. The first NIC uses the container vlan;
      # non-null values are for ingress-only extra legs.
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

  validation {
    condition = alltrue([
      for k, v in var.containers : v.vm_id >= 100 && v.vm_id <= 999999999
    ])
    error_message = "Container IDs must be between 100 and 999999999."
  }

  validation {
    condition = alltrue([
      for k, v in var.containers : v.cpu_cores >= 1 && v.cpu_cores <= 32
    ])
    error_message = "Container CPU cores must be between 1 and 32."
  }

  validation {
    condition = alltrue([
      for k, v in var.containers : v.memory_dedicated >= 64 && v.memory_dedicated <= 65536
    ])
    error_message = "Container memory must be between 64 MB and 64 GB."
  }

  validation {
    condition = alltrue([
      for k, v in var.containers : v.memory_dedicated >= 4096
      if contains(coalesce(try(v.tags, null), []), "llm-router")
    ])
    error_message = "Containers tagged 'llm-router' require at least 4096 MB of dedicated memory."
  }

  validation {
    condition = alltrue([
      for k, v in var.containers : (
        try(v.network_interfaces[0].vlan, null) == null &&
        alltrue([
          for index, ni in v.network_interfaces : (
            contains(coalesce(try(v.tags, null), []), "ingress") &&
            contains(keys(var.network_cidrs), ni.vlan) &&
            contains(keys(var.vlan_ids), ni.vlan)
          )
          if index > 0 && ni.vlan != null
        ])
      )
    ])
    error_message = "The first network interface must omit vlan; additional VLAN interfaces require the ingress tag and a vlan key present in network_cidrs and vlan_ids."
  }

  # A static guest must actually declare its address. dhcp = false with no
  # ipv4_address falls through to the vm_id-derived cidrhost() branch, which
  # silently produces a wrong (or out-of-range) address for any guest carrying
  # a positional 6-digit VMID. The inverse of the old rule here demanded a
  # hand-picked octet from every LEASED guest — exactly backwards: leases need
  # no declaration, static addresses do.
  validation {
    condition = alltrue([
      for k, v in var.containers :
      try(v.ip_config.ipv4_address, null) != null || v.vm_id <= 254
      if !try(v.dhcp, false)
    ])
    error_message = "A static container (dhcp = false) with a positional VMID above 254 must pin ip_config.ipv4_address — the vm_id-derived fallback cannot express it. Static addressing is reserved for network/critical guests; everything else should take dhcp = true and a pool lease."
  }

  # An AI runner/agent guest runs a coding agent in permission-skipping mode, so
  # the container firewall is the ONLY safety control. Its egress profile is
  # selected by tag; the firewall module's per-profile maps are built by filtering
  # on that tag, so a MISSING or MISSPELLED profile tag silently matches no map
  # and the guest comes up with no firewall options or rules. That failure mode
  # is invisible in a plan diff, so this is a hard error: every ai-runner-tagged
  # guest must carry exactly one known profile tag.
  validation {
    condition = alltrue([
      for k, v in var.containers : length(setintersection(
        toset(coalesce(try(v.tags, null), [])),
        toset(["ai-github", "ai-terrakube", "ai-full-net", "ai-proxied"]),
      )) == 1
      if contains(coalesce(try(v.tags, null), []), "ai-runner")
    ])
    error_message = "Every container tagged 'ai-runner' must carry exactly one egress-profile tag from: ai-github, ai-terrakube, ai-full-net, ai-proxied. A missing or misspelled profile tag would leave the agent guest with NO firewall; two would attach conflicting rule sets."
  }

  # Hermes-specific tags rely on hermes-agent to select shared firewall resources.
  validation {
    condition = alltrue([
      for k, v in var.containers :
      contains(coalesce(try(v.tags, null), []), "hermes-agent")
      if length(setintersection(
        toset(coalesce(try(v.tags, null), [])),
        toset(["hermes-donna", "hermes-pepper", "hermes-isolated"]),
      )) > 0
    ])
    error_message = "Every container tagged 'hermes-donna', 'hermes-pepper' or 'hermes-isolated' must also carry the 'hermes-agent' tag to select its firewall resources."
  }

  # App-dependency tags on the agent guests. Unlike the two checks above these do
  # not gate a firewall map — they record what the guest's converge installs or
  # calls, including services that live outside the container, and are the
  # inventory answer to "which guests have Chromium" / "which break if the
  # extraction service is down". Enforced for the same reason as the firewall
  # tags: an agent guest missing 'chromium' is not a plan diff anyone would
  # notice, and the symptom (an agent reporting pages it never read) surfaces far
  # downstream. Pepper and isolated guests are the exception: their converge
  # installs no browser and calls neither service, so they carry none.
  validation {
    condition = alltrue([
      for k, v in var.containers : length(
        length(setintersection(toset(coalesce(try(v.tags, null), [])), toset(["hermes-pepper", "hermes-isolated"]))) > 0
        ? setintersection(toset(["chromium", "hindsight-client", "firecrawl-client"]), toset(coalesce(try(v.tags, null), [])))
        : setsubtract(toset(["chromium", "hindsight-client", "firecrawl-client"]), toset(coalesce(try(v.tags, null), [])))
      ) == 0
      if contains(coalesce(try(v.tags, null), []), "hermes-agent")
    ])
    error_message = "Every container tagged 'hermes-agent' must also carry 'chromium', 'hindsight-client' and 'firecrawl-client'; one tagged 'hermes-pepper' or 'hermes-isolated' must carry none of them. These name the app dependencies the agent converge installs or calls — the browser on the guest, and the memory and extraction services off it. Note the -client suffixes are load-bearing: a bare 'hindsight' or 'firecrawl' tag would put the agent guest into that SERVICE's firewall map and treat it as a server instance."
  }

  # Proxmox stores startup order as a positive integer; 0 and fractions are
  # silently coerced, which would reorder a guest without saying so.
  validation {
    condition = alltrue([
      for name, c in var.containers :
      c.startup_order == null || (c.startup_order >= 1 && floor(c.startup_order) == c.startup_order)
    ])
    error_message = "containers.<name>.startup_order must be a positive whole number (lower starts first), or unset to keep the VMID-derived order."
  }

  validation {
    condition = !anytrue([
      for c in values(var.containers) : try(contains(c.tags, "agentgateway"), false)
      ]) || alltrue([
      for k in ["agentgateway", "agentgateway-2"] :
      try(contains(var.containers[k].tags, "agentgateway"), false)
    ])
    error_message = "Tagged ingress requires both selected keys tagged 'agentgateway'."
  }
}
