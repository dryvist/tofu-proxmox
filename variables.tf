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

variable "openbao_cloudflare_mount" {
  description = "OpenBao KV v2 mount holding the public ingress Cloudflare credentials (public-ingress.tf)"
  type        = string
  default     = "ext-critical"
}

variable "openbao_cloudflare_api_path" {
  description = "KV path of the Cloudflare API token (field CLOUDFLARE_API_TOKEN) the public ingress plan reads"
  type        = string
  default     = "cloudflare/public-ingress/rw"
}

variable "openbao_cloudflare_connector_path" {
  description = "KV path the tunnel connector token (field TUNNEL_TOKEN) is written to, for the ingress hosts' cloudflared"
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

variable "deployment_file" {
  description = "Root-relative path to a local desired-state file, checked before the RustFS fallback. Overridable so tftest can point it at a fixture without a real deployment.json in the working directory."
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
