moved {
  from = module.storage
  to   = module.storage[0]
}

moved {
  from = module.pools
  to   = module.pools[0]
}

moved {
  from = module.rack_server_cluster
  to   = module.rack_server_cluster[0]
}

moved {
  from = proxmox_download_file.debian_cloudimg
  to   = proxmox_download_file.debian_cloudimg[0]
}

moved {
  from = proxmox_virtual_environment_vm.debian_base_template
  to   = proxmox_virtual_environment_vm.debian_base_template[0]
}

moved {
  from = terraform_data.critical_replica_guard
  to   = terraform_data.critical_replica_guard[0]
}

moved {
  from = terraform_data.gpu_passthrough_guard
  to   = terraform_data.gpu_passthrough_guard[0]
}

moved {
  from = terraform_data.ingress_vlan_legs_guard
  to   = terraform_data.ingress_vlan_legs_guard[0]
}

moved {
  from = terraform_data.node_memory_capacity_guard
  to   = terraform_data.node_memory_capacity_guard[0]
}

moved {
  from = terraform_data.node_storage_capacity_guard
  to   = terraform_data.node_storage_capacity_guard[0]
}

moved {
  from = terraform_data.container_datastore_guard
  to   = terraform_data.container_datastore_guard[0]
}

moved {
  from = terraform_data.llm_gpu_engine_pair_guard
  to   = terraform_data.llm_gpu_engine_pair_guard[0]
}

moved {
  from = terraform_data.llm_gpu_strata_exclusive_guard
  to   = terraform_data.llm_gpu_strata_exclusive_guard[0]
}

moved {
  from = terraform_data.langfuse_clickhouse_placement_guard
  to   = terraform_data.langfuse_clickhouse_placement_guard[0]
}

moved {
  from = terraform_data.openbao_voter_spread_guard
  to   = terraform_data.openbao_voter_spread_guard[0]
}

moved {
  from = terraform_data.cpu_placement_guard
  to   = terraform_data.cpu_placement_guard[0]
}

moved {
  from = proxmox_download_file.virtio_iso
  to   = proxmox_download_file.virtio_iso[0]
}

moved {
  from = proxmox_download_file.win10_iso
  to   = proxmox_download_file.win10_iso[0]
}

moved {
  from = proxmox_download_file.win11_iso
  to   = proxmox_download_file.win11_iso[0]
}

moved {
  from = proxmox_download_file.win25_iso
  to   = proxmox_download_file.win25_iso[0]
}

moved {
  from = module.splunk_vm
  to   = module.splunk_vm[0]
}
