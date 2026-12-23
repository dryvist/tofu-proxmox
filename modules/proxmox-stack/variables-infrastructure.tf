# Infrastructure variables: environment identity and Proxmox host connectivity

variable "domain" {
  description = "Internal domain for FQDN resolution (e.g., example.com)"
  type        = string
  default     = ""
}

variable "external_ingress" {
  description = "Optional HTTP routes to non-Proxmox backends, keyed by ingress hostname, behind SSO unless sso = false. Existing explicit FQDN and alias first labels and the generated homarr route namespace are reserved."
  type = map(object({
    address = string
    port    = number
    # Same keys as every other row: Authelia, then public exposure
    # (ingress-public.tf). access = false needs sso = false.
    sso    = optional(bool, true)
    public = optional(bool, false)
    access = optional(bool, true)
    # The wall displays, which cannot log in, may open the route.
    kiosk = optional(bool, false)
  }))
  default = {}

  validation {
    condition     = length([for route in values(var.external_ingress) : route if route.sso]) == 0 ? true : contains([for route in local.ingress_base : route.name], "authelia")
    error_message = "External ingress with sso (the default) requires an assembled Authelia ingress route."
  }

  validation {
    condition = alltrue([
      for name, route in var.external_ingress :
      length(name) <= 63 && can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", name)) &&
      length(route.address) <= 253 && can(regex("^[a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])?(\\.[a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])?)*$", route.address)) &&
      route.port >= 1 && route.port <= 65535 && floor(route.port) == route.port &&
      name != "homarr" && !startswith(name, "homarr-") &&
      !contains(keys(local.ingress_services), name) &&
      !contains([for existing in local.ingress_base : existing.name], name) &&
      !contains([for existing in local.ingress_base : existing.hostname], name) &&
      !contains(flatten([for existing in local.ingress_base : [
        for host in concat([try(existing.fqdn, "")], try(existing.host_aliases, [])) : lower(split(".", host)[0])
      ]]), name)
    ])
    error_message = "External routes require unique DNS labels, a backend address, and an integer port from 1 to 65535."
  }
}

variable "proxmox_ingress" {
  description = "Optional private cluster ingress identity and workstation credential reference. The FQDN is independent of the node DNS domain."
  type = object({
    fqdn             = string
    aliases          = optional(list(string), [])
    credential_mount = string
    credential_path  = string
  })
  default = null

  validation {
    condition = var.proxmox_ingress == null ? true : alltrue([
      for name in concat([var.proxmox_ingress.fqdn], var.proxmox_ingress.aliases) :
      can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$", name))
    ]) && var.proxmox_ingress.credential_mount != "" && var.proxmox_ingress.credential_path != ""
    error_message = "Cluster ingress names must be DNS FQDNs and the credential mount/path must be non-empty."
  }
}

# Per-VLAN override of `domain`. Every VLAN's UniFi network carries its own DNS
# domain (tofu-unifi's per-network domain_name), and that is what the gateway
# actually answers a DHCP-first guest's FQDN under — `domain` alone is only
# correct for the VLANs whose network domain happens to equal the estate apex.
# Absent here for a VLAN means "use `domain`", so adding a VLAN never requires
# touching this map.
variable "network_domains" {
  description = "Map of VLAN name => DNS domain, for VLANs whose UniFi network domain differs from `domain`. Absent = use `domain`."
  type        = map(string)
  default     = {}
}

variable "environment" {
  description = "Environment name for resource tagging and organization"
  type        = string
  default     = "homelab"
}

variable "proxmox_node" {
  description = "The name of the Proxmox node to deploy resources on"
  type        = string
  default     = "proxmox-1"
}

variable "proxmox_user" {
  description = "The Proxmox login user for SSH and UI auth (bare user, no realm)"
  type        = string
}

variable "proxmox_ssh_private_key" {
  description = "Ephemeral SSH private key content for connecting to the Proxmox node"
  type        = string
  sensitive   = true
  ephemeral   = true
  validation {
    condition     = can(regex("^-----BEGIN", trimspace(var.proxmox_ssh_private_key)))
    error_message = "SSH private key must be PEM/OpenSSH private-key content."
  }
}

variable "proxmox_ssh_host" {
  description = "Hostname or IP for SSH access to the Proxmox node. Used by the acme-certificate module's null_resource provisioner to deliver issued certs to LXCs/VMs. Sourced from PROXMOX_VE_HOSTNAME via OpenBao/tofu."
  type        = string
  default     = ""
  ephemeral   = true
}

variable "inventory_bucket" {
  description = "RustFS bucket receiving the published Ansible inventory"
  type        = string
  default     = "iac-inventory"
}

variable "inventory_key" {
  description = "RustFS object key receiving the published Ansible inventory"
  type        = string
  default     = "ansible_inventory.json"
}

variable "inventory_kv_mount" {
  description = "OpenBao KV mount receiving the published Ansible inventory"
  type        = string
  default     = "config"
}

variable "inventory_kv_name" {
  description = "OpenBao KV v2 secret name receiving the published Ansible inventory"
  type        = string
  default     = "iac/proxmox"
}

variable "desired_state_etag" {
  description = "ETag of the desired-state object this inventory is rendered from. Published into the inventory so a consumer can tell whether the artifact it holds was built from the CURRENT desired state — an apply is the only thing that refreshes it. Empty disables the downstream check rather than failing it, so a store that returns no ETag degrades to today's behaviour."
  type        = string
  default     = ""
}

