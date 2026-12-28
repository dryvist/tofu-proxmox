# Tests for locals.tf - per-VLAN IP derivation and pipeline constants
#
# All runs use mock providers (no real infrastructure needed).
# command = plan is sufficient since locals are evaluated at plan time.
#
# network_cidrs fixture is DERIVED from vlan_ids as 192.168.<vlan_id>.0/24, so the
# third octet always equals the VLAN id (RFC1918 192.168/16, never the real range).
# Real subnets come from OpenBao NETWORK_CIDR_* at runtime; these fakes exercise the
# cidrhost() math identically. Every guest IP is cidrhost(network_cidrs[vlan], vm_id);
# gateway is the .1.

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

# Override data sources and modules that require real provider connections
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
  # vlan_ids uses its variable default (single source of truth); network_cidrs is
  # derived from it as 192.168.<vlan_id>.0/24 — no duplicated VLAN/CIDR list.
  network_cidrs           = { for name, id in var.vlan_ids : name => "192.168.${id}.0/24" }
  vm_ssh_public_key       = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAITestKeyData test@test"
  proxmox_user            = "root"
  proxmox_ssh_private_key = "-----BEGIN TEST SAMPLE-----\ntest\n-----END TEST SAMPLE-----"
}

# --- per-guest IP derivation tests ---

run "container_ipv4_uses_vlan_cidr" {
  command = plan

  variables {
    # A domain is required to exercise the FQDN branch: with the default empty
    # domain a leased guest advertises a bare hostname, which would not prove the
    # name-not-address contract below.
    domain = "example.com"
    containers = {
      "technitium-dns" = { node_name = "proxmox-1", vm_id = 103, group = "proxmox", hostname = "technitium-dns", vlan = "dns" }
      # Rebuilt pipeline-tier guest: siem VLAN (40), DHCP-first with a positional
      # VMID (candidate id — final allocation confirmed against the private
      # allocation table before the rebuild apply).
      "haproxy" = { node_name = "proxmox-1", vm_id = 421040, group = "proxmox", hostname = "haproxy", vlan = "siem", dhcp = true }
    }
  }

  assert {
    condition     = local.container_ipv4["technitium-dns"] == "192.168.2.103/24"
    error_message = "dns-VLAN container 103 should be 192.168.2.103/24, got ${local.container_ipv4["technitium-dns"]}"
  }

  assert {
    condition     = local.container_gateway["technitium-dns"] == "192.168.2.1"
    error_message = "dns-VLAN gateway should be 192.168.2.1, got ${local.container_gateway["technitium-dns"]}"
  }

  # A guest resolves via its own VLAN gateway (which forwards the internal zone
  # onward), never via a resolver address baked in at provision time and never
  # via the node's own VLAN gateway, which a guest elsewhere may not reach.
  # Asserted by derivation, not a literal, so no real address appears here.
  assert {
    condition     = local.container_gateway["technitium-dns"] == cidrhost(var.network_cidrs["dns"], 1)
    error_message = "guest resolver must be its own VLAN gateway, got ${local.container_gateway["technitium-dns"]}"
  }

  # DHCP-first guest short-circuits cidrhost — the positional VMID must never
  # be interpreted as a /24 host number.
  assert {
    condition     = local.container_ipv4["haproxy"] == "dhcp"
    error_message = "dhcp-first siem-VLAN guest must pass through as 'dhcp', got ${local.container_ipv4["haproxy"]}"
  }

  # A leased guest advertises a NAME, never an address — there is no second
  # place holding one for it.
  assert {
    condition     = local.container_address["haproxy"] == "haproxy.${var.domain}"
    error_message = "dhcp guest must advertise its FQDN, got ${local.container_address["haproxy"]}"
  }
}

run "vm_ipv4_uses_vlan_cidr" {
  command = plan

  variables {
    vms = {
      "docker-host" = { node_name = "proxmox-1", vm_id = 250, group = "proxmox", name = "docker", vlan = "nonprod" }
      "idrac-kvm"   = { node_name = "proxmox-1", vm_id = 251, group = "proxmox", name = "idrac-kvm", vlan = "apps" }
    }
  }

  assert {
    condition     = local.vm_ipv4["docker-host"] == "192.168.90.250/24"
    error_message = "nonprod-VLAN VM 250 should be 192.168.90.250/24, got ${local.vm_ipv4["docker-host"]}"
  }

  assert {
    condition     = local.vm_gateway["docker-host"] == "192.168.90.1"
    error_message = "nonprod-VLAN gateway should be 192.168.90.1, got ${local.vm_gateway["docker-host"]}"
  }

  assert {
    condition     = local.vm_ipv4["idrac-kvm"] == "192.168.60.251/24"
    error_message = "apps-VLAN VM 251 should be 192.168.60.251/24, got ${local.vm_ipv4["idrac-kvm"]}"
  }
}

# --- splunk derivation tests (siem VLAN) ---

run "splunk_derived_ip_uses_siem_vlan" {
  command = plan

  assert {
    condition     = local.splunk_derived_ip == "192.168.40.99/24"
    error_message = "splunk_derived_ip should be siem-VLAN 192.168.40.99/24 (placeholder default splunk_vm_id), got ${local.splunk_derived_ip}"
  }

  assert {
    condition     = local.splunk_network_gateway == "192.168.40.1"
    error_message = "splunk_network_gateway should be siem-VLAN .1 (192.168.40.1), got ${local.splunk_network_gateway}"
  }
}

run "splunk_derived_ip_different_id" {
  command = plan

  variables {
    splunk_vm_id = 205
  }

  assert {
    condition     = local.splunk_derived_ip == "192.168.40.205/24"
    error_message = "splunk_derived_ip should track splunk_vm_id (205), got ${local.splunk_derived_ip}"
  }
}

# --- management_network test (compute VLAN CIDR) ---

run "management_network_is_compute_cidr" {
  command = plan

  assert {
    condition     = local.management_network == "192.168.10.0/24"
    error_message = "management_network should be the compute VLAN CIDR 192.168.10.0/24, got ${local.management_network}"
  }
}

# --- splunk_network_ips tests (siem VLAN, host-form) ---

run "splunk_network_ips_default_no_containers" {
  command = plan

  variables {
    containers = {}
  }

  assert {
    condition     = length(local.splunk_network_ips) == 1
    error_message = "splunk_network_ips with no splunk containers should have exactly 1 entry, got ${length(local.splunk_network_ips)}"
  }

  assert {
    condition     = contains(local.splunk_network_ips, "192.168.40.99")
    error_message = "splunk_network_ips should contain splunk VM IP 192.168.40.99 (placeholder default)"
  }
}

run "splunk_network_ips_includes_splunk_tagged_container" {
  command = plan

  variables {
    containers = {
      "splunk-mgmt" = {
        vm_id     = 199
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "splunk-mgmt"
        vlan      = "siem"
        tags      = ["terraform", "splunk", "container"]
      }
    }
  }

  assert {
    condition     = contains(local.splunk_network_ips, "192.168.40.99")
    error_message = "splunk_network_ips must include splunk VM IP"
  }

  assert {
    condition     = contains(local.splunk_network_ips, "192.168.40.199")
    error_message = "splunk_network_ips must include splunk-tagged container IP on siem VLAN"
  }

  assert {
    condition     = length(local.splunk_network_ips) == 2
    error_message = "splunk_network_ips should have exactly 2 entries"
  }
}

# --- pipeline_constants tests ---

