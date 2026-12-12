locals {
  # Build one delivery job per certificate destination. Each job carries only
  # the target details needed to copy the certificate and run its reload hook.
  acme_cert_deliveries = merge([
    for cert_key, cert in var.acme_certificates : {
      for idx, dest in cert.destinations :
      "${cert_key}__${idx}" => {
        cert_key    = cert_key
        node_name   = cert.node_name
        kind        = dest.kind
        target_id   = dest.target_id
        target_ip   = coalesce(dest.target_ip, "")
        bundle_path = coalesce(dest.bundle_path, "")
        cert_path   = coalesce(dest.cert_path, "")
        key_path    = coalesce(dest.key_path, "")
        mode        = dest.mode
        owner       = dest.owner
        group       = dest.group
        reload_cmd  = dest.reload_cmd
      }
    }
  ]...)
}

# Read the Proxmox node's renewed certificate and deliver it to each configured
# LXC or VM over SSH. Bundle and split-file destinations keep their existing
# ownership, mode, and reload-command behavior.
resource "null_resource" "cert_delivery" {
  for_each = var.manage_shared && length(var.acme_accounts) > 0 ? local.acme_cert_deliveries : {}

  triggers = {
    not_after   = module.acme_certificates[0].named_certificates[each.value.cert_key].not_after
    fingerprint = module.acme_certificates[0].named_certificates[each.value.cert_key].fingerprint
    target      = "${each.value.kind}:${each.value.target_id}:${each.value.target_ip}:${each.value.bundle_path}:${each.value.cert_path}:${each.value.key_path}:${each.value.mode}:${each.value.owner}:${each.value.group}"
    reload      = each.value.reload_cmd
  }

  connection {
    type        = "ssh"
    host        = var.proxmox_ssh_host
    user        = var.proxmox_user
    private_key = var.proxmox_ssh_private_key
  }

  provisioner "remote-exec" {
    inline = each.value.kind == "lxc" ? [
      "set -e",
      "umask 077",
      "TMPDIR=$(mktemp -d)",
      "trap 'rm -rf $TMPDIR' EXIT",
      each.value.bundle_path != "" ? "cat /etc/pve/local/pveproxy-ssl.pem /etc/pve/local/pveproxy-ssl.key > $TMPDIR/bundle.pem" : ":",
      each.value.cert_path != "" ? "cp /etc/pve/local/pveproxy-ssl.pem $TMPDIR/cert.pem" : ":",
      each.value.key_path != "" ? "cp /etc/pve/local/pveproxy-ssl.key $TMPDIR/key.pem" : ":",
      each.value.bundle_path != "" ? "pct exec ${each.value.target_id} -- mkdir -p $(dirname '${each.value.bundle_path}')" : ":",
      each.value.bundle_path != "" ? "pct push ${each.value.target_id} $TMPDIR/bundle.pem '${each.value.bundle_path}' --user ${each.value.owner} --group ${each.value.group} --perms ${each.value.mode}" : ":",
      each.value.cert_path != "" ? "pct exec ${each.value.target_id} -- mkdir -p $(dirname '${each.value.cert_path}')" : ":",
      each.value.cert_path != "" ? "pct push ${each.value.target_id} $TMPDIR/cert.pem '${each.value.cert_path}' --user ${each.value.owner} --group ${each.value.group} --perms ${each.value.mode}" : ":",
      each.value.key_path != "" ? "pct exec ${each.value.target_id} -- mkdir -p $(dirname '${each.value.key_path}')" : ":",
      each.value.key_path != "" ? "pct push ${each.value.target_id} $TMPDIR/key.pem '${each.value.key_path}' --user ${each.value.owner} --group ${each.value.group} --perms ${each.value.mode}" : ":",
      each.value.reload_cmd != "" ? "pct exec ${each.value.target_id} -- sh -c '${each.value.reload_cmd}'" : ":",
      ] : [
      "set -e",
      "umask 077",
      "TMPDIR=$(mktemp -d)",
      "trap 'rm -rf $TMPDIR' EXIT",
      each.value.bundle_path != "" ? "cat /etc/pve/local/pveproxy-ssl.pem /etc/pve/local/pveproxy-ssl.key > $TMPDIR/bundle.pem" : ":",
      each.value.cert_path != "" ? "cp /etc/pve/local/pveproxy-ssl.pem $TMPDIR/cert.pem" : ":",
      each.value.key_path != "" ? "cp /etc/pve/local/pveproxy-ssl.key $TMPDIR/key.pem" : ":",
      "SSH_OPTS='-o BatchMode=yes -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=/root/.ssh/known_hosts'",
      each.value.bundle_path != "" ? "ssh $SSH_OPTS root@${each.value.target_ip} \"mkdir -p $(dirname '${each.value.bundle_path}')\"" : ":",
      each.value.bundle_path != "" ? "scp $SSH_OPTS $TMPDIR/bundle.pem root@${each.value.target_ip}:'${each.value.bundle_path}'" : ":",
      each.value.cert_path != "" ? "ssh $SSH_OPTS root@${each.value.target_ip} \"mkdir -p $(dirname '${each.value.cert_path}')\"" : ":",
      each.value.cert_path != "" ? "scp $SSH_OPTS $TMPDIR/cert.pem root@${each.value.target_ip}:'${each.value.cert_path}'" : ":",
      each.value.key_path != "" ? "ssh $SSH_OPTS root@${each.value.target_ip} \"mkdir -p $(dirname '${each.value.key_path}')\"" : ":",
      each.value.key_path != "" ? "scp $SSH_OPTS $TMPDIR/key.pem root@${each.value.target_ip}:'${each.value.key_path}'" : ":",
      each.value.bundle_path != "" ? "ssh $SSH_OPTS root@${each.value.target_ip} \"chmod ${each.value.mode} '${each.value.bundle_path}' && chown ${each.value.owner}:${each.value.group} '${each.value.bundle_path}'\"" : ":",
      each.value.cert_path != "" ? "ssh $SSH_OPTS root@${each.value.target_ip} \"chmod ${each.value.mode} '${each.value.cert_path}' && chown ${each.value.owner}:${each.value.group} '${each.value.cert_path}'\"" : ":",
      each.value.key_path != "" ? "ssh $SSH_OPTS root@${each.value.target_ip} \"chmod ${each.value.mode} '${each.value.key_path}' && chown ${each.value.owner}:${each.value.group} '${each.value.key_path}'\"" : ":",
      each.value.reload_cmd != "" ? "ssh $SSH_OPTS root@${each.value.target_ip} \"${each.value.reload_cmd}\"" : ":",
    ]
  }
}
