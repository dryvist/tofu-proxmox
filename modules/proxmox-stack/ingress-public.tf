# Public ingress: one definition for every route.
#
# With var.public_ingress set, every ingress row is published at
# <hostname>.<public_ingress.domain> (the same simple name it has on the
# internal domain) behind a Cloudflare Access sign-in. A row changes that with
# two keys, set on the row like any other key (the ingress.tf table, a route
# local, or external_ingress):
#
#   public = false  never published (no DNS record, no public router)
#   access = false  published, but with no Cloudflare sign-in in front; the
#                   app's own login is the gate, so the row must not rely on
#                   the Authelia forwardAuth gate (sso = false)
#
# Only the exceptions live in this file, as in locals-ingress-audience.tf.
# The Cloudflare side (tunnel, DNS, Access) reads output.public_routes in
# modules/cloudflare-public; the ansible traefik role reads public_fqdn and
# access from ansible_inventory.ingress and public_ingress.origin_port.

variable "public_ingress" {
  description = "Optional public ingress. domain is the public DNS zone each route's hostname is published under; origin_port is the loopback Traefik entrypoint the tunnel connector forwards to. Unset publishes nothing."
  type = object({
    domain      = string
    origin_port = optional(number, 8480)
  })
  default = null

  validation {
    condition = var.public_ingress == null ? true : (
      can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$", var.public_ingress.domain)) &&
      var.public_ingress.origin_port >= 1024 && var.public_ingress.origin_port <= 65535 &&
      floor(var.public_ingress.origin_port) == var.public_ingress.origin_port
    )
    error_message = "public_ingress.domain must be a DNS name and origin_port an integer from 1024 to 65535."
  }
}

locals {
  # Admin planes: hypervisors, backups, secrets, sign-in and the IaC run
  # platforms stay on the LAN and the tailnet unless a row says public = true.
  ingress_private_routes = toset([
    "authelia",
    "idrac-kvm",
    "object-storage",
    "openbao",
    "pbs",
    "proxmox",
    "s3",
    "semaphore",
    "terrakube",
    "terrakube-api",
    "terrakube-dex",
    "terrakube-registry",
  ])

  # Index-aligned with local.ingress_pre (merged in locals-ingress-backends.tf).
  # A row's own key wins, then the table row it came from, then the default.
  # A row limited to source networks (source_ranges, source_class) or bound to
  # a fixed FQDN (apex, fqdn) is never public by default: the tunnel would
  # bypass the source check and the public name would not be its name.
  ingress_public_flags = [
    for r in local.ingress_pre : {
      public = try(r.public, local.ingress_services[r.name].public, var.external_ingress[r.name].public, (
        !contains(local.ingress_private_routes, r.name) &&
        try(r.source_ranges, null) == null &&
        try(r.source_class, null) == null &&
        try(r.fqdn, null) == null &&
        !try(r.apex, false)
      ))
      access = try(r.access, local.ingress_services[r.name].access, var.external_ingress[r.name].access, true)
    }
  ]

  # public_fqdn is derived here only, so Cloudflare and Traefik read one name.
  ingress_public = [
    for i, r in local.ingress_pre : merge(local.ingress_public_flags[i], {
      public_fqdn = var.public_ingress != null && local.ingress_public_flags[i].public ? "${r.hostname}.${var.public_ingress.domain}" : null
    })
  ]
}

output "public_routes" {
  description = "Ingress rows published on the public domain: name, public_fqdn, path_prefix and access. Read by modules/cloudflare-public."
  value = [
    for r in local.ingress : {
      name        = r.name
      public_fqdn = r.public_fqdn
      path_prefix = try(r.path_prefix, null)
      access      = r.access
    } if r.public_fqdn != null
  ]

  precondition {
    condition = alltrue([
      for r in local.ingress : r.access || !try(r.sso, true) if r.public
    ])
    error_message = "A public row with access = false has no sign-in in front of it, so it must set sso = false and rely on the app's own login: ${join(", ", [for r in local.ingress : r.name if r.public && !r.access && try(r.sso, true)])}."
  }

  precondition {
    condition = alltrue([
      for r in local.ingress : try(r.source_ranges, null) == null && try(r.source_class, null) == null if r.public
    ])
    error_message = "A row limited to source networks cannot be public; the tunnel would bypass the limit: ${join(", ", [for r in local.ingress : r.name if r.public && (try(r.source_ranges, null) != null || try(r.source_class, null) != null)])}."
  }
}
