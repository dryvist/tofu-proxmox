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

variable "proxmox_ssh_host" {
  description = "Hostname or IP for SSH access to the Proxmox node."
  type        = string
  ephemeral   = true
}

variable "proxmox_ssh_private_key" {
  description = "Ephemeral SSH private key content for connecting to the Proxmox node"
  type        = string
  sensitive   = true
  ephemeral   = true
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
