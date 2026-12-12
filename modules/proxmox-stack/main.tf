terraform {
  required_version = ">= 1.11"
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.125.2"
    }
    # Publishes ansible_inventory to homelab RustFS (inventory_publish.tf).
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "4.4.2"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
    null = {
      source  = "hashicorp/null"
      version = "~> 3.2"
    }
  }
}

# Local variables for cloud-init files
locals {
  ansible_cloud_init = file(startswith(var.ansible_cloud_init_file, "/") ? var.ansible_cloud_init_file : "${path.module}/../../${var.ansible_cloud_init_file}")
}

# Storage module - manages datastores# Terraform Proxmox Configuration
# trigger terrakube apply
module "storage" {
  count  = var.manage_shared ? 1 : 0
  source = "../storage"

  node_name   = var.proxmox_node
  datastores  = var.datastores
  environment = var.environment
}

# Pool module - manages resource pools
module "pools" {
  count  = var.manage_shared ? 1 : 0
  source = "../proxmox-pool"

  pools       = var.pools
  environment = var.environment
}

# VM module - creates and manages virtual machines
module "vms" {
  source = "../proxmox-vm"

  vms = {
    for k, v in local.tier_vms : k => merge(v, {
      # GENERATED unless declared — see locals-guest-naming.tf.
      name           = local.guest_hostname_vms[k]
      node_name      = v.node_name
      cdrom_file_id  = v.cdrom_file_id
      tpm_state      = v.tpm_state
      efi_disk       = v.efi_disk
      clone_template = v.clone_template
      disk_image     = v.disk_image
      # DRY: IP/gateway derived from the VM's VLAN CIDR + vm_id (see locals.tf).
      ip_config = {
        ipv4_address = local.vm_ipv4[k]
        ipv4_gateway = local.vm_gateway[k]
      }
      # NIC onto the VM's service VLAN; DHCP-first VMs get a deterministic MAC
      # (local.vm_mac) so the lease survives a rebuild, same pattern as containers.
      network_interfaces = [
        for ni in v.network_interfaces : merge(ni, {
          vlan_id     = lookup(var.vlan_ids, v.vlan, null)
          mac_address = try(v.dhcp, false) ? local.vm_mac[k] : null
        })
      ]
      user_account = v.user_account != null ? {
        username = v.user_account.username
        password = v.user_account.password
        keys     = [trimspace(var.vm_ssh_public_key)]
      } : null
      # Override cloud-init for ansible VM to use external file
      cloud_init_user_data = k == "ansible" ? local.ansible_cloud_init : v.cloud_init_user_data
    })
  }

  environment       = var.environment
  default_datastore = var.datastore_default
  domain            = var.domain

  # See ssh-ca-trust.tf — empty map (the default) is a total no-op.
  ssh_ca_vendor_data_file_ids = local.ssh_ca_vendor_data_file_ids

  # SSH credentials for provisioners (BPG provider reads auth from PROXMOX_VE_* env vars)
  proxmox_user            = var.proxmox_user
  proxmox_ssh_private_key = var.proxmox_ssh_private_key

  depends_on = [
    module.pools,
    proxmox_download_file.virtio_iso,
    proxmox_download_file.win10_iso,
    proxmox_download_file.win11_iso,
    proxmox_download_file.win25_iso
  ]
}

# Container module - creates and manages containers (optional)
# DRY: IPs are derived from vm_id unless explicitly specified
module "containers" {
  count  = length(local.tier_containers) > 0 ? 1 : 0
  source = "../proxmox-container"

  containers = {
    for k, v in local.containers_with_engine_runtime : k => merge(v, {
      # GENERATED unless declared — see locals-guest-naming.tf.
      hostname  = local.guest_hostname_containers[k]
      node_name = v.node_name
      # Per-guest override, falling back to the estate's shared Debian template.
      # coalesce() would reject a null second argument, so use the try/default
      # form: v.ct_template is an optional attribute with no default.
      template_file_id = "${var.datastore_iso}:vztmpl/${v.ct_template != null ? v.ct_template : var.proxmox_ct_template_debian}"
      # DRY: IP/gateway derived from the LXC's VLAN CIDR + vm_id (see locals.tf).
      # local.container_ipv4 already honors a per-container static ipv4_address override.
      ip_config = {
        ipv4_address = local.container_ipv4[k]
        ipv4_gateway = local.container_gateway[k]
      }
      # Ordered address blocks correspond to network_interfaces; explicit
      # secondary VLAN legs are static and the primary keeps today's behavior.
      ip_configs = local.container_ip_configs[k]
      # The llm fabric must never write model weights locally (the llama_cpp
      # role asserts this — roles/llama_cpp/tasks/main.yml in
      # ansible-proxmox-ai). read_only for the shared models mount is derived
      # once in local.container_mount_points (locals-llm-fabric.tf) from
      # fabric membership; an explicit read_only in the desired state still
      # wins. inventory_containers.tf reads the same local, so the two can
      # never derive read_only differently.
      mount_points = local.container_mount_points[k]
      # The primary NIC keeps the container VLAN and DHCP MAC; explicit extra
      # VLAN legs use their own tag and never reuse the container MAC.
      network_interfaces = local.container_network_interfaces[k]
      # DRY: Always inject SSH key for Ansible access
      # Uses container's password/keys if specified, otherwise empty password with SSH key only
      user_account = {
        password = try(v.user_account.password, "")
        keys = concat(
          try(v.user_account.keys, []),
          [trimspace(var.vm_ssh_public_key)]
        )
      }
    }) if contains(keys(local.tier_containers), k)
  }

