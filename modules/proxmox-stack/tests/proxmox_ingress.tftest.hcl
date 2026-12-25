# Tests for pve-metrics-server.tf's Cribl target derivation.
#
# The Graphite target must be an HAProxy guest's own FQDN (TCP frontend),
# never a "*.pve" ingress vhost name (HTTP-only, no DNS record). Covers both
# the happy path (one haproxy-tagged container) and the empty estate (no
# haproxy-tagged container -> the resource plans nothing).
#
# command = plan is sufficient: the resource's inputs are all known at plan
# time (no computed provider attributes feed into `server`).

mock_provider "proxmox" {
  mock_data "proxmox_virtual_environment_datastores" {
    defaults = {
      datastores = [
        { id = "local", type = "dir", content_types = ["iso", "vztmpl", "backup"] },
        { id = "local-zfs", type = "zfspool", content_types = ["images", "rootdir"] },
      ]
    }
  }
}
mock_provider "tls" {}
mock_provider "random" {}
# aws is only used by the S3 inventory publish (inventory_publish.tf);
# mock it so tests need no AWS credentials in CI or locally.
mock_provider "aws" {}
mock_provider "null" {}

override_module {
  target = module.storage
  outputs = {
    cloud_init_file_id   = null
    datastores_available = {}
    storage_validated    = true
  }
}

override_module {
  target = module.splunk_vm
  outputs = {
    vm_id       = 200
    name        = "splunk-vm"
    ip_address  = "192.168.40.200"
    mac_address = "BC:24:11:00:00:C8"
    tiered_disks = {
      fast = { datastore_id = "fast-splunk", interface = "virtio2", size = 1024, backup = true }
      bulk = { datastore_id = "bulk-splunk", interface = "virtio3", size = 2048, backup = false }
    }
  }
}

override_module {
  target = module.firewall
  outputs = {
    cluster_firewall_enabled            = true
    vm_firewall_enabled                 = true
    container_firewall_enabled          = true
    pipeline_container_firewall_enabled = true
  }
}

override_module {
  target = module.acme_certificates
  outputs = {
    acme_accounts = {}
    dns_plugins   = {}
    certificates  = {}
  }
}

variables {
  network_cidrs           = { for name, id in var.vlan_ids : name => "192.168.${id}.0/24" }
  vm_ssh_public_key       = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAITestKeyData test@test"
  proxmox_user            = "root"
  proxmox_ssh_private_key = "-----BEGIN TEST SAMPLE-----\ntest\n-----END TEST SAMPLE-----"
  domain                  = "example.com"
  containers = {
    authelia = {
      vm_id     = 998
      group     = "proxmox"
      node_name = "test"
      vlan      = keys(var.vlan_ids)[0]
      dhcp      = true
      tags      = ["authelia"]
    }
  }
}

run "cluster_identity_and_profile_share_canonical_hostname" {
  command = plan
  variables {
    proxmox_ingress = {
      fqdn             = "cluster.example.com"
      aliases          = ["hypervisor.example.com"]
      credential_mount = "secret"
      credential_path  = "apps/cluster-client"
    }
    nodes = {
      primary     = { role = "node-1" }
      unavailable = { role = "node-2", commissioned = false }
    }
  }
  assert {
    condition     = length([for r in local.ingress : r if r.name == "proxmox"]) == 1
    error_message = "Aliases must retain exactly one cluster backend pool."
  }
  assert {
    condition     = one([for r in local.ingress : r if r.name == "proxmox"]).fqdn == "cluster.example.com" && one([for r in local.ingress : r if r.name == "proxmox"]).tls_domains == tolist(["cluster.example.com", "hypervisor.example.com"])
    error_message = "The route certificate must cover canonical and alias hostnames."
  }
  assert {
    condition     = one([for r in local.ingress : r if r.name == "proxmox"]).backends == ["node-1.example.com"] && local.ansible_inventory.workstation_connections.proxman.url == "https://cluster.example.com"
    error_message = "Only commissioned nodes serve the shared profile's canonical endpoint."
  }
}

run "unconfigured_profile_is_absent" {
  command = plan
  assert {
    condition     = length(local.ansible_inventory.workstation_connections) == 0
    error_message = "No workstation profile should be guessed without private configuration."
  }
}

