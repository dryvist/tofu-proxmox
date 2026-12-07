# Public ingress (Cloudflare Tunnel + Access), driven by deployment.json
# public_ingress. Absent, nothing here plans and no Cloudflare credential is
# read. What gets published, and with or without a sign-in, is decided per
# ingress row in modules/proxmox-stack/ingress-public.tf.

locals {
  public_ingress = try(local.deployment.public_ingress, null)
}

# Two Cloudflare API tokens, one per OpenBao mount. The ingress token
# (Cloudflare Tunnel edit, Access apps and policies edit, Access identity
# providers read) lives in the isolated network-entry mount; the DNS token
# (DNS edit on the public zone) lives in ext-dns.
ephemeral "vault_kv_secret_v2" "cloudflare" {
  for_each = local.public_ingress == null ? {} : local.cloudflare_token_mounts
  mount    = each.value
  name     = var.openbao_cloudflare_api_path
}

locals {
  cloudflare_token_mounts = {
    ingress = var.openbao_cloudflare_ingress_mount
    dns     = var.openbao_cloudflare_dns_mount
  }
  # Providers are configured even when no resource uses them, so each gets a
  # well-formed placeholder when public ingress is off; it makes no API call.
  cloudflare_tokens = {
    for role in keys(local.cloudflare_token_mounts) : role => (
      local.public_ingress == null
      ? "0000000000000000000000000000000000000000"
      : ephemeral.vault_kv_secret_v2.cloudflare[role].data.CLOUDFLARE_API_TOKEN
    )
  }
}

provider "cloudflare" {
  api_token = local.cloudflare_tokens.ingress
}

provider "cloudflare" {
  alias     = "dns"
  api_token = local.cloudflare_tokens.dns
}

module "public_ingress" {
  count  = local.public_ingress == null ? 0 : 1
  source = "./modules/cloudflare-public"
  providers = {
    cloudflare     = cloudflare
    cloudflare.dns = cloudflare.dns
  }

  routes   = module.homelab.public_routes
  settings = merge(local.public_ingress, module.homelab.ansible_inventory.public_ingress)
  connector_secret = {
    mount = var.openbao_cloudflare_ingress_mount
    name  = var.openbao_cloudflare_connector_path
  }
}

output "public_ingress_hostnames" {
  description = "Names published on the public domain through the tunnel. Empty when public ingress is off."
  value       = try(module.public_ingress[0].hostnames, [])
}
