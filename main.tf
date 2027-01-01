terraform {
  required_version = ">= 1.11"

  # organization and hostname are intentionally omitted: OpenTofu reads them
  # from TF_CLOUD_ORGANIZATION / TF_CLOUD_HOSTNAME so this file carries no
  # environment-specific value.
  cloud {
    workspaces {
    }
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.30.0"
    }
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.126.0"
    }
    vault = {
      source  = "hashicorp/vault"
      version = "~> 5.10"
    }
  }
}

# Terrakube supplies a short-lived OpenBao token through its native workload
# identity integration. No AppRole secret or long-lived token is stored in the
# workspace.
provider "vault" {
  skip_child_token = true
}

provider "vault" {
  alias            = "ingress"
  namespace        = var.openbao_ingress_namespace
  skip_child_token = true
}

ephemeral "vault_kv_secret_v2" "object_storage" {
  mount = var.openbao_kv_mount
  name  = var.openbao_object_storage_path
}

ephemeral "vault_kv_secret_v2" "proxmox" {
  mount = var.openbao_kv_mount
  name  = var.openbao_proxmox_path
}

provider "aws" {
  region                      = ephemeral.vault_kv_secret_v2.object_storage.data.S3_REGION
  access_key                  = ephemeral.vault_kv_secret_v2.object_storage.data.S3_ACCESS_KEY_ID
  secret_key                  = ephemeral.vault_kv_secret_v2.object_storage.data.S3_SECRET_ACCESS_KEY
  s3_use_path_style           = true
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_region_validation      = true
  skip_requesting_account_id  = true

  endpoints {
    s3 = ephemeral.vault_kv_secret_v2.object_storage.data.S3_ENDPOINT
  }
}

provider "proxmox" {
  endpoint  = ephemeral.vault_kv_secret_v2.proxmox.data.PROXMOX_VE_ENDPOINT
  api_token = ephemeral.vault_kv_secret_v2.proxmox.data.PROXMOX_VE_API_TOKEN
  insecure  = lower(ephemeral.vault_kv_secret_v2.proxmox.data.PROXMOX_VE_INSECURE) == "true"

  ssh {
    agent       = false
    username    = local.deployment.proxmox_user
    private_key = ephemeral.vault_kv_secret_v2.proxmox.data.PROXMOX_SSH_PRIVATE_KEY
  }
}

module "homelab" {
  source = "./modules/homelab"

  proxmox_ssh_host        = ephemeral.vault_kv_secret_v2.proxmox.data.PROXMOX_VE_HOSTNAME
  proxmox_ssh_private_key = ephemeral.vault_kv_secret_v2.proxmox.data.PROXMOX_SSH_PRIVATE_KEY

  guest_groups          = var.guest_groups
  excluded_guest_groups = var.excluded_guest_groups
  manage_shared         = var.manage_shared
  manage_firewall       = var.manage_firewall

  database_consumers                         = var.database_consumers
  deployment_bucket                          = var.deployment_bucket
  deployment_key                             = var.deployment_key
  deployment_backend                         = var.deployment_backend
  deployment_kv_mount                        = var.deployment_kv_mount
  deployment_kv_path                         = var.deployment_kv_path
  deployment_file                            = var.deployment_file
  ssh_ca_trust_rollout_enabled               = var.ssh_ca_trust_rollout_enabled
  openbao_accept_quorum_loss_on_node_failure = var.openbao_accept_quorum_loss_on_node_failure
  inventory_bucket                           = var.inventory_bucket
  inventory_key                              = var.inventory_key
  inventory_kv_mount                         = var.inventory_kv_mount
  inventory_kv_name                          = var.inventory_kv_name
}

locals {
  deployment = module.homelab.deployment
  containers = module.homelab.containers_desired
}