  environment       = var.environment
  default_datastore = var.datastore_default
  domain            = var.domain

  # template_file_id is a string, so the vztmpl downloads need explicit ordering.
  depends_on = [module.pools, module.storage, proxmox_oci_image.oci_ct_template, proxmox_download_file.nixos_ct_template]
}

# Splunk VM module - Docker-based Splunk Enterprise
# DRY: IP is derived from vm_id using local.splunk_derived_ip
# SECURITY: VM is network-isolated (no internet access, RFC1918 only)
module "splunk_vm" {
  count  = var.manage_shared ? 1 : 0
  source = "../splunk-vm"

  vm_id          = var.splunk_vm_id
  name           = var.splunk_vm_name
  ip_address     = local.splunk_derived_ip # DRY: derived from splunk_vm_id
  gateway        = local.splunk_network_gateway
  node_name      = var.splunk_node_name
  cpu_type       = var.splunk_cpu_type
  migrate        = var.splunk_migrate
  pool_id        = var.splunk_vm_pool_id
  template_id    = var.template_id
  datastore_id   = var.datastore_id
  bridge         = var.bridge
  vlan_id        = lookup(var.vlan_ids, "siem", null) # tag the NIC onto siem; DRY with container pattern
  ssh_public_key = var.ssh_public_key != "" ? var.ssh_public_key : trimspace(var.vm_ssh_public_key)
  boot_disk_size = var.splunk_boot_disk_size
  data_disk_size = var.splunk_data_disk_size
  cpu_cores      = var.splunk_cpu_cores
  memory         = var.splunk_memory
  domain         = var.domain

  # Tiered storage: fast-splunk (hot/warm) and bulk-splunk (cold). datastore_ids
  # are the Proxmox zfspool storage ids that ansible-proxmox registers from the
  # matching node_storage datasets' pvesm_id. Both tiers carry backup = false —
  # index data is reconstructible and a block backup would roughly double the
  # storage consumed for no resilience gain; durability comes from the
  # Backblaze B2 frozen archive (configured Splunk-side), never from vzdump.
  tiered_disks = {
    fast = { datastore_id = "fast-splunk", interface = "virtio2", size = var.splunk_fast_disk_size, backup = false }
    bulk = { datastore_id = "bulk-splunk", interface = "virtio3", size = var.splunk_bulk_disk_size, backup = false }
  }

  depends_on = [module.pools]
}

# Published ACME module - Let's Encrypt via Route53.
# This stack maps its existing input shape to the published account,
# DNS-plugin, and named-certificate inputs; certificate delivery stays here.
module "acme_certificates" {
  count  = var.manage_shared && length(var.acme_accounts) > 0 ? 1 : 0
  source = "git::https://github.com/jpe-opentofu/terraform-proxmox-acme-certificate.git?ref=v0"

  acme_accounts = {
    for name, account in var.acme_accounts : name => {
      contact_email = account.email
      directory     = account.directory
      tos           = account.tos
    }
  }
  dns_plugins = {
    for name, plugin in var.dns_plugins : name => {
      api  = plugin.plugin_type
      data = plugin.data
    }
  }
  named_certificates = {
    for name, certificate in var.acme_certificates : name => {
      node_name  = certificate.node_name
      domains    = concat([certificate.domain], certificate.sans)
      account    = certificate.account_id
      dns_plugin = certificate.dns_plugin_id
    }
  }

  # Ensure the LXCs/VMs we deliver to exist before the cert lands.
  depends_on = [module.pools, module.containers, module.vms, module.splunk_vm]
}

# Rack-server cluster inventory (private RustFS values).
module "rack_server_cluster" {
  count        = var.manage_shared ? 1 : 0
  source       = "../rack-server-cluster"
  rack_servers = var.rack_servers
}

# The former null_resource.ansible_ssh_key_setup (copying the shared VM
# private key onto the ansible control guest) is retired: automation now
# authenticates with short-TTL certificates from the OpenBao SSH client CA
# (ssh-certificate-authority ADR), and the control guest is an LXC converged
# over pct. Verified absent on the live guest before removal.
