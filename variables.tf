variable "openbao_kv_mount" {
  description = "OpenBao KV v2 mount used by Terrakube workspaces"
  type        = string
  default     = "secret"
}

variable "openbao_object_storage_path" {
  description = "Native OpenBao KV path containing RustFS S3 endpoint and credentials"
  type        = string
  default     = "platform/object-storage"
}

variable "openbao_proxmox_path" {
  description = "Native OpenBao KV path containing Proxmox API and SSH credentials"
  type        = string
  default     = "infrastructure/proxmox"
}

variable "openbao_cloudflare_ingress_mount" {
  description = "Isolated OpenBao KV v2 mount for network-entry credentials: the Cloudflare Tunnel and Access token, and the tunnel connector token this plan writes (public-ingress.tf)"
  type        = string
  default     = "ext-critical-ingress"
}

variable "openbao_ingress_namespace" {
  description = "OpenBao namespace for ingress credentials, supplied by private platform config."
  type        = string
  default     = ""

  validation {
    condition     = local.public_ingress == null || length(trimspace(var.openbao_ingress_namespace)) > 0
    error_message = "The ingress namespace must come from private config when public ingress is enabled."
  }
}

variable "openbao_cloudflare_dns_mount" {
  description = "OpenBao KV v2 mount for DNS-only credentials: the Cloudflare token that edits records in the public zone (public-ingress.tf)"
  type        = string
  default     = "ext-dns"
}

variable "openbao_cloudflare_api_path" {
  description = "KV path, in each Cloudflare mount, of that mount's Cloudflare API token (field CLOUDFLARE_API_TOKEN)"
  type        = string
  default     = "cloudflare/public-ingress/rw"
}

variable "openbao_cloudflare_connector_path" {
  description = "KV path, in the ingress mount, the tunnel connector token (field TUNNEL_TOKEN) is written to, for the ingress hosts' cloudflared"
  type        = string
  default     = "cloudflare/tunnel-connector/rw"
}

variable "deployment_bucket" {
  description = "RustFS bucket containing private desired state"
  type        = string
  default     = "iac-inventory"
}

variable "deployment_key" {
  description = "RustFS object key containing private desired state"
  type        = string
  default     = "deployment.json"
}

variable "deployment_backend" {
  description = "Where the stored desired-state document is read from when no local file exists: \"kv\" (OpenBao KV) or \"s3\" (the object store)."
  type        = string
  default     = "kv"

  validation {
    condition     = contains(["kv", "s3"], var.deployment_backend)
    error_message = "deployment_backend must be \"kv\" or \"s3\"."
  }
}

variable "deployment_kv_mount" {
  description = "OpenBao KV v2 mount holding the desired-state document"
  type        = string
  default     = "config"
}

variable "deployment_kv_path" {
  description = "Path of the desired-state document in the KV mount; its `json` field holds the document"
  type        = string
  default     = "iac/deployment"
}

variable "deployment_file" {
  description = "Root-relative path to a local desired-state file, checked before the stored copy. Overridable so tftest can point it at a fixture without a real deployment.json in the working directory."
  type        = string
  default     = "deployment.json"
}

# Bakes the OpenBao SSH client CA into new guests' cloud-init vendor-data.
# Left at the default, this is a no-op.
variable "ssh_ca_trust_rollout_enabled" {
  description = "Bake OpenBao SSH-CA trust into new guests' cloud-init vendor-data via ssh-client-ca/config/ca (read on the workspace's own OpenBao identity)."
  type        = bool
  default     = false
}

variable "openbao_accept_quorum_loss_on_node_failure" {
  description = "Acknowledge that the planned OpenBao voter placement may not survive a one-node loss (cluster at or below Raft quorum). Only for a deliberate degraded maintenance window; default false. Passed through to the proxmox-stack voter-spread guard."
  type        = bool
  default     = false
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

variable "guest_groups" {
  description = "Groups whose guests this instance owns, except excluded_guest_groups. Null means every group."
  type        = list(string)
  default     = null
}

variable "excluded_guest_groups" {
  description = "Groups whose guests another instance owns. The full guest maps stay available for references."
  type        = list(string)
  default     = []
  nullable    = false
}

variable "manage_shared" {
  description = "Whether this module instance owns shared infrastructure resources."
  type        = bool
  default     = true
}

variable "manage_firewall" {
  description = "Whether this instance owns the security groups and the cluster and node firewall. Null means the same as manage_shared. The rules of a guest stay with the guest."
  type        = bool
  default     = null
}

variable "database_consumers" {
  description = "Non-secret database consumer catalog projection. Each cluster names a PostgreSQL guest key, and each source_area names a key in the deployment network_cidrs or isolated_networks map. Terrakube supplies this as TF_VAR_database_consumers; an empty list preserves the current firewall rules."
  type = list(object({
    name        = string
    cluster     = string
    source_area = string
  }))
  default = []

  validation {
    condition = alltrue([
      for consumer in var.database_consumers : can(regex("^[a-z_][a-z0-9_]{0,62}$", consumer.name))
    ])
    error_message = "Each database consumer name must match ^[a-z_][a-z0-9_]{0,62}$."
  }

  validation {
    condition     = length(distinct([for consumer in var.database_consumers : consumer.name])) == length(var.database_consumers)
    error_message = "Database consumer names must be unique."
  }
}