run "homebox_ingress_uses_service_port_and_default_sso" {
  command = plan

  variables {
    containers = {
      homebox = {
        vm_id     = 999
        group     = "proxmox"
        node_name = "test"
        vlan      = keys(var.vlan_ids)[0]
        dhcp      = true
        tags      = ["homebox"]
      }
    }
    nodes = {
      test = { role = "test" }
    }
  }

  assert {
    condition     = output.ansible_inventory.constants.service_ports.homebox_web == 7745
    error_message = "Homebox service port must be published as 7745"
  }

  assert {
    condition     = length([for r in output.ansible_inventory.ingress : r if r.name == "homebox" && r.owner == "homebox" && r.port == 7745 && r.sso]) == 1
    error_message = "Homebox must publish one SSO-gated ingress row on its service port"
  }

  assert {
    condition     = local.homebox_container_ids == { homebox = 999 }
    error_message = "Homebox firewall selection must follow the homebox tag"
  }
}

run "immich_ingress_uses_service_port_and_no_sso_gate" {
  command = plan

  variables {
    containers = {
      immich = {
        vm_id     = 999
        group     = "proxmox"
        node_name = "test"
        vlan      = keys(var.vlan_ids)[0]
        dhcp      = true
        tags      = ["docker", "immich"]
      }
    }
    nodes = {
      test = { role = "test" }
    }
  }

  assert {
    condition     = output.ansible_inventory.constants.service_ports.immich_web == 2283
    error_message = "Immich service port must be published as 2283"
  }

  # Immich does native OIDC and its mobile apps cannot complete the Authelia
  # browser login, so the route must NOT carry the forwardAuth gate (same
  # treatment as the hass route).
  assert {
    condition     = length([for r in output.ansible_inventory.ingress : r if r.name == "immich" && r.owner == "immich" && r.port == 2283 && !r.sso]) == 1
    error_message = "Immich must publish exactly one ingress row on its service port with SSO off: the app authenticates natively via OIDC and cannot pass the forwardAuth gate."
  }
}

run "crawl4ai_ingress_uses_api_port_and_default_sso" {
  command = plan

  variables {
    containers = {
      authelia = {
        vm_id     = 998
        group     = "proxmox"
        node_name = "test-node"
        vlan      = keys(var.vlan_ids)[0]
        dhcp      = true
        tags      = ["authelia"]
      }
      crawl4ai = {
        vm_id     = 505070
        group     = "proxmox"
        node_name = "test-node"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "ai", "ai-orchestration", "crawl4ai", "docker"]
      }
    }
  }

  assert {
    condition = (
      local.ai_orchestration_container_ids == {} &&
      local.crawl4ai_container_ids == { crawl4ai = 505070 }
    )
    error_message = "The Crawl4AI tag set must select its dedicated firewall map and stay out of shared AI orchestration rules."
  }

  assert {
    condition = length([
      for route in output.ansible_inventory.ingress : route
      if route.name == "crawl4ai" && route.owner == "crawl4ai" &&
      route.port == local.pipeline_constants.service_ports.crawl4ai_api && route.sso
    ]) == 1
    error_message = "Crawl4AI must publish one API route on its configured port with the default SSO gate."
  }
}

run "external_ingress_is_optional_and_sso_gated" {
  command = plan
  variables {
    external_ingress = {
      example-service = { address = "host.example.com", port = 8787 }
    }
  }
  assert {
    condition     = length([for route in output.ansible_inventory.ingress : route if route.name == "authelia"]) == 1
    error_message = "SSO-gated external routes require an assembled Authelia route."
  }
  assert {
    condition     = one([for route in output.ansible_inventory.ingress : route if route.name == "example-service"]).ip == "host.example.com" && one([for route in output.ansible_inventory.ingress : route if route.name == "example-service"]).port == 8787 && one([for route in output.ansible_inventory.ingress : route if route.name == "example-service"]).sso && one([for route in output.ansible_inventory.ingress : route if route.name == "example-service"]).scheme == "http"
    error_message = "An external service must publish the declared HTTP backend behind SSO."
  }
  assert {
    condition = jsonencode([
      for route in output.ansible_inventory.ingress : {
        for key, value in route : key => value
        if key != "section" && !contains(keys(local.ingress_public[0]), key)
      } if route.name != "example-service"
      ]) == jsonencode([
      for route in local.ingress_pre : {
        for key, value in route : key => value
        if !contains(keys(local.ingress_public[0]), key)
      } if route.name != "example-service"
    ])
    error_message = "An external route must not change existing routes."
  }
}

run "external_ingress_requires_authelia" {
  command = plan
  variables {
    containers = {}
    external_ingress = {
      example-service = { address = "host.example.com", port = 8787 }
    }
  }
  expect_failures = [var.external_ingress]
}

run "external_ingress_without_sso_needs_no_authelia" {
  command = plan
  variables {
    containers = {}
    external_ingress = {
      example-service = { address = "host.example.com", port = 8787, sso = false }
    }
  }
  assert {
    condition     = !one([for route in output.ansible_inventory.ingress : route if route.name == "example-service"]).sso
    error_message = "An external row with its own login plans without an Authelia route."
  }
}

