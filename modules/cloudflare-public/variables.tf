variable "routes" {
  description = "Rows to publish, from module.homelab.public_routes (modules/proxmox-stack/ingress-public.tf). One row per ingress route; rows may share a hostname on different path prefixes."
  type = list(object({
    name        = string
    public_fqdn = string
    path_prefix = optional(string)
    access      = bool
  }))
}

variable "settings" {
  description = "deployment.json public_ingress, merged with the stack's published public_ingress (domain, origin_port). See deployment.schema.json."
  type = object({
    domain                 = string
    origin_port            = number
    account_id             = string
    zone_id                = string
    team_name              = string
    github_org             = string
    identity_provider_name = optional(string, "GitHub")
    reserved_hostnames     = optional(list(string), [])
    # Claude's connector callback, so a Claude connector can register itself
    # with Access as an OAuth client and sign in through it.
    oauth_redirect_uris = optional(list(string), ["https://claude.ai/api/mcp/auth_callback"])
  })
}

variable "connector_secret" {
  description = "OpenBao KV v2 leaf the tunnel connector token is written to (field TUNNEL_TOKEN). The cloudflared role on the ingress hosts reads it."
  type = object({
    mount = string
    name  = string
  })
}
