# The logging tier unit owns these guests. OpenTofu accepts no instance key in
# removed.from, so each instance moves to a sibling resource name that the
# removed blocks below release without destroying it.

moved {
  from = module.homelab.module.containers[0].proxmox_virtual_environment_container.containers["cribl-edge-01"]
  to   = module.homelab.module.containers[0].proxmox_virtual_environment_container.released_logging["cribl-edge-01"]
}

moved {
  from = module.homelab.module.containers[0].proxmox_virtual_environment_container.containers["cribl-edge-02"]
  to   = module.homelab.module.containers[0].proxmox_virtual_environment_container.released_logging["cribl-edge-02"]
}

moved {
  from = module.homelab.module.containers[0].proxmox_virtual_environment_container.containers["cribl-stream-01"]
  to   = module.homelab.module.containers[0].proxmox_virtual_environment_container.released_logging["cribl-stream-01"]
}

moved {
  from = module.homelab.module.containers[0].proxmox_virtual_environment_container.containers["cribl-stream-02"]
  to   = module.homelab.module.containers[0].proxmox_virtual_environment_container.released_logging["cribl-stream-02"]
}

moved {
  from = module.homelab.module.containers[0].proxmox_virtual_environment_container.containers["haproxy"]
  to   = module.homelab.module.containers[0].proxmox_virtual_environment_container.released_logging["haproxy"]
}

moved {
  from = module.homelab.module.vms.proxmox_virtual_environment_vm.vms["docker-host"]
  to   = module.homelab.module.vms.proxmox_virtual_environment_vm.released_logging["docker-host"]
}

moved {
  from = module.homelab.module.vms.proxmox_virtual_environment_vm.vms["docker-host-540"]
  to   = module.homelab.module.vms.proxmox_virtual_environment_vm.released_logging["docker-host-540"]
}

moved {
  from = module.homelab.module.vms.proxmox_virtual_environment_vm.vms["splunk-sh"]
  to   = module.homelab.module.vms.proxmox_virtual_environment_vm.released_logging["splunk-sh"]
}

moved {
  from = module.homelab.module.firewall.proxmox_virtual_environment_firewall_options.pipeline_container["cribl-edge-01"]
  to   = module.homelab.module.firewall.proxmox_virtual_environment_firewall_options.released_logging_pipeline_container["cribl-edge-01"]
}

moved {
  from = module.homelab.module.firewall.proxmox_virtual_environment_firewall_options.pipeline_container["cribl-edge-02"]
  to   = module.homelab.module.firewall.proxmox_virtual_environment_firewall_options.released_logging_pipeline_container["cribl-edge-02"]
}

moved {
  from = module.homelab.module.firewall.proxmox_virtual_environment_firewall_options.pipeline_container["haproxy"]
  to   = module.homelab.module.firewall.proxmox_virtual_environment_firewall_options.released_logging_pipeline_container["haproxy"]
}

moved {
  from = module.homelab.module.firewall.proxmox_virtual_environment_firewall_rules.pipeline_container["cribl-edge-01"]
  to   = module.homelab.module.firewall.proxmox_virtual_environment_firewall_rules.released_logging_pipeline_container["cribl-edge-01"]
}

moved {
  from = module.homelab.module.firewall.proxmox_virtual_environment_firewall_rules.pipeline_container["cribl-edge-02"]
  to   = module.homelab.module.firewall.proxmox_virtual_environment_firewall_rules.released_logging_pipeline_container["cribl-edge-02"]
}

moved {
  from = module.homelab.module.firewall.proxmox_virtual_environment_firewall_rules.pipeline_container["haproxy"]
  to   = module.homelab.module.firewall.proxmox_virtual_environment_firewall_rules.released_logging_pipeline_container["haproxy"]
}

moved {
  from = module.homelab.module.firewall.proxmox_virtual_environment_firewall_options.cribl_stream_container["cribl-stream-01"]
  to   = module.homelab.module.firewall.proxmox_virtual_environment_firewall_options.released_logging_cribl_stream_container["cribl-stream-01"]
}

moved {
  from = module.homelab.module.firewall.proxmox_virtual_environment_firewall_options.cribl_stream_container["cribl-stream-02"]
  to   = module.homelab.module.firewall.proxmox_virtual_environment_firewall_options.released_logging_cribl_stream_container["cribl-stream-02"]
}

moved {
  from = module.homelab.module.firewall.proxmox_virtual_environment_firewall_rules.cribl_stream_container["cribl-stream-01"]
  to   = module.homelab.module.firewall.proxmox_virtual_environment_firewall_rules.released_logging_cribl_stream_container["cribl-stream-01"]
}

moved {
  from = module.homelab.module.firewall.proxmox_virtual_environment_firewall_rules.cribl_stream_container["cribl-stream-02"]
  to   = module.homelab.module.firewall.proxmox_virtual_environment_firewall_rules.released_logging_cribl_stream_container["cribl-stream-02"]
}

moved {
  from = module.homelab.module.firewall.proxmox_virtual_environment_firewall_options.splunk_vm["splunk-sh"]
  to   = module.homelab.module.firewall.proxmox_virtual_environment_firewall_options.released_logging_splunk_vm["splunk-sh"]
}

moved {
  from = module.homelab.module.firewall.proxmox_virtual_environment_firewall_rules.splunk_vm["splunk-sh"]
  to   = module.homelab.module.firewall.proxmox_virtual_environment_firewall_rules.released_logging_splunk_vm["splunk-sh"]
}

removed {
  from = module.homelab.module.containers.proxmox_virtual_environment_container.released_logging

  lifecycle {
    destroy = false
  }
}

removed {
  from = module.homelab.module.vms.proxmox_virtual_environment_vm.released_logging

  lifecycle {
    destroy = false
  }
}

removed {
  from = module.homelab.module.firewall.proxmox_virtual_environment_firewall_options.released_logging_pipeline_container

  lifecycle {
    destroy = false
  }
}

removed {
  from = module.homelab.module.firewall.proxmox_virtual_environment_firewall_rules.released_logging_pipeline_container

  lifecycle {
    destroy = false
  }
}

removed {
  from = module.homelab.module.firewall.proxmox_virtual_environment_firewall_options.released_logging_cribl_stream_container

  lifecycle {
    destroy = false
  }
}

removed {
  from = module.homelab.module.firewall.proxmox_virtual_environment_firewall_rules.released_logging_cribl_stream_container

  lifecycle {
    destroy = false
  }
}

removed {
  from = module.homelab.module.firewall.proxmox_virtual_environment_firewall_options.released_logging_splunk_vm

  lifecycle {
    destroy = false
  }
}

removed {
  from = module.homelab.module.firewall.proxmox_virtual_environment_firewall_rules.released_logging_splunk_vm

  lifecycle {
    destroy = false
  }
}