run "pipeline_constants_service_ports" {
  command = plan

  assert {
    condition     = local.pipeline_constants.service_ports.splunk_hec == 8088
    error_message = "splunk_hec port should be 8088"
  }

  assert {
    condition     = local.pipeline_constants.service_ports.splunk_web == 8000
    error_message = "splunk_web port should be 8000"
  }

  assert {
    condition     = local.pipeline_constants.service_ports.haproxy_stats == 8404
    error_message = "haproxy_stats port should be 8404"
  }

  assert {
    condition     = local.pipeline_constants.service_ports.clickhouse_metrics == 9363
    error_message = "clickhouse_metrics port should be 9363"
  }

  assert {
    condition     = local.pipeline_constants.service_ports.llm_fast_trial_api == 10436
    error_message = "llm_fast_trial_api port should be 10436"
  }

  assert {
    condition     = local.pipeline_constants.service_ports.crawl4ai_api == 11235
    error_message = "crawl4ai_api port should be 11235"
  }
}

run "pipeline_constants_monitoring_ports" {
  command = plan

  assert {
    condition     = local.pipeline_constants.service_ports.smokeping_web == 80
    error_message = "smokeping_web port should be 80"
  }

  assert {
    condition     = local.pipeline_constants.service_ports.speedtest_exporter == 9798
    error_message = "speedtest_exporter port should be 9798"
  }

  # Hardened Prometheus-native stack exporters (see docs/SMOKEPING.md)
  assert {
    condition     = local.pipeline_constants.service_ports.smokeping_prober == 9374
    error_message = "smokeping_prober port should be 9374"
  }

  assert {
    condition     = local.pipeline_constants.service_ports.blackbox_exporter == 9115
    error_message = "blackbox_exporter port should be 9115"
  }

  assert {
    condition     = local.pipeline_constants.service_ports.atlas_exporter == 9400
    error_message = "atlas_exporter port should be 9400"
  }

  assert {
    condition     = local.pipeline_constants.service_ports.dcgm_exporter == 9400
    error_message = "dcgm_exporter port should be 9400"
  }

  assert {
    condition     = local.pipeline_constants.service_ports.irtt == 2112
    error_message = "irtt port should be 2112"
  }
}

run "pipeline_constants_syslog_ports" {
  command = plan

  # Legacy flat map is derived from syslog_port_map (high ports + default 514)
  assert {
    condition     = local.pipeline_constants.syslog_ports.unifi == 1514
    error_message = "unifi syslog port should be 1514"
  }

  assert {
    condition     = local.pipeline_constants.syslog_ports.palo_alto == 1515
    error_message = "palo_alto syslog port should be 1515"
  }

  assert {
    condition     = local.pipeline_constants.syslog_ports.default == 514
    error_message = "default syslog port should be 514"
  }
}

run "pipeline_constants_syslog_port_map" {
  command = plan

  assert {
    condition     = local.pipeline_constants.syslog_port_map.unifi.standard == 514
    error_message = "unifi standard frontend should be 514"
  }

  assert {
    condition     = local.pipeline_constants.syslog_port_map.unifi.high == 1514
    error_message = "unifi high backend should be 1514"
  }

  assert {
    condition     = local.pipeline_constants.syslog_port_map.palo_alto.index == "firewall"
    error_message = "palo_alto must route to the firewall index"
  }

  assert {
    condition     = local.pipeline_constants.syslog_port_map.windows.sourcetype == "syslog"
    error_message = "windows sourcetype should be syslog"
  }

  # Every family keeps the high = standard + 1000 convention
  assert {
    condition = alltrue([
      for k, v in local.pipeline_constants.syslog_port_map : v.high == v.standard + 1000
    ])
    error_message = "every syslog_port_map family must keep high == standard + 1000"
  }
}

run "pipeline_constants_netflow_ports" {
  command = plan

  assert {
    condition     = local.pipeline_constants.netflow_ports.unifi == 2055
    error_message = "unifi netflow port should be 2055"
  }
}

run "pipeline_constants_notification_ports" {
  command = plan

  assert {
    condition     = local.pipeline_constants.notification_ports.mailpit_smtp == 1025
    error_message = "mailpit_smtp port should be 1025"
  }

  assert {
    condition     = local.pipeline_constants.notification_ports.mailpit_web == 8025
    error_message = "mailpit_web port should be 8025"
  }

  assert {
    condition     = local.pipeline_constants.notification_ports.ntfy_http == 8080
    error_message = "ntfy_http port should be 8080"
  }
}

run "pipeline_constants_cribl_ports" {
  command = plan

  assert {
    condition     = local.pipeline_constants.service_ports.cribl_edge_api == 9420
    error_message = "cribl_edge_api port should be 9420"
  }

  assert {
    condition     = local.pipeline_constants.service_ports.cribl_stream_api == 9000
    error_message = "cribl_stream_api port should be 9000"
  }
}

run "pipeline_constants_vector_db_ports" {
  command = plan

  assert {
    condition     = local.pipeline_constants.vector_db_ports.qdrant_http == 6333
    error_message = "qdrant_http port should be 6333"
  }

  assert {
    condition     = local.pipeline_constants.vector_db_ports.qdrant_grpc == 6334
    error_message = "qdrant_grpc port should be 6334"
  }
}

run "pipeline_constants_memory_ports" {
  command = plan

  assert {
    condition     = local.pipeline_constants.memory_ports.hindsight_api == 8888
    error_message = "hindsight_api port should be 8888"
  }

  assert {
    condition     = local.pipeline_constants.memory_ports.hindsight_cp == 9999
    error_message = "hindsight_cp port should be 9999"
  }
}

run "pipeline_constants_db_ports" {
  command = plan

  assert {
    condition     = local.pipeline_constants.service_ports.postgres_default == 5432
    error_message = "postgres_default port should be 5432"
  }

  assert {
    condition     = local.pipeline_constants.service_ports.redis_default == 6379
    error_message = "redis_default port should be 6379"
  }
}

run "pipeline_constants_serving" {
  command = plan

  # The active serving profile and MLX publish separate admission ceilings.
  # Each consumer derives from the matching field.
  assert {
    condition     = local.pipeline_constants.serving.llm_concurrency == 16
    error_message = "serving.llm_concurrency should follow the active sixteen-slot profile"
  }
  assert {
    condition     = local.pipeline_constants.serving.mlx_llm_concurrency == 2
    error_message = "serving.mlx_llm_concurrency should remain 2"
  }

  # The serving host publishes as EMPTY when the deployment object does not
  # describe it. This is the property that keeps its address out of public git:
  # the repository holds the shape, the private deployment object holds the
  # value. A committed default here — any address at all — would put the value
  # back into every clone, which is the defect this pair of keys exists to fix.
  assert {
    condition     = local.pipeline_constants.serving.host == ""
    error_message = "serving.host must publish empty when unset — a committed default would recreate the literal this key replaced."
  }
  assert {
    condition     = local.pipeline_constants.serving.ip == ""
    error_message = "serving.ip must publish empty when unset — a committed default would recreate the literal this key replaced."
  }
}

run "pipeline_constants_serving_published_when_supplied" {
  command = plan

  # The other half of the contract: a value supplied at apply time reaches
  # consumers unchanged. Without this the empty-by-default assertions above
  # would also pass on a key that is hardcoded empty and never wired to
  # anything, which is a shape that publishes nothing and fails silently.
  variables {
    llm_large_serving_host = "llm-large-example"
    llm_large_serving_ip   = "192.0.2.10"
  }

  assert {
    condition     = local.pipeline_constants.serving.host == "llm-large-example"
    error_message = "serving.host must publish the supplied hostname unchanged."
  }
  assert {
    condition     = local.pipeline_constants.serving.ip == "192.0.2.10"
    error_message = "serving.ip must publish the supplied address unchanged."
  }
}

# --- tag-filtering locals isolation ---

