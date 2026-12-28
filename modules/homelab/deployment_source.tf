# Desired-state document: the fetch, and the guards that reject a desired state
# which would produce a broken plan.
#
# A deployment.json in the root directory takes priority over the stored copy.
# A checkout without one (every caller today) reads the stored copy from the
# backend var.deployment_backend names: OpenBao KV by default, or the object
# store.
locals {
  deployment_file_path   = "${path.root}/${var.deployment_file}"
  deployment_file_exists = fileexists(local.deployment_file_path)
  deployment_from_kv     = !local.deployment_file_exists && var.deployment_backend == "kv"
  deployment_from_s3     = !local.deployment_file_exists && var.deployment_backend == "s3"
}

data "aws_s3_object" "deployment" {
  count = local.deployment_from_s3 ? 1 : 0

  bucket = var.deployment_bucket
  key    = var.deployment_key
}

data "vault_kv_secret_v2" "deployment" {
  count = local.deployment_from_kv ? 1 : 0

  mount = var.deployment_kv_mount
  name  = var.deployment_kv_path
}

locals {
  # The document is non-secret configuration, so the KV read is unmarked to keep
  # every value derived from it plannable and visible.
  deployment_body = (
    local.deployment_file_exists
    ? file(local.deployment_file_path)
    : local.deployment_from_kv
    ? nonsensitive(data.vault_kv_secret_v2.deployment[0].data["json"])
    : data.aws_s3_object.deployment[0].body
  )

  oci_retained_references = try(local.deployment.oci_retained_references, {})

  # Published into the Ansible inventory as desired_state.etag (see
  # modules/proxmox-stack/variables-infrastructure.tf). `kv:<time>` names the
  # KV document's current revision by its creation time; on the object-store
  # path it is the object's own ETag; on the local-file path it is a content
  # hash, since there is no revision or ETag to report there.
  desired_state_etag = (
    local.deployment_file_exists
    ? filemd5(local.deployment_file_path)
    : local.deployment_from_kv
    ? "kv:${data.vault_kv_secret_v2.deployment[0].created_time}"
    : data.aws_s3_object.deployment[0].etag
  )
}
