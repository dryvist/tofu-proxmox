# Public ingress (Cloudflare Tunnel + Access), driven by deployment.json
# public_ingress. Absent, nothing here plans and no Cloudflare credential is
# read. What gets published, and with or without a sign-in, is decided per
# ingress row in modules/proxmox-stack/ingress-public.tf.

locals {
  public_ingress = try(local.deployment.public_ingress, null)
}

# The workspace's Cloudflare API token: DNS edit on the zone, Access apps and
# policies edit, Cloudflare Tunnel edit, Access identity providers read.
ephemeral "vault_kv_secret_v2" "cloudflare" {
  count = local.public_ingress == null ? 0 : 1
  mount = var.openbao_cloudflare_mount
  name  = var.openbao_cloudflare_api_path
}

# The provider is configured even when no resource uses it, so it gets a
# well-formed placeholder when public ingress is off; it makes no API call.
provider "cloudflare" {
  api_token = local.public_ingress == null ? "0000000000000000000000000000000000000000" : ephemeral.vault_kv_secret_v2.cloudflare[0].data.CLOUDFLARE_API_TOKEN
}

module "public_ingress" {
  count  = local.public_ingress == null ? 0 : 1
  source = "./modules/cloudflare-public"

  routes   = module.homelab.public_routes
  settings = merge(local.public_ingress, module.homelab.ansible_inventory.public_ingress)
  connector_secret = {
    mount = var.openbao_cloudflare_mount
    name  = var.openbao_cloudflare_connector_path
  }
}

output "public_ingress_hostnames" {
  description = "Names published on the public domain through the tunnel. Empty when public ingress is off."
  value       = try(module.public_ingress[0].hostnames, [])
}