run "cribl_stream_ids_empty_by_default" {
  command = plan

  variables {
    containers = {}
  }

  assert {
    condition     = length(local.cribl_stream_container_ids) == 0
    error_message = "cribl_stream_container_ids should be empty when containers is empty"
  }
}

run "monitoring_ids_empty_by_default" {
  command = plan

  variables {
    containers = {}
  }

  assert {
    condition     = length(local.monitoring_container_ids) == 0
    error_message = "monitoring_container_ids should be empty when containers is empty"
  }
}

run "monitoring_ids_picks_up_monitoring_tagged" {
  command = plan

  variables {
    containers = {
      "smokeping" = {
        vm_id     = 990001
        group     = "proxmox"
        node_name = "proxmox-1"
        dhcp      = true
        hostname  = "smokeping"
        vlan      = "mgmt"
        tags      = ["terraform", "container", "monitoring", "docker"]
      }
    }
  }

  assert {
    condition     = local.monitoring_container_ids["smokeping"] == 990001
    error_message = "monitoring_container_ids should map 'smokeping' to its 6-digit VMID 990001"
  }

  # DNS-first guest: no vm_id-derived IP. cidrhost is skipped (a 6-digit id would
  # overflow the /24 host space), so container_ipv4 is the literal "dhcp".
  assert {
    condition     = local.container_ipv4["smokeping"] == "dhcp"
    error_message = "dhcp smokeping container_ipv4 should be \"dhcp\" (cidrhost skipped), got ${local.container_ipv4["smokeping"]}"
  }
}

# DNS-first (dhcp) addressing: a 6-digit positional VMID skips IP derivation, the
# guest advertises its FQDN ({hostname}.{domain}) to downstream consumers, and no
# gateway is derived (the DHCP lease provides one).
run "container_dhcp_resolves_fqdn_and_null_gateway" {
  command = plan

  variables {
    domain = "example.com"
    containers = {
      "speedtest" = {
        vm_id     = 990002
        group     = "proxmox"
        node_name = "proxmox-1"
        dhcp      = true
        hostname  = "speedtest"
        vlan      = "mgmt"
        tags      = ["terraform", "container", "monitoring", "docker"]
      }
    }
  }

  assert {
    condition     = local.container_address["speedtest"] == "speedtest.example.com"
    error_message = "dhcp speedtest should advertise FQDN speedtest.example.com, got ${local.container_address["speedtest"]}"
  }

  assert {
    condition     = local.container_gateway["speedtest"] == null
    error_message = "dhcp speedtest container_gateway should be null (lease-provided)"
  }
}

# Static-IP exception host (a DNS server, reachable before DNS is up) carrying a
# 7-digit positional VMID. cidrhost(<dns cidr>, 9900001) would overflow the /24,
# so this run only passes because the static ip_config short-circuits the derive
# branch — the regression guard for the coalesce -> if/else change in locals.tf.
run "container_static_ip_with_positional_vmid_skips_cidrhost" {
  command = plan

  variables {
    containers = {
      "technitium-dns-2" = {
        vm_id     = 9900001
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "technitium-dns-2"
        vlan      = "dns"
        ip_config = { ipv4_address = "192.168.2.3/24" }
        tags      = ["terraform", "container", "dns"]
      }
    }
  }

  assert {
    condition     = local.container_ipv4["technitium-dns-2"] == "192.168.2.3/24"
    error_message = "static ip_config must win without evaluating cidrhost for the 7-digit vm_id, got ${local.container_ipv4["technitium-dns-2"]}"
  }

  assert {
    condition     = local.container_gateway["technitium-dns-2"] == "192.168.2.1"
    error_message = "static positional-VMID guest gateway should be the .1 of its VLAN, got ${local.container_gateway["technitium-dns-2"]}"
  }
}

run "cribl_stream_ids_picks_up_stream_tagged" {
  command = plan

  variables {
    containers = {
      "cribl-stream" = {
        vm_id     = 425040
        group     = "proxmox"
        node_name = "proxmox-1"
        dhcp      = true
        hostname  = "cribl-stream"
        vlan      = "siem"
        tags      = ["terraform", "cribl", "stream", "container"]
      }
    }
  }

  assert {
    condition     = length(local.cribl_stream_container_ids) == 1
    error_message = "cribl_stream_container_ids should have 1 entry for cribl+stream tagged container"
  }

  assert {
    condition     = local.cribl_stream_container_ids["cribl-stream"] == 425040
    error_message = "cribl_stream_container_ids should map 'cribl-stream' to vm_id 425040"
  }
}

# A guest's resolver is its own VLAN gateway, which conditionally forwards the
# internal zone to the resolver fleet. container_gateway is the value the
# container module now feeds into initialization.dns.servers, so pinning it here
# pins the resolver each guest is handed.
#
# The point is what is ABSENT: no resolver address is baked into a guest, so
# renaming or renumbering the fleet cannot leave a guest holding a stale list —
# the failure this replaced, and the reason two resolvers ended up sharing one
# address to stay reachable.
run "guest_resolver_is_its_own_vlan_gateway" {
  command = plan

  variables {
    containers = {
      # Static guest on the dns VLAN.
      "technitium10" = {
        vm_id     = 103, group = "proxmox", hostname = "technitium10", vlan = "dns"
        node_name = "proxmox-1"
        ip_config = { ipv4_address = "192.0.2.2/24" }
      }
      # Static guest on a DIFFERENT VLAN — must get ITS gateway, not the dns
      # VLAN's and not the Proxmox node's, which is the case that would leave a
      # guest pointed at a gateway it may have no route to.
      "traefik" = {
        vm_id     = 101, group = "proxmox", hostname = "traefik", vlan = "mgmt"
        node_name = "proxmox-1"
        ip_config = { ipv4_address = "192.168.5.101/24" }
      }
    }
  }

  assert {
    condition     = local.container_gateway["technitium10"] == cidrhost(var.network_cidrs["dns"], 1)
    error_message = "a dns-VLAN guest must resolve via the dns VLAN gateway, got ${local.container_gateway["technitium10"]}"
  }

  assert {
    condition     = local.container_gateway["traefik"] == cidrhost(var.network_cidrs["mgmt"], 1)
    error_message = "a guest must resolve via its OWN VLAN gateway, not another VLAN's, got ${local.container_gateway["traefik"]}"
  }
}

# DHCP guests take address and resolver from the lease. A null gateway is what
# makes the container module omit servers entirely so the lease wins.
run "dhcp_guest_takes_its_resolver_from_the_lease" {
  command = plan

  variables {
    containers = {
      # A leased guest declares nothing about its address — no octet, no
      # reservation. That is the whole point.
      "dhcp-guest" = { node_name = "proxmox-1", vm_id = 601, group = "proxmox", hostname = "dhcp-guest", vlan = "apps", dhcp = true }
    }
  }

  assert {
    condition     = local.container_gateway["dhcp-guest"] == null
    error_message = "a DHCP guest must have no derived gateway, so cloud-init omits servers and the lease supplies the resolver"
  }
}

# --- deterministic MAC contract (DHCP-first guests) ---
#
# DHCP-first LXCs carry a stable, locally-administered MAC (02:-prefixed digest of
# the hostname). It exists for LEASE STABILITY: same MAC across a rebuild means
# the same lease, so the guest keeps its address and its lease-table DNS name. It
# is not a reservation key — nothing reserves an address for these guests, and
# nothing publishes one for them.