run "external_ingress_cannot_replace_existing_route" {
  command = plan
  variables {
    external_ingress = {
      splunk = { address = "host.example.com", port = 8787 }
    }
  }
  expect_failures = [var.external_ingress]
}

run "external_ingress_cannot_claim_inactive_service_name" {
  command = plan
  variables {
    external_ingress = {
      herdr = { address = "host.example.com", port = 8787 }
    }
  }
  expect_failures = [var.external_ingress]
}

run "external_ingress_cannot_claim_inactive_generated_homarr_route" {
  command = plan
  variables {
    external_ingress = {
      homarr-v2 = { address = "host.example.com", port = 8787 }
    }
  }
  expect_failures = [var.external_ingress]
}

run "external_ingress_cannot_claim_explicit_fqdn_label" {
  command = plan
  variables {
    nodes = { test = { role = "test" } }
    proxmox_ingress = {
      fqdn             = "example-service.other.example.com"
      credential_mount = "secret"
      credential_path  = "apps/cluster-client"
    }
    external_ingress = {
      example-service = { address = "host.example.com", port = 8787 }
    }
  }
  expect_failures = [var.external_ingress]
}

run "external_ingress_cannot_claim_alias_label" {
  command = plan
  variables {
    nodes = { test = { role = "test" } }
    proxmox_ingress = {
      fqdn             = "cluster.other.example.com"
      aliases          = ["example-service.other.example.com"]
      credential_mount = "secret"
      credential_path  = "apps/cluster-client"
    }
    external_ingress = {
      example-service = { address = "host.example.com", port = 8787 }
    }
  }
  expect_failures = [var.external_ingress]
}

run "external_ingress_rejects_invalid_port" {
  command = plan
  variables {
    external_ingress = {
      example-service = { address = "host.example.com", port = 65536 }
    }
  }
  expect_failures = [var.external_ingress]
}

run "routes_without_a_deployed_backend_are_named_as_dropped" {
  command = plan

  variables {
    containers = {
      homebox = {
        vm_id     = 999
        group     = "proxmox"
        node_name = "test"
        vlan      = keys(var.vlan_ids)[0]
        dhcp      = true
        tags      = ["homebox"]
      }
    }
    nodes = {
      test = { role = "test" }
    }
  }

  assert {
    condition     = contains(local.ingress_dropped_routes, "wall")
    error_message = "A route whose backend container is not deployed must be named as dropped"
  }

  assert {
    condition     = length([for r in output.ansible_inventory.ingress : r if r.name == "wall"]) == 0
    error_message = "The dropped route must also be absent from the published ingress, or the name would be wrong"
  }

  assert {
    condition     = !contains(local.ingress_dropped_routes, "homebox")
    error_message = "A route whose backend is deployed must not be named as dropped"
  }
}

run "zcode_route_has_an_explicit_dashboard_group" {
  command = plan

  assert {
    condition     = local.ingress_route_groups.zcode == "ai"
    error_message = "zcode must have an explicit dashboard group in ingress_route_groups"
  }
}

# ingress-public.tf: only a route whose row sets public = true is published on
# the public domain, behind Access, and the two unsafe combinations fail the
# plan.

run "unset_publishes_nothing" {
  command = plan

  assert {
    condition     = output.public_routes == [] && alltrue([for r in output.ansible_inventory.ingress : r.public_fqdn == null])
    error_message = "Without public_ingress no route gets a public name."
  }
}

run "only_marked_routes_are_public" {
  command = plan
  variables {
    public_ingress = { domain = "pub.example" }
    containers = {
      authelia = { vm_id = 998, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["authelia"] }
      homebox  = { vm_id = 999, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["homebox"] }
    }
    nodes = { test = { role = "node-1" } }
    external_ingress = {
      nas    = { address = "nas.example.com", port = 5000 }
      photos = { address = "photos.example.com", port = 2342, public = true }
    }
  }

  assert {
    condition     = one(output.public_routes) == { name = "photos", public_fqdn = "photos.pub.example", path_prefix = null, access = true }
    error_message = "Only the row marked public = true is published, on its internal hostname, behind Access."
  }

  assert {
    condition     = one([for r in output.ansible_inventory.ingress : r if r.name == "photos"]).public_fqdn == "photos.pub.example"
    error_message = "The inventory carries the public name of a published row."
  }

  assert {
    condition     = output.ansible_inventory.public_ingress == { domain = "pub.example", origin_port = 8480 }
    error_message = "The inventory publishes the domain and the loopback port the tunnel forwards to."
  }

  assert {
    condition     = !issensitive(output.public_routes)
    error_message = "The Cloudflare module iterates these rows, so they must not be sensitive."
  }
}

