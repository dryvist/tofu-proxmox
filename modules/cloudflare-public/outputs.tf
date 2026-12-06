output "tunnel_id" {
  description = "The public ingress tunnel."
  value       = cloudflare_zero_trust_tunnel_cloudflared.this.id
}

output "hostnames" {
  description = "Public names with a DNS record to the tunnel."
  value       = sort(local.hostnames)
}

output "access_aud" {
  description = "Audience tag of each row's Access app, keyed by host and path. Origins that verify the Access token check it."
  value       = { for k, app in cloudflare_zero_trust_access_application.row : k => app.aud if local.apps[k].access }
}
