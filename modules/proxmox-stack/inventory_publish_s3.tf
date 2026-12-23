# Native publish of the Ansible inventory to the homelab RustFS service.
#
# `tofu apply` is the publish boundary: the aws_s3_object below uploads the
# inventory whenever its content changes — no shell script, no `aws` CLI. Any
# consumer (CI via OIDC, cloud agents, ansible) fetches this object with scoped
# read creds, with no checkout and no terraform toolchain.
#
# The AWS provider uses the same ambient credential chain as the S3 *state*
# backend (native root configuration) — no static keys here.

# The inherited AWS provider targets homelab RustFS with ephemeral OpenBao
# credentials configured by the Terrakube root workspace.
# Publish point. The object updates only when the inventory content changes, and
# only when this resource is in scope — a `-target` apply that excludes it does
# not republish a partial inventory.
resource "aws_s3_object" "ansible_inventory" {
  bucket       = var.inventory_bucket
  key          = var.inventory_key
  content      = jsonencode(local.ansible_inventory)
  content_type = "application/json"
  # The KV secret's preconditions gate both publishes; depends_on keeps them in scope for a targeted apply of this object.
  depends_on = [vault_kv_secret_v2.ansible_inventory]

  lifecycle {
    enabled = local.publishes_inventory
  }
}