run "container_mac_is_deterministic_locally_administered" {
  command = plan

  variables {
    containers = {
      "smokeping" = {
        vm_id     = 990001
        group     = "proxmox"
        node_name = "proxmox-1"
        dhcp      = true
        hostname  = "smokeping"
        vlan      = "mgmt"
        tags      = ["terraform", "container", "monitoring", "docker"]
      }
    }
  }

  # 02: prefix => locally-administered + unicast (RFC 7042).
  assert {
    condition     = startswith(local.container_mac["smokeping"], "02:")
    error_message = "container_mac must be locally-administered (02:-prefixed), got ${local.container_mac["smokeping"]}"
  }

  # Canonical 6-octet colon-separated form (17 chars: 02 + 5*':'+2 hex).
  assert {
    condition     = length(local.container_mac["smokeping"]) == 17
    error_message = "container_mac must be a 17-char MAC (02:xx:xx:xx:xx:xx), got ${local.container_mac["smokeping"]}"
  }

  # Deterministic: equals the md5-digest format() recomputed from the same hostname.
  assert {
    condition = local.container_mac["smokeping"] == format("02:%s:%s:%s:%s:%s",
      substr(md5("smokeping"), 0, 2), substr(md5("smokeping"), 2, 2),
    substr(md5("smokeping"), 4, 2), substr(md5("smokeping"), 6, 2), substr(md5("smokeping"), 8, 2))
    error_message = "container_mac must be the deterministic md5(hostname) digest, got ${local.container_mac["smokeping"]}"
  }
}

# The published inventory must expose exactly ONE address authority per guest: a
# leased guest gets a name and no address anywhere; a static guest gets the
# address it declared. This is the regression guard against reintroducing a
# second copy of a leased guest's address.
run "inventory_publishes_one_address_authority_per_guest" {
  command = plan

  variables {
    # See the note in container_ipv4_uses_vlan_cidr: a domain is needed for the
    # FQDN branch to be reachable at all.
    domain = "example.com"
    containers = {
      # Leased guest with a 6-digit positional VMID — the /24 cidrhost math
      # cannot express it, which is exactly why it must not carry an address.
      "netq-probe-media" = {
        vm_id     = 990003
        group     = "proxmox"
        node_name = "proxmox-1"
        dhcp      = true
        hostname  = "netq-probe-media"
        vlan      = "media_svc"
        tags      = ["terraform", "container", "monitoring", "docker"]
      }
      # Static guest: its address is declared once, by derivation from its VMID.
      "apt-cacher-ng" = {
        vm_id     = 108
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "apt-cacher-ng"
        vlan      = "compute"
      }
      "cache-a" = {
        vm_id     = 613010
        group     = "proxmox"
        node_name = "proxmox-1"
        dhcp      = true
        hostname  = "cache-a"
        vlan      = "apps"
        tags      = ["apt-cache"]
      }
      "cache-b" = {
        vm_id     = 613030
        group     = "proxmox"
        node_name = "proxmox-2"
        dhcp      = true
        hostname  = "cache-b"
        vlan      = "apps"
        tags      = ["apt-cache"]
      }
      "image-cache" = {
        vm_id     = 613050
        group     = "proxmox"
        node_name = "proxmox-1"
        dhcp      = true
        hostname  = "image-cache"
        vlan      = "compute"
        tags      = ["registry"]
      }
    }
  }

  # A leased guest is published by name only.
  assert {
    condition     = output.ansible_inventory.containers["netq-probe-media"].ip == "netq-probe-media.${var.domain}"
    error_message = "leased guest must be published as an FQDN, got ${output.ansible_inventory.containers["netq-probe-media"].ip}"
  }

  # No reserved address is published for anyone — the field is gone, so a
  # consumer cannot resurrect a second authority by reading it.
  assert {
    condition     = alltrue([for k, c in output.ansible_inventory.containers : !can(c.reserved_ip)])
    error_message = "the inventory must not publish a reserved address for any guest"
  }

  # EVERY guest publishes a MAC, static ones included. A static guest sends no
  # DHCP option 12, so the network controller can only name it from a client
  # alias, and an alias needs this field. Publishing null here is what left them
  # listed as bare MACs in the console.
  assert {
    condition     = alltrue([for k, c in output.ansible_inventory.containers : c.mac != null])
    error_message = "every container must publish a mac, including static guests"
  }

  # The published MAC is lower-case. The API answers in upper case while the
  # deterministic MAC is built lower-case; without normalization, adopting the
  # computed value would flip case on every already-published guest.
  assert {
    condition     = alltrue([for k, c in output.ansible_inventory.containers : c.mac == lower(c.mac)])
    error_message = "published container mac must be lower-case"
  }

  # Asserted by derivation, not a literal, so no real address appears here.
  assert {
    condition     = output.ansible_inventory.containers["apt-cacher-ng"].ip == cidrhost(var.network_cidrs["compute"], 108)
    error_message = "static guest must publish its derived address, got ${output.ansible_inventory.containers["apt-cacher-ng"].ip}"
  }

  # Cache URL names and Pepper's firewall networks derive from the tagged guest set.
  assert {
    condition = (
      toset(keys(output.ansible_inventory.cache_proxy_urls)) == toset(["apt_cache", "pypi_cache", "npm_cache", "raw_cache"])
      && alltrue([
        for cache, port in {
          apt_cache  = local.pipeline_constants.service_ports.apt_cacher_ng
          pypi_cache = local.pipeline_constants.service_ports.pypi_cache
          npm_cache  = local.pipeline_constants.service_ports.npm_cache
          raw_cache  = local.pipeline_constants.service_ports.raw_cache
          } : jsonencode(tolist(output.ansible_inventory.cache_proxy_urls[cache])) == jsonencode(tolist(sort([
            for container in values(output.ansible_inventory.containers) : "http://${container.fqdn}:${port}"
            if contains(container.tags, "apt-cache")
        ])))
      ])
      && toset(local.cache_proxy_firewall_destinations) == toset([
        for container in values(var.containers) : var.network_cidrs[container.vlan]
        if contains(coalesce(try(container.tags, null), []), "apt-cache")
      ])
      && toset(local.image_cache_firewall_destinations) == toset([var.network_cidrs["compute"]])
    )
    error_message = "Cache URLs must preserve tagged guest FQDNs and service ports, and firewall destinations must be limited to the package cache and image cache guests' own VLAN networks; got ${jsonencode(output.ansible_inventory.cache_proxy_urls)}."
  }

  # The leased guest keeps its lease-stabilizing MAC.
  assert {
    condition     = startswith(output.ansible_inventory.containers["netq-probe-media"].mac, "02:")
    error_message = "leased guest inventory mac must be the 02:-prefixed deterministic MAC"
  }
}

# --- ai_log_routing tests (routing truth derives from ai_log_ports) ---

run "ai_log_routing_ports_track_ai_log_ports" {
  command = plan

  # Same key set, and every routing port equals its ai_log_ports twin — the
  # routing map is derived, so a drifted port is impossible by construction;
  # this asserts the derivation itself stays wired.
  assert {
    condition     = keys(local.ai_log_routing) == keys(local.ai_log_ports)
    error_message = "ai_log_routing must have exactly the ai_log_ports key set"
  }

  assert {
    condition     = alltrue([for name, r in local.ai_log_routing : r.port == local.ai_log_ports[name]])
    error_message = "every ai_log_routing port must equal its ai_log_ports twin"
  }

  assert {
    condition     = alltrue([for name, r in local.ai_log_routing : length(r.index) > 0 && length(r.sourcetype) > 0])
    error_message = "every ai_log_routing entry needs a non-empty index and sourcetype"
  }
}

