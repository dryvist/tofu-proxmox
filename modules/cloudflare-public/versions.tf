terraform {
  required_version = ">= 1.11"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.30.0"
      # cloudflare.dns carries the DNS-only token; the default carries the
      # Tunnel and Access token.
      configuration_aliases = [cloudflare.dns]
    }
    vault = {
      source                = "hashicorp/vault"
      version               = "~> 5.10"
      configuration_aliases = [vault.ingress]
    }
  }
}
