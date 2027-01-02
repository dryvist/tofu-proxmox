# Root outputs pass the module's outputs through unchanged; descriptions
# mirror modules/homelab/outputs.tf.
output "vm_ssh_public_key" {
  description = "SSH public key used for VMs and containers"
  value       = module.homelab.vm_ssh_public_key
}

output "vm_ssh_key_file" {
  description = "Deprecated: remote Terrakube execution uses key content, not a workstation path"
  value       = module.homelab.vm_ssh_key_file
}

output "pools" {
  description = "Created resource pools"
  value       = module.homelab.pools
}

output "cloud_init_file_id" {
  description = "Cloud-init configuration file ID"
  value       = module.homelab.cloud_init_file_id
}

output "storage_validated" {
  description = "Confirms storage data sources are loaded"
  value       = module.homelab.storage_validated
}

output "vms" {
  description = "Created VMs information"
  value       = module.homelab.vms
}

output "containers" {
  description = "Created containers information"
  value       = module.homelab.containers
}

output "container_network_info" {
  description = "Container network interface information"
  value       = module.homelab.container_network_info
}

output "oci_template_volids" {
  description = "Stable and versioned OCI template volume IDs for app upgrades"
  value       = module.homelab.oci_template_volids
}

output "acme_certificates" {
  description = "ACME certificates information"
  value       = module.homelab.acme_certificates
}

output "acme_accounts" {
  description = "ACME accounts information"
  value       = module.homelab.acme_accounts
}

output "acme_dns_plugins" {
  description = "DNS plugins for ACME validation"
  value       = module.homelab.acme_dns_plugins
  sensitive   = true
}

output "ansible_inventory" {
  description = "Structured inventory for Ansible consumption"
  value       = module.homelab.ansible_inventory
}

output "inventory_parts" {
  description = "The inventory parts read for excluded groups, with the time their live facts last changed"
  value       = module.homelab.inventory_parts
}

output "rack_servers" {
  description = "Rack-server identity and inventory grouping"
  value       = module.homelab.rack_servers
  sensitive   = true
}

output "deployment_validated" {
  description = "The desired-state object's own freshness marker."
  value       = module.homelab.deployment_validated
}

output "public_ingress_hostnames" {
  description = "Names published on the public domain through the tunnel. Empty when public ingress is off."
  value       = try(module.public_ingress[0].hostnames, [])
}