# Proxmox cluster nodes. Keyed by Proxmox node_name (e.g. "proxmox-1", "proxmox-2", "proxmox-3").
# Non-secret identity only — real management/BMC IPs live in private RustFS deployment object
# (see the rack_server_cluster module). A node with commissioned = false is
# declared but not yet installed: no workloads are placed on it and its
# node_storage is not applied until it is brought online.
# See deployment.json.example for a full example with multiple nodes.
variable "nodes" {
  description = "Proxmox cluster node inventory (non-secret identity), surfaced to ansible-proxmox via ansible_inventory."
  type = map(object({
    role         = string               # role label: node-1 | node-2 | node-3
    hardware     = optional(string)     # capability-shaped label, e.g. compact-node, standard-node, storage-node
    commissioned = optional(bool, true) # false = declared but not yet installed
    cpu_vendor   = optional(string)
    # Distinct from commissioned: an already-installed node can still be
    # temporarily ineligible for per-node ("DaemonSet-style") service
    # placement, e.g. mid storage-rebuild. Gates the root main.tf
    # per-node-service expansion (traefik_node_service_containers and future
    # services built on the same pattern); does not affect anything else a
    # commissioned node already runs.
    services_enabled = optional(bool, true)
    # Name this node carries in the inventory system of record, when it differs
    # from the key. Consumers match that system on name alone, so a node whose
    # record was created ahead of a rename needs the record's name published
    # here — otherwise the consumer creates a second record and strands the
    # first. Unset means the two already agree.
    #
    # Declaring it is what makes it survive: this type strips any attribute it
    # does not name, so an undeclared key would vanish between the deployment
    # object and ansible_inventory with no error.
    nautobot_device_name = optional(string)

    # Cluster ROLES this node plays, as opposed to `role` above, which is a
    # per-node label. Consumers that need "the node that does X" resolve it
    # here instead of carrying a node name of their own.
    #
    # This replaces a set of environment variables that named each node by a
    # positional ordinal. That indirection had two failure modes and hit both:
    # a value that drifted resolved to a placeholder and the consuming task
    # silently no-opped, and the ordinals outlived the naming scheme they were
    # derived from. Placement belongs in the desired state, once.
    #
    # `primary` is NOT set here — it is already `proxmox_node` at the top level
    # of the deployment object, and a second declaration of the same fact is a
    # drift source. Known values: "storage" (serves the bulk datasets other
    # nodes pull from).
    cluster_roles = optional(list(string), [])

    # Capability tags are the single node-level selector input consumed by
    # Ansible roles such as NVIDIA driver provisioning. Keep them alongside
    # guest tags in the published inventory so consumers derive groups from
    # desired state rather than maintaining host-name allowlists.
    tags = optional(list(string), [])

    # Physical RAM minus the host reserve, declared privately in MiB.
    memory_budget_mb = optional(number)

    # Largest single guest the node accepts (checks-node-headroom.tf): half the
    # node's cores and RAM under the headroom law. A node that omits it is not
    # checked. The 25% RAM reserve is memory_budget_mb above.
    guest_max = optional(object({
      cpu_cores = number
      memory_mb = number
    }))

    # Reviewed SSH host public key ("<type> <base64>") for this node. Published
    # through ansible_inventory so a consumer pins the node's identity from
    # declared state. Declared here for the same reason as nautobot_device_name:
    # this type strips any attribute it does not name.
    ssh_host_key = optional(string)
  }))
  default = {}

  validation {
    condition = alltrue([
      for n in values(var.nodes) : n.memory_budget_mb == null ? true : (
        n.memory_budget_mb > 0 && floor(n.memory_budget_mb) == n.memory_budget_mb
      )
    ])
    error_message = "nodes[*].memory_budget_mb must be a positive integer in MiB."
  }

  validation {
    condition = alltrue([
      for n in values(var.nodes) : n.guest_max == null ? true : (
        n.guest_max.cpu_cores >= 1 && n.guest_max.memory_mb >= 128 &&
        floor(n.guest_max.cpu_cores) == n.guest_max.cpu_cores && floor(n.guest_max.memory_mb) == n.guest_max.memory_mb
      )
    ])
    error_message = "nodes[*].guest_max needs whole numbers: cpu_cores >= 1 and memory_mb >= 128 (MiB)."
  }

  validation {
    condition = alltrue([
      for n in values(var.nodes) :
      n.ssh_host_key == null || can(regex("^(ssh-ed25519|ecdsa-sha2-nistp256|rsa-sha2-512|ssh-rsa) [A-Za-z0-9+/=]+$", n.ssh_host_key))
    ])
    error_message = "nodes[*].ssh_host_key must be a public key line of the form '<type> <base64>' (ssh-ed25519, ecdsa-sha2-nistp256, rsa-sha2-512 or ssh-rsa)."
  }
}

# SSH-CA guest trust (see ssh-ca-trust.tf). Left at the default this is a
# total no-op — no data source evaluated, no file rendered, no plan diff.
variable "ssh_ca_trust_rollout_enabled" {
  description = "Bake OpenBao SSH-CA trust into new guests' cloud-init vendor-data."
  type        = bool
  default     = false
}

variable "ssh_ca_trust_mount" {
  description = "OpenBao SSH secrets engine mount whose config/ca endpoint is read."
  type        = string
  default     = "ssh-client-ca"
}

variable "ssh_ca_trust_snippets_datastore_id" {
  description = "Datastore ID for the SSH-CA vendor-data cloud-init snippet (must support the snippets content type)."
  type        = string
  default     = "local"
}