run "table_routes_are_private_and_keep_their_flags" {
  command = plan

  variables {
    domain         = "example.com"
    public_ingress = { domain = "pub.example" }
    # Keep nine fixture voters split three per node so this route test also
    # satisfies the independent one-node-loss spread guard.
    containers = {
      authelia      = { vm_id = 998, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["authelia"] }
      idrac-kvm     = { vm_id = 997, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["idrac-kvm"] }
      s3            = { vm_id = 996, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["s3"] }
      pbs           = { vm_id = 995, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["pbs"] }
      plex          = { vm_id = 2010, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true }
      ntfy          = { vm_id = 2011, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true }
      qdrant        = { vm_id = 2012, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true }
      homeassistant = { vm_id = 2013, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true }
      vikunja       = { vm_id = 2014, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true }
      youtrack      = { vm_id = 2015, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true }
      leantime      = { vm_id = 2016, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true }
      homarr-v2     = { vm_id = 2017, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["terraform", "container", "homarr", "dashboard"] }
      openbao-1     = { vm_id = 994, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["openbao"] }
      openbao-2     = { vm_id = 2001, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["openbao"] }
      openbao-3     = { vm_id = 2002, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["openbao"] }
      openbao-4     = { vm_id = 2003, group = "proxmox", node_name = "test-2", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["openbao"] }
      openbao-5     = { vm_id = 2004, group = "proxmox", node_name = "test-2", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["openbao"] }
      openbao-6     = { vm_id = 2005, group = "proxmox", node_name = "test-2", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["openbao"] }
      openbao-7     = { vm_id = 2006, group = "proxmox", node_name = "test-3", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["openbao"] }
      openbao-8     = { vm_id = 2007, group = "proxmox", node_name = "test-3", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["openbao"] }
      openbao-9     = { vm_id = 2008, group = "proxmox", node_name = "test-3", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["openbao"] }
    }
    vms = {
      "iac-platform" = { vm_id = 993, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true }
    }
    nodes = {
      test   = { role = "node-1" }
      test-2 = { role = "node-2" }
      test-3 = { role = "node-3" }
    }
  }

  assert {
    condition     = output.public_routes == []
    error_message = "No table route is public."
  }

  assert {
    condition = toset([
      for route in local.ingress : route.name if route.ui && !route.sso
      ]) == toset([
      "authelia",
      "openbao",
      "ntfy",
      "qdrant",
      "plex",
      "vikunja",
      "youtrack",
      "leantime",
      "hass",
      "proxmox",
      "pbs",
      "homarr-v2",
    ])
    error_message = "Per-row ui flags must preserve the complete human-unauthenticated ingress set."
  }

  assert {
    condition = (
      toset([
        for route in local.ingress : route.name
        if route.owner == "homeassistant" && route.port == local.pipeline_constants.service_ports.homeassistant_web && !route.sso
      ]) == toset(["hass", "homeassistant"]) &&
      one([for route in local.ingress : route if route.name == "hass"]).ui &&
      !one([for route in local.ingress : route if route.name == "homeassistant"]).ui
    )
    error_message = "Home Assistant must keep both unauthenticated aliases on one backend, with only hass on dashboards."
  }

  assert {
    condition = length([
      for route in local.ingress : route
      if route.name == "bambuddy" && route.hostname == "3d" && route.owner == "homeassistant" &&
      route.port == local.pipeline_constants.service_ports.bambuddy_web && route.port == 8000 && route.sso
    ]) == 1
    error_message = "Bambuddy must publish one SSO-gated ingress route under the 3d hostname on its declared backend and port."
  }
}

run "access_off_needs_the_apps_own_login" {
  command = plan
  variables {
    public_ingress = { domain = "pub.example" }
    containers = {
      authelia = { vm_id = 998, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["authelia"] }
    }
    external_ingress = {
      photos = { address = "photos.example.com", port = 2342, public = true, access = false }
    }
  }

  expect_failures = [output.public_routes]
}

run "access_off_with_the_apps_own_login_publishes" {
  command = plan
  variables {
    public_ingress = { domain = "pub.example" }
    containers = {
      authelia = { vm_id = 998, group = "proxmox", node_name = "test", vlan = keys(var.vlan_ids)[0], dhcp = true, tags = ["authelia"] }
    }
    external_ingress = {
      photos = { address = "photos.example.com", port = 2342, public = true, sso = false, access = false }
    }
  }

  assert {
    condition = (
      one([for r in output.public_routes : r if r.name == "photos"]) == { name = "photos", public_fqdn = "photos.pub.example", path_prefix = null, access = false } &&
      !one([for r in output.ansible_inventory.ingress : r if r.name == "photos"]).sso
    )
    error_message = "An external row that turns off both Authelia and Access is published on its own login."
  }
}
