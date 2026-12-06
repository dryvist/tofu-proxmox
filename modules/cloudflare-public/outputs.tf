output "tunnel_id" {
  description = "The public ingress tunnel."
  value       = cloudflare_zero_trust_tunnel_cloudflared.this.id
}

output "hostnames" {
  description = "Public names with a DNS record to the tunnel."
  value       = sort(local.hostnames)
}

output "access_aud" {
  description = "Audience tag of the wildcard Access app. Origins that verify the Access token check it."
  value       = cloudflare_zero_trust_access_application.public.aud
}