run "ai_log_routing_exported_in_pipeline_constants" {
  command = plan

  assert {
    condition     = local.pipeline_constants.ai_log_routing == local.ai_log_routing
    error_message = "pipeline_constants must surface ai_log_routing for the ansible_inventory consumers"
  }

  assert {
    condition     = local.pipeline_constants.ai_log_routing.claude_code.index == "claude"
    error_message = "claude_code must route to index=claude"
  }

  assert {
    condition     = local.pipeline_constants.ai_log_routing.openbao_audit.sourcetype == "openbao:audit"
    error_message = "openbao_audit must carry sourcetype openbao:audit"
  }

  assert {
    condition     = local.pipeline_constants.ai_log_routing.llamaindex == { port = 10353, index = "llm", sourcetype = "llamaindex:app" }
    error_message = "llamaindex must route to Cribl port 10353 and Splunk index=llm"
  }
}

# --- media_container_ids tag-filter tests ---
# The vpn-tag exclusion is security-critical: the VPN-locked downloader must
# NOT get a stacked hypervisor DROP/DROP under its in-guest killswitch (and it
# has no media_web_rules entry, so a stacked firewall would also drop all
# inbound web traffic). Guard the filter, not just the static port map.

run "media_container_ids_excludes_vpn_tagged_downloader" {
  command = plan

  variables {
    containers = {
      "download-vpn" = {
        vm_id     = 210
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "download-vpn"
        vlan      = "media_svc"
        tags      = ["terraform", "container", "media", "vpn"]
      }
      "sonarr" = {
        vm_id     = 211
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "sonarr"
        vlan      = "media_svc"
        tags      = ["terraform", "container", "media", "sonarr"]
      }
      "no-media-tag" = {
        vm_id     = 212
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "no-media-tag"
        vlan      = "apps"
        tags      = ["terraform", "container"]
      }
    }
  }

  assert {
    condition     = !contains(keys(local.media_container_ids), "download-vpn")
    error_message = "media_container_ids must exclude vpn-tagged guests — the killswitch is their boundary, never a stacked guest firewall"
  }

  assert {
    condition     = contains(keys(local.media_container_ids), "sonarr")
    error_message = "media_container_ids must include media-tagged LAN-only guests"
  }

  assert {
    condition     = length(local.media_container_ids) == 1
    error_message = "media_container_ids must contain exactly the media-minus-vpn set"
  }
}

# --- OpenBao Raft voter concentration arithmetic ---
# Raft survives losing VOTERS; the estate loses HOSTS. These runs pin the
# counting in checks.tf, including the counter-intuitive part: with three voters
# stacked on one node, adding a single voter buys nothing because quorum rises
# with it. Only the second added voter creates real slack.
#
# The two lopsided fixtures are expected to fail the
# terraform_data.openbao_voter_spread_guard precondition (a hard plan error
# since the advisory check was converted) — that failure IS the assertion. vm_ids here are the mgmt octet each voter owns,
# because the module derives guest IPs with cidrhost(): a real six-digit VMID does
# not fit a /24, and the containers variable rejects anything below 100.

run "openbao_concentration_seven_voters_three_on_one_node_has_no_headroom" {
  command = plan

  expect_failures = [terraform_data.openbao_voter_spread_guard]

  variables {
    containers = {
      "openbao-01" = { vm_id = 140, group = "proxmox", hostname = "openbao-01", vlan = "mgmt", node_name = "proxmox-1", tags = ["openbao"] }
      "openbao-10" = { vm_id = 110, group = "proxmox", hostname = "openbao-10", vlan = "mgmt", node_name = "proxmox-1", tags = ["openbao"] }
      "openbao-02" = { vm_id = 105, group = "proxmox", hostname = "openbao-02", vlan = "mgmt", node_name = "proxmox-2", tags = ["openbao"] }
      "openbao-20" = { vm_id = 120, group = "proxmox", hostname = "openbao-20", vlan = "mgmt", node_name = "proxmox-2", tags = ["openbao"] }
      "openbao-21" = { vm_id = 121, group = "proxmox", hostname = "openbao-21", vlan = "mgmt", node_name = "proxmox-2", tags = ["openbao"] }
      "openbao-30" = { vm_id = 130, group = "proxmox", hostname = "openbao-30", vlan = "mgmt", node_name = "proxmox-3", tags = ["openbao"] }
      "openbao-31" = { vm_id = 131, group = "proxmox", hostname = "openbao-31", vlan = "mgmt", node_name = "proxmox-3", tags = ["openbao"] }
    }
  }

  assert {
    condition     = local.openbao_voter_count == 7 && local.openbao_quorum == 4
    error_message = "7 voters must require a quorum of 4, got ${local.openbao_voter_count} voters / quorum ${local.openbao_quorum}"
  }

  # 4 survivors == quorum 4: the cluster stays up, with zero further slack.
  assert {
    condition     = local.openbao_voters_after_worst_node_loss == 4
    error_message = "losing the node carrying 3 of 7 voters must leave 4, got ${local.openbao_voters_after_worst_node_loss}"
  }
}

run "openbao_concentration_one_added_voter_still_has_no_headroom" {
  command = plan

  expect_failures = [terraform_data.openbao_voter_spread_guard]

  variables {
    containers = {
      "openbao-01" = { vm_id = 140, group = "proxmox", hostname = "openbao-01", vlan = "mgmt", node_name = "proxmox-1", tags = ["openbao"] }
      "openbao-10" = { vm_id = 110, group = "proxmox", hostname = "openbao-10", vlan = "mgmt", node_name = "proxmox-1", tags = ["openbao"] }
      "openbao-02" = { vm_id = 105, group = "proxmox", hostname = "openbao-02", vlan = "mgmt", node_name = "proxmox-2", tags = ["openbao"] }
      "openbao-20" = { vm_id = 120, group = "proxmox", hostname = "openbao-20", vlan = "mgmt", node_name = "proxmox-2", tags = ["openbao"] }
      "openbao-21" = { vm_id = 121, group = "proxmox", hostname = "openbao-21", vlan = "mgmt", node_name = "proxmox-2", tags = ["openbao"] }
      "openbao-30" = { vm_id = 130, group = "proxmox", hostname = "openbao-30", vlan = "mgmt", node_name = "proxmox-3", tags = ["openbao"] }
      "openbao-31" = { vm_id = 131, group = "proxmox", hostname = "openbao-31", vlan = "mgmt", node_name = "proxmox-3", tags = ["openbao"] }
      "openbao-41" = { vm_id = 141, group = "proxmox", hostname = "openbao-41", vlan = "mgmt", node_name = "proxmox-4", tags = ["openbao"] }
    }
  }

  # 8 voters, quorum 5, survivors 5. Quorum rose with the added voter, so the
  # slack is still zero — one new voter does not fix concentration.
  assert {
    condition     = local.openbao_quorum == 5 && local.openbao_voters_after_worst_node_loss == 5
    error_message = "8 voters must need quorum 5 and leave 5 after the worst node loss, got quorum ${local.openbao_quorum} / survivors ${local.openbao_voters_after_worst_node_loss}"
  }
}

