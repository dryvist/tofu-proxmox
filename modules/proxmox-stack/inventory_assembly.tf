# Assembly of the Ansible inventory value.
#
# Split out of inventory_publish.tf, which holds the aws_s3_object that uploads
# it. The two were one file until the assembly grew past the repository's 12 KB
# per-file gate; the split is purely physical, since a local is module-scoped
# regardless of which file declares it. Keeping the assembly separate from the
# publish boundary also keeps a diff to the inventory *shape* readable on its
# own.
#
# Consumed by output.ansible_inventory and by aws_s3_object.ansible_inventory
# (a resource cannot reference an output, which is why this is a local).

locals {
  cache_proxy_containers = {
    for name, container in local.inventory_containers : name => container
    if contains(container.tags, "apt-cache")
  }

  cache_proxy_fqdns = sort([
    for container in values(local.cache_proxy_containers) : container.fqdn
  ])

  # shortcut: DHCP FQDNs are not valid firewall destinations, so Pepper can
  # reach other guests on the cache guests' VLANs at these ports. Replace this
  # with guest-specific aliases or IP sets once they can track DHCP identities.
  cache_proxy_firewall_destinations = nonsensitive(sort(distinct([
    for name in keys(local.cache_proxy_containers) : var.network_cidrs[var.containers[name].vlan]
  ])))
  image_cache_firewall_destinations = nonsensitive(sort(distinct([
    for name, container in local.inventory_containers : var.network_cidrs[var.containers[name].vlan]
    if contains(container.tags, "registry")
  ])))

  # The inventory value, shared by output.ansible_inventory and the publish
  # resource below (a resource cannot reference an output, so this lives here).
  ansible_inventory = {
    # Contract version of this published artifact. Consumers read this to
    # confirm they understand the emitted shape. Additive keys bump the minor
    # version; breaking key-set changes bump the major version.
    #
    # This comment used to say the homelab-contracts JSON schema "gates the
    # publish". It does not, and believing so is dangerous. That repo's CI runs
    # check-jsonschema against its own checked-in examples/ansible_inventory.json
    # and never against the real artifact, and nothing here validates the
    # publish at plan or apply time. Its $defs/container is
    # additionalProperties:false while omitting cpu_cores/memory_mb/disk_gb,
    # which this has emitted for some time -- that mismatch has never failed
    # anything precisely because the schema never meets the artifact.
    #
    # The schema that DOES run against real output is consumer-side
    # (ansible-proxmox-apps tests/inventory_load/tofu_inventory.schema.json) and
    # is additionalProperties:true, which is why an added key is safe here.
    schema_version = "2.10.0"
    # Which desired state this came from — see the variables' own descriptions.
    desired_state = {
      etag = var.desired_state_etag
    }
    llm_gpu_engine = var.llm_gpu_engine
    # LXC Containers - using proxmox_pct_remote connection
    containers = local.inventory_containers
    # Per-container agent roster (agents.tf).
    agents = local.agents
    # Non-secret workstation identities supplied by deployment.json.
    workstations = var.workstations
    # Shared cache URLs, derived once from capability-tagged guest FQDNs.
    # Every Ansible consumer reads this list; cache membership and preference
    # order stay owned by the published inventory.
    cache_proxy_urls = {
      for cache, port in {
        apt_cache  = local.pipeline_constants.service_ports.apt_cacher_ng
        pypi_cache = local.pipeline_constants.service_ports.pypi_cache
        npm_cache  = local.pipeline_constants.service_ports.npm_cache
        raw_cache  = local.pipeline_constants.service_ports.raw_cache
        } : cache => [
        for fqdn in local.cache_proxy_fqdns : "http://${fqdn}:${port}"
      ]
    }
    git_mirror_urls = length(local.git_mirror_container_ids) == 0 ? {} : {
      public = "https://git-mirror.${var.domain}/public"
      all    = "https://git-mirror-all.${var.domain}/all"
    }
    # Regular VMs - using SSH connection
    # DRY: static VMs advertise their vm_id-derived IP; DHCP-first VMs advertise
    # their FQDN (local.vm_address) with a lease-stabilizing deterministic MAC,
    # exactly like the containers block above — and, also like that block, every
    # VM publishes its MAC so a static one can still be named downstream.
    vms = local.inventory_vms
    # Docker VMs - filtered subset of VMs with "docker" tag
    docker_vms = local.inventory_docker_vms
    # Splunk VM - dedicated Docker host with SSH connection
    splunk_vm = local.splunk_vm_in_scope ? {
      splunk = {
        vmid               = module.splunk_vm[0].vm_id
        hostname           = module.splunk_vm[0].name
        ip                 = module.splunk_vm[0].ip_address # CIDR already stripped in module output
        node               = var.splunk_node_name
        ansible_connection = "ssh"
        # Sized from its own variables -- this guest is built by a dedicated
        # module, not from var.vms. disk_gb is the BOOT disk: the tiered data
        # disks are published separately under splunk_storage, and Nautobot's
        # `disk` is a single number, so summing them would disagree with what
        # the guest calls its disk.
        cpu_cores = var.splunk_cpu_cores
        memory_mb = var.splunk_memory
        disk_gb   = var.splunk_boot_disk_size
        # Every disk with the volume name Proxmox assigned. splunk_storage below
        # is DECLARED shape only (it is literally var.tiered_disks) and carries
        # no volume name, so nothing downstream could build this guest's dataset
        # paths. That gap is why pve-w1700's sanoid policy names
        # `rpool/data/vm-200-disk-0` and `-disk-2` LITERALLY -- the exact
        # hardcoding that silently rotted on the other node's guests.
        disks = module.splunk_vm[0].disks
      }
    } : {}
    # Splunk tiered storage - one {datastore_id, disk_interface, size_gb} per tier
    # (fast-splunk hot/warm, bulk-splunk cold). Kept as its own top-level key
    # rather than nested under splunk_vm, which is typed against the shared vm
    # schema. ansible-splunk maps its volume stanzas onto these disks.
    splunk_storage = !local.splunk_vm_in_scope ? {} : {
      for tier, d in module.splunk_vm[0].tiered_disks : tier => {
        datastore_id   = d.datastore_id
        disk_interface = d.interface
        size_gb        = d.size
      }
    }
    # Pipeline constants - service and syslog port definitions
    constants = local.pipeline_constants
    # Traefik ingress route table - one {name, ip, port} per fronted service UI.
    # The ansible-proxmox-apps traefik + technitium_dns roles derive their routers
    # and DNS aliases from this single source instead of hand-listing hosts.
    ingress = local.ingress
    # Public domain and the loopback entrypoint the tunnel forwards to
    # (ingress-public.tf). null when nothing is published.
    public_ingress = var.public_ingress
    workstation_connections = var.proxmox_ingress == null || length(local.proxmox_ui_backends) == 0 ? {} : {
      proxman = {
        url              = "https://${var.proxmox_ingress.fqdn}"
        type             = "pve"
        auth_method      = "traditional"
        credential_mount = var.proxmox_ingress.credential_mount
        credential_path  = var.proxmox_ingress.credential_path
      }
    }
    # Ingress HA: the keepalived VRRP virtual IP every fronted service DNS record
    # points at, and the list of ingress-instance addresses (keepalived
    # unicast_peer members). Empty vip + <2 hosts => the keepalived role no-ops,
    # so a single-ingress or partial deployment stays valid.
    ingress_vip          = local.ingress_vip
    ingress_hosts        = local.ingress_hosts
    ingress_vips_by_vlan = local.ingress_vips_by_vlan
    ingress_legs         = local.ingress_legs
    # Host-level NAS service config - consumed by ansible-proxmox to provision ZFS dataset + Samba
    # Cluster node inventory (non-secret identity) - ansible-proxmox targets hosts and
    # skips nodes where commissioned = false.
    nodes = {
      for node, cfg in var.nodes : node => {
        for key, value in cfg : key => value
        if key != "guest_max" && (key != "memory_budget_mb" || value != null)
      }
    }

    # The cluster's primary node, by name. Published because consumers need
    # "which node is primary" and previously answered it from an environment
    # variable naming the node by a positional ordinal — an indirection that
    # resolved to a placeholder when it drifted, silently. This is the same
    # value the rest of this module already treats as authoritative, so there
    # is one declaration of the fact, not two.
    proxmox_node = var.proxmox_node
    # The Proxmox login user (no realm) for SSH/UI auth — the single source
    # every consumer (this module's SSH connections and ansible-proxmox) reads,
    # instead of each declaring its own default.
    proxmox_user = var.proxmox_user
    # Per-node ZFS storage to provision (pools/datasets/quotas) - ansible-proxmox creates
    # and registers these; Terraform only references the datastore by id on disks.
    node_storage = var.node_storage
    # Subnets a VDI guest keeps reaching over its own LAN rather than through a
    # VPN client running inside it. Resolved from var.vdi_preserved_vlans against
    # network_cidrs so no subnet is ever written down twice; see that variable for
    # why this is a short opt-in list and not every VLAN. Empty = feature off.
    #
    # nonsensitive() is the same call locals-vm-network.tf already makes for every
    # guest address derived from this map: the inventory publishes those addresses,
    # so the subnets they sit in are not independently secret. It is scoped to the
    # listed keys, so the rest of network_cidrs stays out of the artifact.
    vdi_preserved_cidrs = [
      for vlan in var.vdi_preserved_vlans : nonsensitive(var.network_cidrs[vlan])
    ]
    # Subnets of the VLANs listed in var.inventory_published_vlans, keyed by VLAN,
    # for consumers that bound access by subnet. Same nonsensitive() reasoning as
    # vdi_preserved_cidrs above, and likewise scoped to the listed keys so the rest
    # of network_cidrs stays out of the artifact. A listed key absent from
    # network_cidrs is omitted, so a consumer that needs it fails closed.
    vlan_cidrs = {
      for vlan in var.inventory_published_vlans : vlan => nonsensitive(var.network_cidrs[vlan])
      if nonsensitive(contains(keys(var.network_cidrs), vlan))
    }
    # Every Hermes agent's OpenAI-compatible endpoint, so ONE Open WebUI can be
    # the single pane over every agent. Assembled in locals-hermes-routes.tf
    # (12 KB file-size gate); see there for the contract and why it is derived.
    hermes_agents = local.hermes_agents_inventory
    # Domain for FQDN resolution (e.g., example.com)
    domain = var.domain
    # Base LXC appliance template every container is created from. Published so
    # ansible-proxmox can ensure it is present on each node's local storage
    # instead of re-declaring the filename in its own defaults. Both sides read
    # deployment.json through this key, so bumping the base image is one edit
    # there rather than two edits kept in sync by a comment.
    ct_template = var.proxmox_ct_template_debian
  }
}
