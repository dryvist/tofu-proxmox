locals {
  deployment     = jsondecode(local.deployment_body)
  public_ingress = try(local.deployment.public_ingress, null)

  openbao_cluster         = try(local.deployment.openbao_cluster, {})
  openbao_cluster_enabled = try(local.openbao_cluster.enabled, false)
  openbao_name_prefix     = try(local.openbao_cluster.name_prefix, "openbao-")
  openbao_vm_id_base      = try(local.openbao_cluster.vm_id_base, 110000)
  openbao_cluster_peers = local.openbao_cluster_enabled ? flatten([
    for node_name, items in local.openbao_cluster.placement : [
      for item in items : {
        node_name = node_name
        # Integer item: an ordinal suffix. Object item: vm_id is given, and the
        # suffix is what remains above vm_id_base (the host octet). try() keeps
        # both item shapes in one number-typed result.
        suffix  = try(item.vm_id - local.openbao_vm_id_base, item)
        vm_id   = try(item.vm_id, local.openbao_vm_id_base + item)
        migrate = try(item.migrate, try(local.openbao_cluster.container_defaults.migrate, null))
        name = (
          try(item.vm_id, null) == null
          ? format("%s%02d", local.openbao_name_prefix, item)
          : try(item.hostname, format("%s-%d", trimsuffix(local.openbao_name_prefix, "-"), item.vm_id))
        )
      }
    ]
  ]) : []
  # Object items whose vm_id is not a usable peer: at or below vm_id_base, or a
  # host octet outside 2..254. The deployment_validated precondition fails on any.
  openbao_bad_vm_ids = [
    for item in flatten([
      for node_name, items in try(local.openbao_cluster.placement, {}) : items
    ]) : item.vm_id
    if try(item.vm_id, null) == null ? false : (
      item.vm_id <= local.openbao_vm_id_base ||
      item.vm_id - local.openbao_vm_id_base < 2 ||
      item.vm_id - local.openbao_vm_id_base > 254
    )
  ]
  # Integer items keep the ordinal key. The live voters already run under
  # "<prefix><NN>", and the map key IS the container's resource address
  # (module.containers[0]...containers[<key>]), so re-keying one plans a
  # destroy-and-recreate. Object items take <app>-<vm_id> unless they set a
  # hostname. See docs/GUEST_NAMING.md.
  openbao_generated_containers = local.openbao_cluster_enabled ? {
    for peer in local.openbao_cluster_peers :
    peer.name => merge(
      try(local.openbao_cluster.container_defaults, {}),
      {
        vm_id     = peer.vm_id
        vlan      = local.openbao_cluster.vlan
        hostname  = peer.name
        node_name = peer.node_name
        migrate   = peer.migrate
        # Generated cluster peers are shared platform guests.
        group = "security"
        # Static and derived (cidrhost over the cluster's own VLAN + peer
        # suffix), not dhcp + a reserved octet — see docs/DR_HA.md W6 for why.
        ip_config = {
          ipv4_address = format(
            "%s/%s",
            cidrhost(local.deployment.network_cidrs[local.openbao_cluster.vlan], peer.suffix),
            split("/", local.deployment.network_cidrs[local.openbao_cluster.vlan])[1],
          )
        }
        root_disk = {
          size         = tonumber(local.openbao_cluster.root_disk.size)
          datastore_id = try(local.openbao_cluster.root_disk_datastore_by_node[peer.node_name], try(local.openbao_cluster.root_disk.datastore_id, null))
        }
      }
    )
  } : {}

  containers = merge(
    try(local.deployment.containers, {}),
    local.openbao_generated_containers,
    local.node_service_containers,
  )
}