run "openbao_concentration_two_added_voters_create_headroom" {
  command = plan

  variables {
    containers = {
      "openbao-01" = { vm_id = 140, group = "proxmox", hostname = "openbao-01", vlan = "mgmt", node_name = "proxmox-1", tags = ["openbao"] }
      "openbao-10" = { vm_id = 110, group = "proxmox", hostname = "openbao-10", vlan = "mgmt", node_name = "proxmox-1", tags = ["openbao"] }
      "openbao-02" = { vm_id = 105, group = "proxmox", hostname = "openbao-02", vlan = "mgmt", node_name = "proxmox-2", tags = ["openbao"] }
      "openbao-20" = { vm_id = 120, group = "proxmox", hostname = "openbao-20", vlan = "mgmt", node_name = "proxmox-2", tags = ["openbao"] }
      "openbao-21" = { vm_id = 121, group = "proxmox", hostname = "openbao-21", vlan = "mgmt", node_name = "proxmox-2", tags = ["openbao"] }
      "openbao-30" = { vm_id = 130, group = "proxmox", hostname = "openbao-30", vlan = "mgmt", node_name = "proxmox-3", tags = ["openbao"] }
      "openbao-31" = { vm_id = 131, group = "proxmox", hostname = "openbao-31", vlan = "mgmt", node_name = "proxmox-3", tags = ["openbao"] }
      "openbao-41" = { vm_id = 141, group = "proxmox", hostname = "openbao-41", vlan = "mgmt", node_name = "proxmox-4", tags = ["openbao"] }
      "openbao-42" = { vm_id = 142, group = "proxmox", hostname = "openbao-42", vlan = "mgmt", node_name = "proxmox-4", tags = ["openbao"] }
    }
  }

  # 9 voters, quorum 5, survivors 6 — one voter of real slack after a node loss.
  assert {
    condition     = local.openbao_quorum == 5 && local.openbao_voters_after_worst_node_loss == 6
    error_message = "9 voters must need quorum 5 and leave 6 after the worst node loss, got quorum ${local.openbao_quorum} / survivors ${local.openbao_voters_after_worst_node_loss}"
  }

  assert {
    condition     = local.openbao_voters_after_worst_node_loss > local.openbao_quorum
    error_message = "two added voters on a fourth node must produce headroom above quorum"
  }
}

# The escape hatch must actually escape: the SAME no-headroom fixture as the
# seven-voter run above, but with the degraded-window acknowledgement set —
# the plan must pass (no expect_failures) despite the concentrated map.
run "openbao_concentration_acknowledgement_permits_degraded_window" {
  command = plan

  variables {
    openbao_accept_quorum_loss_on_node_failure = true
    containers = {
      "openbao-01" = { vm_id = 140, group = "proxmox", hostname = "openbao-01", vlan = "mgmt", node_name = "proxmox-1", tags = ["openbao"] }
      "openbao-10" = { vm_id = 110, group = "proxmox", hostname = "openbao-10", vlan = "mgmt", node_name = "proxmox-1", tags = ["openbao"] }
      "openbao-02" = { vm_id = 105, group = "proxmox", hostname = "openbao-02", vlan = "mgmt", node_name = "proxmox-2", tags = ["openbao"] }
      "openbao-20" = { vm_id = 120, group = "proxmox", hostname = "openbao-20", vlan = "mgmt", node_name = "proxmox-2", tags = ["openbao"] }
      "openbao-21" = { vm_id = 121, group = "proxmox", hostname = "openbao-21", vlan = "mgmt", node_name = "proxmox-2", tags = ["openbao"] }
      "openbao-30" = { vm_id = 130, group = "proxmox", hostname = "openbao-30", vlan = "mgmt", node_name = "proxmox-3", tags = ["openbao"] }
      "openbao-31" = { vm_id = 131, group = "proxmox", hostname = "openbao-31", vlan = "mgmt", node_name = "proxmox-3", tags = ["openbao"] }
    }
  }

  # Still no headroom — the acknowledgement changes the verdict, not the math.
  assert {
    condition     = local.openbao_voters_after_worst_node_loss == local.openbao_quorum
    error_message = "fixture must still be at exactly quorum after worst-node loss, got ${local.openbao_voters_after_worst_node_loss} vs quorum ${local.openbao_quorum}"
  }
}

# The observability pair is optional as a group, but once either service is
# declared it must contain one guest of each kind on the same node.
run "langfuse_and_clickhouse_on_one_node_are_accepted" {
  command = plan
  plan_options { target = [terraform_data.langfuse_clickhouse_placement_guard] }

  variables {
    containers = {
      langfuse-a   = { vm_id = 110, group = "proxmox", hostname = "langfuse-a", vlan = "mgmt", node_name = "node-a", tags = ["langfuse"] }
      clickhouse-a = { vm_id = 111, group = "proxmox", hostname = "clickhouse-a", vlan = "mgmt", node_name = "node-a", tags = ["clickhouse"] }
    }
  }
}

run "langfuse_and_clickhouse_on_different_nodes_are_rejected" {
  command = plan
  plan_options { target = [terraform_data.langfuse_clickhouse_placement_guard] }

  variables {
    containers = {
      langfuse-a   = { vm_id = 110, group = "proxmox", hostname = "langfuse-a", vlan = "mgmt", node_name = "node-a", tags = ["langfuse"] }
      clickhouse-a = { vm_id = 111, group = "proxmox", hostname = "clickhouse-a", vlan = "mgmt", node_name = "node-b", tags = ["clickhouse"] }
    }
  }

  expect_failures = [terraform_data.langfuse_clickhouse_placement_guard]
}

run "langfuse_without_clickhouse_tag_is_rejected" {
  command = plan
  plan_options { target = [terraform_data.langfuse_clickhouse_placement_guard] }

  variables {
    containers = {
      langfuse-a = { vm_id = 110, group = "proxmox", hostname = "langfuse-a", vlan = "mgmt", node_name = "node-a", tags = ["langfuse"] }
    }
  }

  expect_failures = [terraform_data.langfuse_clickhouse_placement_guard]
}

run "duplicate_langfuse_tags_are_rejected" {
  command = plan
  plan_options { target = [terraform_data.langfuse_clickhouse_placement_guard] }

  variables {
    containers = {
      langfuse-a   = { vm_id = 110, group = "proxmox", hostname = "langfuse-a", vlan = "mgmt", node_name = "node-a", tags = ["langfuse"] }
      langfuse-b   = { vm_id = 112, group = "proxmox", hostname = "langfuse-b", vlan = "mgmt", node_name = "node-a", tags = ["langfuse"] }
      clickhouse-a = { vm_id = 111, group = "proxmox", hostname = "clickhouse-a", vlan = "mgmt", node_name = "node-a", tags = ["clickhouse"] }
    }
  }

  expect_failures = [terraform_data.langfuse_clickhouse_placement_guard]
}

run "openbao_concentration_ignores_untagged_guests" {
  command = plan

  variables {
    containers = {
      "traefik" = { vm_id = 101, group = "proxmox", hostname = "traefik", vlan = "mgmt", node_name = "proxmox-1" }
    }
  }

  assert {
    condition     = local.openbao_voter_count == 0
    error_message = "only openbao-tagged guests are voters, got ${local.openbao_voter_count}"
  }
}

# The spend store is a SEPARATE guest from the routers it serves, and the tag
# filter is what keeps it that way. A store colocated with a router member would
# give each member a private spend counter, which is the miscount that made an
# earlier ceiling dishonest — so a router picking up the llm-redis tag, or the
# store picking up llm-router, is a defect and not a deployment choice.
run "llm_redis_container_ids_are_disjoint_from_the_router_pool" {
  command = plan

  variables {
    containers = {
      "llm-router-1" = {
        vm_id            = 301
        group            = "proxmox"
        node_name        = "proxmox-1"
        hostname         = "llm-router-1"
        vlan             = "ai"
        dhcp             = true
        memory_dedicated = 4096
        tags             = ["terraform", "container", "llm-router"]
      }
      "llm-redis-1" = {
        vm_id     = 302
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "llm-redis-1"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "llm-redis"]
      }
      "untagged" = {
        vm_id     = 303
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "untagged"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container"]
      }
    }
  }

  assert {
    condition     = keys(local.llm_redis_container_ids) == ["llm-redis-1"]
    error_message = "llm_redis_container_ids must select exactly the llm-redis-tagged guests"
  }

  assert {
    condition = length(setintersection(
      keys(local.llm_redis_container_ids),
      keys(local.llm_router_container_ids),
    )) == 0
    error_message = "the spend store must never be colocated with a router member — a store inside one member gives every member a private counter, which is the miscount a shared store exists to remove"
  }
}

