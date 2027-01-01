# Gives every new VM the OpenBao SSH CA through cloud-init vendor data. Existing VMs ignore the change.
locals {
  ssh_ca_trust_enabled   = var.manage_shared && var.ssh_ca_trust_rollout_enabled
  ssh_ca_trust_file_name = "ssh-ca-trust-vendor-data.yml"

  # One snippet per node, because snippets are node storage.
  ssh_ca_trust_nodes = var.ssh_ca_trust_rollout_enabled ? toset([
    for v in var.vms : v.node_name
  ]) : []

  # Guarded by the same condition as the data source's own count, so the
  # false branch never indexes into an empty result.
  ssh_ca_trust_vendor_data = local.ssh_ca_trust_enabled ? templatefile("${path.module}/templates/ssh-ca-trust-vendor-data.yml.tpl", {
    ca_public_key  = trimspace(data.vault_generic_secret.ssh_ca_config[0].data["public_key"])
    principals_dir = "/etc/ssh/principals"
    ca_file        = "/etc/ssh/trusted-user-ca-keys.pem"
    sshd_dropin    = "/etc/ssh/sshd_config.d/99-openbao-ca.conf"
  }) : null

  ssh_ca_vendor_data_file_ids = {
    for node in local.ssh_ca_trust_nodes : node => (
      var.manage_shared
      ? proxmox_virtual_environment_file.ssh_ca_trust_vendor_data[node].id
      : "${var.ssh_ca_trust_snippets_datastore_id}:snippets/${local.ssh_ca_trust_file_name}"
    )
  }
}

data "vault_generic_secret" "ssh_ca_config" {
  count = local.ssh_ca_trust_enabled ? 1 : 0
  path  = "${var.ssh_ca_trust_mount}/config/ca"
}

resource "proxmox_virtual_environment_file" "ssh_ca_trust_vendor_data" {
  for_each = var.manage_shared ? local.ssh_ca_trust_nodes : []

  content_type = "snippets"
  datastore_id = var.ssh_ca_trust_snippets_datastore_id
  node_name    = each.value

  source_raw {
    data      = local.ssh_ca_trust_vendor_data
    file_name = local.ssh_ca_trust_file_name
  }
}
