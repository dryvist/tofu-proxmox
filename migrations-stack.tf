# The stack is a child of modules/homelab, so each of its top-level objects
# keeps its state under the longer address.

moved {
  from = module.homelab.aws_s3_object.ansible_inventory
  to   = module.homelab.module.stack.aws_s3_object.ansible_inventory
}

moved {
  from = module.homelab.module.acme_certificates
  to   = module.homelab.module.stack.module.acme_certificates
}

moved {
  from = module.homelab.module.caps
  to   = module.homelab.module.stack.module.caps
}

moved {
  from = module.homelab.module.containers
  to   = module.homelab.module.stack.module.containers
}

moved {
  from = module.homelab.module.firewall
  to   = module.homelab.module.stack.module.firewall
}

moved {
  from = module.homelab.module.groups
  to   = module.homelab.module.stack.module.groups
}

moved {
  from = module.homelab.module.pools
  to   = module.homelab.module.stack.module.pools
}

moved {
  from = module.homelab.module.rack_server_cluster
  to   = module.homelab.module.stack.module.rack_server_cluster
}

moved {
  from = module.homelab.module.splunk_vm
  to   = module.homelab.module.stack.module.splunk_vm
}

moved {
  from = module.homelab.module.storage
  to   = module.homelab.module.stack.module.storage
}

moved {
  from = module.homelab.module.vms
  to   = module.homelab.module.stack.module.vms
}

moved {
  from = module.homelab.proxmox_download_file.debian_cloudimg
  to   = module.homelab.module.stack.proxmox_download_file.debian_cloudimg
}

moved {
  from = module.homelab.proxmox_download_file.nixos_ct_template
  to   = module.homelab.module.stack.proxmox_download_file.nixos_ct_template
}

moved {
  from = module.homelab.proxmox_download_file.virtio_iso
  to   = module.homelab.module.stack.proxmox_download_file.virtio_iso
}

moved {
  from = module.homelab.proxmox_download_file.win10_iso
  to   = module.homelab.module.stack.proxmox_download_file.win10_iso
}

moved {
  from = module.homelab.proxmox_download_file.win11_iso
  to   = module.homelab.module.stack.proxmox_download_file.win11_iso
}

moved {
  from = module.homelab.proxmox_download_file.win25_iso
  to   = module.homelab.module.stack.proxmox_download_file.win25_iso
}

moved {
  from = module.homelab.proxmox_haresource.containers
  to   = module.homelab.module.stack.proxmox_haresource.containers
}

moved {
  from = module.homelab.proxmox_harule.container_anti_affinity
  to   = module.homelab.module.stack.proxmox_harule.container_anti_affinity
}

moved {
  from = module.homelab.proxmox_metrics_server.cribl_pve_metrics
  to   = module.homelab.module.stack.proxmox_metrics_server.cribl_pve_metrics
}

moved {
  from = module.homelab.proxmox_oci_image.oci_ct_template
  to   = module.homelab.module.stack.proxmox_oci_image.oci_ct_template
}

moved {
  from = module.homelab.proxmox_oci_image.oci_ct_template_versioned
  to   = module.homelab.module.stack.proxmox_oci_image.oci_ct_template_versioned
}

moved {
  from = module.homelab.proxmox_virtual_environment_file.ssh_ca_trust_vendor_data
  to   = module.homelab.module.stack.proxmox_virtual_environment_file.ssh_ca_trust_vendor_data
}

moved {
  from = module.homelab.proxmox_virtual_environment_vm.debian_base_template
  to   = module.homelab.module.stack.proxmox_virtual_environment_vm.debian_base_template
}

moved {
  from = module.homelab.terraform_data.container_datastore_guard
  to   = module.homelab.module.stack.terraform_data.container_datastore_guard
}

moved {
  from = module.homelab.terraform_data.cpu_placement_guard
  to   = module.homelab.module.stack.terraform_data.cpu_placement_guard
}

moved {
  from = module.homelab.terraform_data.cpu_profile_guard
  to   = module.homelab.module.stack.terraform_data.cpu_profile_guard
}

moved {
  from = module.homelab.terraform_data.critical_replica_guard
  to   = module.homelab.module.stack.terraform_data.critical_replica_guard
}

moved {
  from = module.homelab.terraform_data.gpu_passthrough_guard
  to   = module.homelab.module.stack.terraform_data.gpu_passthrough_guard
}

moved {
  from = module.homelab.terraform_data.ingress_vlan_legs_guard
  to   = module.homelab.module.stack.terraform_data.ingress_vlan_legs_guard
}

moved {
  from = module.homelab.terraform_data.langfuse_clickhouse_placement_guard
  to   = module.homelab.module.stack.terraform_data.langfuse_clickhouse_placement_guard
}

moved {
  from = module.homelab.terraform_data.llm_gpu_engine_pair_guard
  to   = module.homelab.module.stack.terraform_data.llm_gpu_engine_pair_guard
}

moved {
  from = module.homelab.terraform_data.llm_gpu_strata_exclusive_guard
  to   = module.homelab.module.stack.terraform_data.llm_gpu_strata_exclusive_guard
}

moved {
  from = module.homelab.terraform_data.node_headroom_guard
  to   = module.homelab.module.stack.terraform_data.node_headroom_guard
}

moved {
  from = module.homelab.terraform_data.node_memory_capacity_guard
  to   = module.homelab.module.stack.terraform_data.node_memory_capacity_guard
}

moved {
  from = module.homelab.terraform_data.node_storage_capacity_guard
  to   = module.homelab.module.stack.terraform_data.node_storage_capacity_guard
}

moved {
  from = module.homelab.terraform_data.openbao_voter_spread_guard
  to   = module.homelab.module.stack.terraform_data.openbao_voter_spread_guard
}

moved {
  from = module.homelab.vault_kv_secret_v2.ansible_inventory
  to   = module.homelab.module.stack.vault_kv_secret_v2.ansible_inventory
}

moved {
  from = terraform_data.guest_disk_placement
  to   = module.homelab.terraform_data.guest_disk_placement
}