# hermes-ui carries its OWN tag (not hermes-agent), so its egress can be
# tightened later without touching the agent profile. A hermes-ui guest
# picking up the hermes-agent map, or vice versa, would attach the wrong
# rule set to one of them.
run "hermes_ui_container_ids_are_disjoint_from_the_agent" {
  command = plan

  variables {
    containers = {
      "hermes-agent" = {
        vm_id     = 304
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "hermes-agent"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "hermes-agent", "chromium", "hindsight-client", "firecrawl-client"]
      }
      "hermes-ui" = {
        vm_id     = 305
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "hermes-ui"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "hermes-ui"]
      }
      "hermes-donna" = {
        vm_id     = 306
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "hermes-donna"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "hermes-agent", "hermes-donna", "chromium", "hindsight-client", "firecrawl-client"]
      }
      # hermes-jarvis is enumerated nowhere in the module — the identity rule is
      # a pattern — yet its route set and inventory row must generate exactly
      # like hermes-donna's.
      "hermes-jarvis" = {
        vm_id     = 307
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "hermes-jarvis"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "hermes-agent", "hermes-jarvis", "chromium", "hindsight-client", "firecrawl-client"]
      }
    }
  }

  assert {
    condition     = keys(local.hermes_ui_container_ids) == ["hermes-ui"]
    error_message = "hermes_ui_container_ids must select exactly the hermes-ui-tagged guests"
  }

  assert {
    condition = length(setintersection(
      keys(local.hermes_ui_container_ids),
      keys(local.hermes_agent_container_ids),
    )) == 0
    error_message = "hermes-ui and hermes-agent must never share a guest — each tag drives its own firewall profile"
  }

  assert {
    condition     = keys(local.hermes_agent_container_ids) == ["hermes-agent", "hermes-donna", "hermes-jarvis"]
    error_message = "hermes-donna and hermes-jarvis carry the hermes-agent tag so they are picked up by the existing hermes-agent firewall map, same as any other hermes-agent guest"
  }

  # Every hermes-agent guest gets its full route set generated, so adding an
  # agent never needs an ingress.tf edit. Three routes each: dashboard,
  # webhook, and job API.
  assert {
    condition     = length(local.hermes_agent_routes) == 9
    error_message = "each hermes-agent guest must generate three routes (dashboard, webhooks, api)"
  }

  # hermes-agent's dashboard keeps the hostname `hermes`, NOT its container key.
  # Not cosmetic: the Hermes dashboard rebuilds its OIDC redirect_uri from the
  # statically configured public_url rather than the request Host, so a renamed
  # route sends the browser to a host that cannot complete the login.
  assert {
    condition     = local.hermes_agent_routes["hermes-agent"].hostname == "hermes"
    error_message = "hermes-agent's dashboard route must stay on the established `hermes` hostname or OIDC login breaks"
  }

  assert {
    condition     = local.hermes_agent_routes["hermes-agent-api"].hostname == "hermes-api"
    error_message = "hermes-agent's job API must stay on the established `hermes-api` hostname"
  }

  # An agent with no override defaults to its container key — what makes a newly
  # added agent self-wiring.
  assert {
    condition     = local.hermes_agent_routes["hermes-donna"].hostname == "hermes-donna"
    error_message = "an agent with no hostname override must default to its container key"
  }

  # The pattern-derived identity generates its whole route set with no
  # enumeration anywhere in the module.
  assert {
    condition     = local.hermes_agent_routes["hermes-jarvis"].hostname == "hermes-jarvis"
    error_message = "a pattern-derived Hermes identity with no hostname override must default to its container key"
  }

  # Browser surfaces stay gated; the machine endpoints opt out. A webhook or job
  # API caught by forwardAuth cannot authenticate — it signs or bearers instead.
  assert {
    condition = alltrue([
      try(local.hermes_agent_routes["hermes-agent"].sso, true),
    ])
    error_message = "the default Hermes Dashboard root route must stay SSO-gated"
  }

  assert {
    condition = alltrue([
      local.hermes_agent_routes["hermes-agent-webhooks"].sso == false,
      local.hermes_agent_routes["hermes-agent-api"].sso == false,
    ])
    error_message = "hermes machine endpoints (webhook receiver, job API) must opt out of the SSO gate"
  }

  # Every generated hostname is a single label: the wildcard certificate covers
  # one level below the ingress subdomain, so a dot would put the host outside it.
  assert {
    condition = alltrue([
      for r in values(local.hermes_agent_routes) : length(split(".", r.hostname)) == 1
    ])
    error_message = "every generated hermes hostname must be a single label (wildcard cert covers one level only)"
  }

  # The published Open WebUI wiring covers every agent, and each URL carries the
  # /v1 suffix. Without it Open WebUI's connection test still passes and then
  # lists no models — the failure that looks like success.
  assert {
    condition     = keys(local.hermes_agents_inventory) == ["hermes-agent", "hermes-donna", "hermes-jarvis"]
    error_message = "every hermes-agent guest must be published for Open WebUI, so one login covers them all"
  }

  assert {
    condition = alltrue([
      for a in values(local.hermes_agents_inventory) : endswith(a.api_url, "/v1")
    ])
    error_message = "each published hermes api_url must end in /v1 or Open WebUI lists no models"
  }

  assert {
    condition = alltrue([
      for a in values(local.hermes_agents_inventory) : a.webapp_enabled == false
    ])
    error_message = "Hermes Webapp must default off for every roster and tagged agent"
  }
}

run "physical_roster_guest_is_in_hermes_route_selection" {
  command = plan

  variables {
    containers = {
      "roster-guest" = {
        vm_id     = 307
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "roster-guest"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container"]
      }
    }
    agents = {
      "roster-guest" = {
        name    = "example-roster"
        display = "Example roster"
        purpose = "Test roster guest routes"
      }
    }
  }

  assert {
    condition     = keys(local.hermes_agent_route_container_ids) == ["roster-guest"]
    error_message = "a physical roster guest without the Hermes role tag must enter the shared Hermes route selection"
  }

  assert {
    condition = (
      local.hermes_agent_routes["roster-guest"].port == local.pipeline_constants.service_ports.hermes_dashboard &&
      try(local.hermes_agent_routes["roster-guest"].sso, true)
    )
    error_message = "a physical roster agent must keep the legacy dashboard route and SSO gate by default"
  }

  assert {
    condition = output.ansible_inventory.hermes_agents["roster-guest"].api_url == format(
      "http://%s:%s/v1",
      local.container_address["roster-guest"],
      local.pipeline_constants.service_ports.hermes_api,
    )
    error_message = "a physical roster guest must be published with its derived Hermes API URL"
  }

  assert {
    condition     = output.ansible_inventory.hermes_agents["roster-guest"].webapp_enabled == false
    error_message = "a physical roster agent must publish the default webapp_enabled=false value"
  }
}

run "unused_hermes_route_is_left_out" {
  command = plan

  variables {
    containers = {
      "hermes-private" = {
        vm_id     = 307
        group     = "hermes"
        node_name = "proxmox-1"
        hostname  = "hermes-private"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container", "hermes-agent", "chromium", "hindsight-client", "firecrawl-client"]
      }
    }
  }

  assert {
    condition     = keys(local.hermes_agent_routes) == ["hermes-private", "hermes-private-webhooks"]
    error_message = "an agent without the job API must keep its other routes and get none for the API"
  }
}

