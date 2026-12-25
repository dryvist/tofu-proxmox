# Home Assistant guests can have a second interface on the device network. The
# gateway firewall filters net0. Nothing filters traffic inside the device
# network, so this guest firewall closes every other interface except for the
# traffic listed here. Apple Home connects to each paired HomeKit bridge and camera.
locals {
  homeassistant_device_rules = [
    { proto = "udp", dport = "5353", comment = "mDNS discovery" },
    { proto = "udp", dport = "4002", comment = "Govee LAN replies" },
    { proto = "tcp", dport = "21065:21066", comment = "Paired HomeKit bridges" },
    { proto = "tcp", dport = "21067:21073", comment = "Ring cameras in Apple Home, one port each" },
  ]
}

resource "proxmox_virtual_environment_firewall_options" "homeassistant_container" {
  for_each = local.scoped_homeassistant_containers

  node_name     = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id  = each.value
  enabled       = local.firewall_defaults.enabled
  input_policy  = local.firewall_defaults.input_policy
  output_policy = "ACCEPT"
  log_level_in  = local.firewall_defaults.log_level_in
  log_level_out = local.firewall_defaults.log_level_out

  # The rules come first: with the input policy on DROP and no rule in place,
  # net0 would be closed too.
  depends_on = [
    proxmox_virtual_environment_cluster_firewall.main,
    proxmox_virtual_environment_firewall_rules.homeassistant_container,
  ]
}

resource "proxmox_virtual_environment_firewall_rules" "homeassistant_container" {
  for_each = local.scoped_homeassistant_containers

  node_name    = lookup(var.container_nodes, tostring(each.value), var.node_name)
  container_id = each.value

  rule {
    type    = "in"
    action  = "ACCEPT"
    iface   = "net0"
    comment = "Primary interface (filtered by the gateway)"
  }

  dynamic "rule" {
    for_each = local.homeassistant_device_rules
    content {
      type    = "in"
      action  = "ACCEPT"
      iface   = "net1"
      proto   = rule.value.proto
      dport   = rule.value.dport
      comment = rule.value.comment
    }
  }
}
