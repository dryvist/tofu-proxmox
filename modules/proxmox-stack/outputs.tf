# SSH key outputs
output "vm_ssh_public_key" {
  description = "SSH public key used for VMs and containers"
  value       = trimspace(var.vm_ssh_public_key)
}

output "vm_ssh_key_file" {
  description = "Deprecated: remote Terrakube execution uses key content, not a workstation path"
  value       = null
}

# Pool outputs
output "pools" {
  description = "Created resource pools"
  value       = try(module.pools[0].pools, {})
}

# Storage outputs
output "cloud_init_file_id" {
  description = "Cloud-init configuration file ID"
  value       = try(module.storage[0].cloud_init_file_id, null)
}

output "storage_validated" {
  description = "Confirms storage data sources are loaded"
  value       = try(module.storage[0].storage_validated, false)
}

# VM outputs
output "vms" {
  description = "Created VMs information"
  value       = module.vms.vm_details
}

# Container outputs (when enabled)
output "containers" {
  description = "Created containers information"
  value       = length(local.scoped_containers) > 0 ? module.containers[0].container_details : {}
}

output "container_network_info" {
  description = "Container network interface information"
  value       = length(local.scoped_containers) > 0 ? module.containers[0].container_network_interfaces : {}
}

# NOTE: Route53 DNS outputs live in the jpe-opentofu/tf-aws-infra stack

# ACME Certificate outputs
output "acme_certificates" {
  description = "ACME certificates information"
  value       = try(module.acme_certificates[0].certificates, {})
}

output "acme_accounts" {
  description = "ACME accounts information"
  value       = try(module.acme_certificates[0].acme_accounts, {})
}

output "acme_dns_plugins" {
  description = "DNS plugins for ACME validation"
  value       = try(module.acme_certificates[0].dns_plugins, {})
  sensitive   = true
}

# Ansible Inventory Output - Single Source of Truth
# This output structures all infrastructure data for dynamic Ansible inventory
# generation, eliminating hardcoded VM IDs and IPs from Ansible configuration.
output "ansible_inventory" {
  description = "Structured inventory for Ansible consumption - includes all VMs, containers, and Splunk infrastructure"
  # The value lives in local.ansible_inventory (inventory_publish.tf) so the
  # native aws_s3_object publish resource can reference the same data — a
  # resource cannot reference an output.
  value = local.ansible_inventory
}

# Rack-server cluster inventory - NO consumer yet. When one materializes, it
# should fetch a published S3 artifact (the ansible_inventory pattern in
# inventory_publish.tf), not terraform_remote_state — consumers must not need
# the toolchain or full state read access.
# Sensitive: BMC IPs/MACs and host mgmt IPs are operational secrets. A consumer
# must use nonsensitive() when constructing inventory strings from these.
output "rack_servers" {
  description = "Rack-server identity (names, BMC IPs/MACs, mgmt IPs, service tags, by-chassis grouping, ansible inventory shape). Real values come from private RustFS deployment object; when var.rack_servers defaults to an empty map, this output is an object whose collections are all empty."
  value = {
    names             = try(module.rack_server_cluster[0].node_names, [])
    bmc_ips           = try(module.rack_server_cluster[0].bmc_ips, {})
    bmc_macs          = try(module.rack_server_cluster[0].bmc_macs, {})
    mgmt_ips          = try(module.rack_server_cluster[0].mgmt_ips, {})
    service_tags      = try(module.rack_server_cluster[0].service_tags, {})
    by_chassis        = try(module.rack_server_cluster[0].by_chassis, {})
    ansible_inventory = try(module.rack_server_cluster[0].ansible_inventory, {})
  }
  sensitive = true
}

# Route rows dropped because their backend container is not deployed. A dropped
# route is absent from the published ingress and from every dashboard. Plan
# shows this list so a missing tile is visible instead of silent.
output "ingress_dropped_routes" {
  description = "Ingress route names dropped because their backend container is not in var.containers."
  value       = local.ingress_dropped_routes
}

output "oci_template_volids" {
  description = "Stable and versioned OCI template volume IDs for app upgrades."
  value = {
    for app, references in local.oci_ct_template_versioned_references : app => {
      current = "${var.datastore_iso}:vztmpl/${app}-oci.tar"
      versioned = var.manage_shared ? {
        for tag in keys(references) : tag => "${var.datastore_iso}:vztmpl/${app}-oci-${replace(tag, "/[^A-Za-z0-9._-]/", "-")}.tar"
      } : {}
    }
  }
}