run "physical_roster_agent_can_opt_into_hermes_webapp" {
  command = plan

  variables {
    containers = {
      "roster-guest" = {
        vm_id     = 307
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "roster-guest"
        vlan      = "ai"
        dhcp      = true
        tags      = ["terraform", "container"]
      }
    }
    agents = {
      "roster-guest" = {
        name           = "example-roster"
        display        = "Example roster"
        purpose        = "Test roster guest routes"
        webapp_enabled = true
      }
    }
  }

  assert {
    condition = (
      local.hermes_agent_routes["roster-guest"].port == local.pipeline_constants.service_ports.hermes_webapp &&
      local.hermes_agent_routes["roster-guest"].sso == false
    )
    error_message = "an opted-in physical roster agent must route its host root to Hermes Webapp without forward-auth"
  }

  assert {
    condition     = output.ansible_inventory.hermes_agents["roster-guest"].webapp_enabled == true
    error_message = "the physical roster webapp_enabled flag must be exported with the Hermes agent inventory"
  }

  assert {
    condition     = local.hermes_webapp_container_ids == { "roster-guest" = 307 }
    error_message = "only an opted-in physical roster agent may enter the Hermes Webapp firewall selection"
  }
}

# --- openbao ingress failover fallback ---

run "openbao_route_carries_a_failover_fallback_pool" {
  command = plan

  variables {
    containers = {
      "openbao-01" = { vm_id = 140, group = "proxmox", hostname = "openbao-01", vlan = "mgmt", node_name = "proxmox-1", tags = ["openbao"] }
      "openbao-02" = { vm_id = 105, group = "proxmox", hostname = "openbao-02", vlan = "mgmt", node_name = "proxmox-2", tags = ["openbao"] }
      "openbao-30" = { vm_id = 130, group = "proxmox", hostname = "openbao-30", vlan = "mgmt", node_name = "proxmox-3", tags = ["openbao"] }
    }
    domain = "example.com"
    # This run tests the ingress route's failover_fallback shape, not voter
    # concentration (covered separately above) — acknowledge the 3-voter/
    # 3-node fixture's inherent quorum-on-node-loss tightness rather than
    # padding it with unrelated voters just to satisfy that guard.
    openbao_accept_quorum_loss_on_node_failure = true
  }

  assert {
    condition = one([
      for r in local.ingress_lb_routes : r.failover_fallback.backends
      if r.name == "openbao"
    ]) == ["openbao-01.example.com", "openbao-02.example.com", "openbao-30.example.com"]
    error_message = "the openbao route's failover_fallback must reuse the same Raft-peer FQDNs as the primary pool"
  }

  assert {
    condition = one([
      for r in local.ingress_lb_routes : r.failover_fallback.health_check_path
      if r.name == "openbao"
    ]) == "/v1/sys/health?standbyok=true&perfstandbyok=true"
    error_message = "the failover fallback pool must probe with standbyok+perfstandbyok so standby forwarding is exercised during an election window"
  }

  # The primary pool's own health check must stay active-only (unchanged
  # behavior) — the fallback must never widen the PRIMARY pool's eligibility,
  # only add a separate pool Traefik reaches when the primary is empty.
  assert {
    condition = one([
      for r in local.ingress_lb_routes : r.health_check_path
      if r.name == "openbao"
    ]) == "/v1/sys/health"
    error_message = "adding a failover fallback must not change the primary openbao route's own (active-only) health_check_path"
  }
}

# --- cribl stream otel + remote-write ingress routes ---

run "cribl_otel_and_remote_write_routes_share_backends_with_api_health_probe" {
  command = plan

  variables {
    containers = {
      "cribl-01" = { vm_id = 241, group = "proxmox", node_name = "proxmox-1", vlan = "apps", tags = ["cribl", "stream"] }
      "cribl-02" = { vm_id = 242, group = "proxmox", node_name = "proxmox-2", vlan = "apps", tags = ["cribl", "stream"] }
    }
  }

  assert {
    condition = one([
      for r in local.ingress_lb_routes : r.health_check && r.health_check_path == "/api/v1/health" && r.health_check_port == local.pipeline_constants.service_ports.cribl_stream_api
      if r.name == "otel"
    ])
    error_message = "the otel route must enable its health check on /api/v1/health, probed on the cribl_stream_api port"
  }

  assert {
    condition = one([
      for r in local.ingress_lb_routes : r.port
      if r.name == "otel"
    ]) == local.pipeline_constants.service_ports.otel_traces_http
    error_message = "the otel route must serve the otel_traces_http listener port"
  }

  assert {
    condition = one([
      for r in local.ingress_lb_routes : r.backends
      if r.name == "otel"
    ]) == local.cribl_stream_backends && length(local.cribl_stream_backends) == 2
    error_message = "the otel route must load-balance the cribl+stream guests"
  }

  assert {
    condition     = length([for r in local.ingress_lb_routes : r if r.name == "remote-write"]) == 1
    error_message = "exactly one remote-write route must be emitted for the cribl+stream pool"
  }

  assert {
    condition = one([
      for r in local.ingress_lb_routes : r.backends
      if r.name == "remote-write"
      ]) == one([
      for r in local.ingress_lb_routes : r.backends
      if r.name == "otel"
    ])
    error_message = "the remote-write route must use the same backends as the otel route"
  }

  assert {
    condition = one([
      for r in local.ingress_lb_routes : r.port
      if r.name == "remote-write"
    ]) == local.pipeline_constants.service_ports.cribl_prometheus_rw
    error_message = "the remote-write route must serve the cribl_prometheus_rw listener port"
  }

  assert {
    condition = one([
      for r in local.ingress_lb_routes : r.health_check && r.health_check_path == "/api/v1/health" && r.health_check_port == local.pipeline_constants.service_ports.cribl_stream_api
      if r.name == "remote-write"
    ])
    error_message = "the remote-write route must probe the same /api/v1/health endpoint on the cribl_stream_api port as the otel route"
  }
}

# --- OCI templates are pulled only when a container selects them ---

run "oci_templates_skip_unselected_pins" {
  command = plan

  variables {
    containers = {
      "technitium-dns" = { node_name = "proxmox-1", vm_id = 103, group = "proxmox", hostname = "technitium-dns", vlan = "dns" }
    }
  }

  assert {
    condition     = length(local.oci_ct_template_pulls) == 0
    error_message = "no container selects an OCI template, so nothing may be pulled; got ${jsonencode(keys(local.oci_ct_template_pulls))}"
  }
}

run "oci_templates_pull_selected_pin_on_every_commissioned_node" {
  command = plan

  variables {
    containers = {
      "youtrack" = { node_name = "proxmox-1", vm_id = 604000, group = "proxmox", hostname = "youtrack", vlan = "apps", dhcp = true, ct_template = "youtrack-oci.tar", os_type = "unmanaged" }
    }
  }

  assert {
    condition     = length(local.oci_ct_template_pulls) == length([for n in values(var.nodes) : n if n.commissioned])
    error_message = "a selected OCI template must reach every commissioned node (HA relocation); got ${jsonencode(keys(local.oci_ct_template_pulls))}"
  }
}

run "isolated_network_is_a_named_source_only" {
  command = plan

  variables {
    isolated_networks = { isolated = { cidr = "192.168.200.0/24" } }
  }

  assert {
    condition = (
      local.firewall_network_cidrs["isolated"] == "192.168.200.0/24" &&
      local.firewall_network_cidrs["compute"] == var.network_cidrs["compute"] &&
      !contains(local.internal_networks, "192.168.200.0/24")
    )
    error_message = "An isolated network must resolve as a named source and must not be an internal network."
  }
}
