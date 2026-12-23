# Tests for the nodes, guests and disks in the ansible_inventory output
#
# Validates the structure of the ansible_inventory output that downstream
# Ansible repos (ansible-proxmox-apps, ansible-splunk) depend on.
# Any breaking change to this output structure will break downstream inventory loading.
#
# All runs use mock providers (no real infrastructure needed).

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
mock_provider "vault" {}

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
    name        = "splunk-aio"
    ip_address  = "192.168.40.200"
    mac_address = "00:00:5E:00:53:C8"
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
  vm_ssh_public_key       = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAITestKeyData test@test"
  proxmox_user            = "root"
  proxmox_ssh_private_key = "-----BEGIN TEST SAMPLE-----\ntest\n-----END TEST SAMPLE-----"
  # vlan_ids uses its variable default (single source of truth); network_cidrs is
  # derived from it as 192.168.<vlan_id>.0/24 — no duplicated VLAN/CIDR list.
  network_cidrs = { for name, id in var.vlan_ids : name => "192.168.${id}.0/24" }
}

# --- multi-node: nodes + node_storage contract ---

run "ansible_inventory_nodes_exists" {
  command = plan

  assert {
    condition     = can(output.ansible_inventory.nodes)
    error_message = "ansible_inventory must contain 'nodes' key for downstream host targeting"
  }
}

run "ansible_inventory_node_storage_exists" {
  command = plan

  assert {
    condition     = can(output.ansible_inventory.node_storage)
    error_message = "ansible_inventory must contain 'node_storage' key for ansible-proxmox ZFS provisioning"
  }
}

run "ansible_inventory_nodes_commissioned_propagated" {
  command = plan

  variables {
    nodes = {
      proxmox-1 = { role = "node-1" }
      proxmox-3 = { role = "node-3", commissioned = false }
    }
  }

  assert {
    condition     = output.ansible_inventory.nodes["proxmox-1"].commissioned == true
    error_message = "nodes commissioned must default to true"
  }

  assert {
    condition     = output.ansible_inventory.nodes["proxmox-3"].commissioned == false
    error_message = "nodes commissioned=false must propagate (gates apply on un-commissioned nodes)"
  }
}

# The node object type strips any attribute it does not declare, and it does so
# silently — an undeclared key reaches neither the output nor an error. The
# consumer of this field matches its records by name alone, so losing it makes
# that consumer create a duplicate record rather than match the existing one.
# Assert it survives the type, and that omitting it stays null rather than
# inventing a value.
run "ansible_inventory_nodes_device_name_propagated" {
  command = plan

  variables {
    nodes = {
      proxmox-1 = { role = "node-1", nautobot_device_name = "renamed-1" }
      proxmox-3 = { role = "node-3" }
    }
  }

  assert {
    condition     = output.ansible_inventory.nodes["proxmox-1"].nautobot_device_name == "renamed-1"
    error_message = "nautobot_device_name must survive the node object type and reach ansible_inventory"
  }

  assert {
    condition     = output.ansible_inventory.nodes["proxmox-3"].nautobot_device_name == null
    error_message = "an unset nautobot_device_name must publish as null, so a consumer can fall back to the key"
  }
}

# Capability tags must survive the closed node object type and reach consumers.
run "ansible_inventory_node_capability_tags_propagated" {
  command = plan

  variables {
    nodes = {
      example-node = { role = "example-node", tags = ["nvidia-gpu"], commissioned = null }
    }
    containers = {
      gpu = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "example-node"
        hostname  = "llm-ada-lovelace-6X-16GB-embed"
        vlan      = "ai"
        dhcp      = true
        tags      = ["gpu-passthrough"]
      }
    }
  }

  assert {
    condition     = length(output.ansible_inventory.nodes["example-node"].tags) == 1 && contains(output.ansible_inventory.nodes["example-node"].tags, "nvidia-gpu")
    error_message = "node capability tags must survive the node object type and reach ansible_inventory"
  }
}

# ssh_host_key is declared on the node object type for the same reason: an
# undeclared attribute is stripped silently. Assert it reaches ansible_inventory,
# stays null when unset, and that a malformed value is rejected.
run "ansible_inventory_nodes_ssh_host_key_propagated" {
  command = plan

  variables {
    nodes = {
      proxmox-1 = { role = "node-1", ssh_host_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIH2QDszDQwNSUqmsclrovwjRdHRbZcXG+6QXFGOp5lUJ" }
      proxmox-3 = { role = "node-3" }
    }
  }

  assert {
    condition     = output.ansible_inventory.nodes["proxmox-1"].ssh_host_key == "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIH2QDszDQwNSUqmsclrovwjRdHRbZcXG+6QXFGOp5lUJ"
    error_message = "ssh_host_key must survive the node object type and reach ansible_inventory"
  }

  assert {
    condition     = output.ansible_inventory.nodes["proxmox-3"].ssh_host_key == null
    error_message = "an unset ssh_host_key must publish as null"
  }
}

run "nodes_ssh_host_key_rejects_malformed" {
  command = plan

  variables {
    nodes = {
      proxmox-1 = { role = "node-1", ssh_host_key = "not a key" }
    }
  }

  expect_failures = [var.nodes]
}

# The dataset object type strips any attribute it does not declare, silently:
# an undeclared key reaches neither the output nor an error. `sparse` was lost
# exactly this way — it passed the desired-state JSON schema, survived an apply,
# and never reached Ansible, so the reconcile task on the other side skipped and
# the declaration read back as correct while every disk was still created thick.
run "ansible_inventory_node_storage_sparse_propagated" {
  command = plan

  variables {
    node_storage = {
      proxmox-2 = {
        pools = {
          example-pool = {
            raid   = "raidz1"
            sparse = true
            datasets = {
              thin  = { quota = "500G", pvesm_id = "thin-store", sparse = true }
              thick = { quota = "500G", pvesm_id = "thick-store" }
            }
          }
        }
      }
    }
  }

  assert {
    condition     = output.ansible_inventory.node_storage["proxmox-2"].pools["example-pool"].datasets["thin"].sparse == true
    error_message = "a declared sparse must survive the dataset object type and reach ansible_inventory"
  }

  # A pool registered directly as PVE storage takes the same flag. It was added
  # one release after the dataset field and is the same silent-strip risk.
  assert {
    condition     = output.ansible_inventory.node_storage["proxmox-2"].pools["example-pool"].sparse == true
    error_message = "a declared sparse must survive the POOL object type and reach ansible_inventory"
  }

  # False, not null: the consumer compares it against what Proxmox reports, and
  # Proxmox reports absent-means-off. A null here would make that comparison
  # ambiguous rather than simply "not thin".
  assert {
    condition     = output.ansible_inventory.node_storage["proxmox-2"].pools["example-pool"].datasets["thick"].sparse == false
    error_message = "an unset sparse must publish as false, matching what Proxmox reports for a thick storage"
  }
}

run "ansible_inventory_node_storage_propagated" {
  command = plan

  variables {
    node_storage = {
      proxmox-2 = {
        pools = {
          example-pool = {
            raid     = "raidz1"
            datasets = { backups = { quota = "1T", properties = { recordsize = "1M", compression = "zstd" } } }
          }
        }
      }
    }
  }

  assert {
    condition     = output.ansible_inventory.node_storage["proxmox-2"].pools["example-pool"].datasets["backups"].quota == "1T"
    error_message = "node_storage pool/dataset/quota must propagate to ansible_inventory for ansible-proxmox"
  }

  assert {
    condition     = output.ansible_inventory.node_storage["proxmox-2"].pools["example-pool"].datasets["backups"].properties["recordsize"] == "1M"
    error_message = "node_storage dataset properties must propagate to ansible_inventory for ansible-proxmox"
  }

  # False, not null — the consumer compares it against what Proxmox reports, and
  # Proxmox omits the key entirely when sparse is off.
  assert {
    condition     = output.ansible_inventory.node_storage["proxmox-2"].pools["example-pool"].sparse == false
    error_message = "an unset pool sparse must publish as false, matching what Proxmox reports for a thick storage"
  }

  assert {
    condition     = output.ansible_inventory.node_storage["proxmox-2"].pools["example-pool"].register == true
    error_message = "node_storage pool register must default to true"
  }

  assert {
    condition     = output.ansible_inventory.node_storage["proxmox-2"].pools["example-pool"].protected == true
    error_message = "node_storage pool protected must default to true (storage-safety)"
  }
}

# --- multi-node: per-resource node placement ---

run "vm_node_placement_defaults_to_primary" {
  command = plan

  variables {
    vms = {
      placement = {
        vm_id     = 210
        group     = "proxmox"
        node_name = "proxmox-1"
        name      = "placement-default"
        vlan      = "apps"
      }
    }
  }

  assert {
    condition     = output.ansible_inventory.vms["placement"].node == "proxmox-1"
    error_message = "a VM without node_name must default to the primary node (var.proxmox_node)"
  }
}

run "vm_node_placement_override" {
  command = plan

  variables {
    vms = {
      placement = {
        vm_id     = 211
        group     = "proxmox"
        node_name = "proxmox-1"
        name      = "placement-proxmox-2"
        vlan      = "apps"
        node_name = "proxmox-2"
      }
    }
  }

  assert {
    condition     = output.ansible_inventory.vms["placement"].node == "proxmox-2"
    error_message = "a VM with node_name set must be placed on that node"
  }
}

# An ISO-appliance VM (cdrom_file_id, an extra datastore disk, and no
# clone_template) must plan — this is the shape the PBS backup appliance uses.
run "vm_iso_appliance_plans" {
  command = plan

  variables {
    vms = {
      pbs = {
        vm_id            = 240
        group            = "proxmox"
        name             = "pbs"
        vlan             = "compute"
        node_name        = "proxmox-2"
        cdrom_file_id    = "local:iso/proxmox-backup-server.iso"
        boot_disk        = { datastore_id = "local-zfs", size = 32 }
        additional_disks = [{ interface = "scsi1", datastore_id = "local-zfs", size = 1024 }]
        protection       = true
        tags             = ["terraform", "backup", "pbs"]
      }
    }
  }

  assert {
    condition     = output.ansible_inventory.vms["pbs"].node == "proxmox-2"
    error_message = "ISO-appliance VM (cdrom_file_id, extra disk, no clone_template) must plan and land on its node"
  }

  assert {
    condition = (
      one([for route in output.ansible_inventory.ingress : route if route.name == "pbs"]).ip == local.vm_address["pbs"] &&
      one([for route in output.ansible_inventory.ingress : route if route.name == "pbs"]).group == "mgmt" &&
      one([for route in output.ansible_inventory.ingress : route if route.name == "pbs"]).port == local.pipeline_constants.service_ports.pbs_web &&
      one([for route in output.ansible_inventory.ingress : route if route.name == "pbs"]).scheme == "https" &&
      one([for route in output.ansible_inventory.ingress : route if route.name == "pbs"]).insecure_tls &&
      !one([for route in output.ansible_inventory.ingress : route if route.name == "pbs"]).sso
    )
    error_message = "The VM fallback must keep the PBS ingress address, group, HTTPS port, TLS handling, and SSO setting."
  }
}

run "pbs_ingress_prefers_container_during_migration" {
  command = plan

  variables {
    containers = {
      pbs = {
        vm_id     = 301
        group     = "proxmox"
        hostname  = "pbs"
        node_name = "proxmox-1"
        vlan      = "mgmt"
        dhcp      = true
      }
    }
    vms = {
      pbs = {
        vm_id     = 240
        group     = "proxmox"
        name      = "pbs"
        node_name = "proxmox-2"
        vlan      = "compute"
      }
    }
  }

  assert {
    condition = (
      length([for route in output.ansible_inventory.ingress : route if route.name == "pbs"]) == 1 &&
      one([for route in output.ansible_inventory.ingress : route if route.name == "pbs"]).ip == local.container_address["pbs"] &&
      one([for route in output.ansible_inventory.ingress : route if route.name == "pbs"]).group == "mgmt" &&
      one([for route in output.ansible_inventory.ingress : route if route.name == "pbs"]).port == local.pipeline_constants.service_ports.pbs_web &&
      one([for route in output.ansible_inventory.ingress : route if route.name == "pbs"]).scheme == "https" &&
      one([for route in output.ansible_inventory.ingress : route if route.name == "pbs"]).insecure_tls &&
      !one([for route in output.ansible_inventory.ingress : route if route.name == "pbs"]).sso
    )
    error_message = "A configured PBS container must take precedence over the VM while preserving the route contract."
  }
}

# A disk_image (vendor qcow2 import) VM must plan and land on its node, the
# same passthrough shape as cdrom_file_id/clone_template above. This is the
# shape a HAOS-style appliance import uses: no clone_template, no cdrom.
run "vm_disk_image_import_plans" {
  command = plan

  variables {
    vms = {
      haos = {
        vm_id     = 120
        group     = "proxmox"
        node_name = "proxmox-2"
        name      = "haos"
        vlan      = "compute"
        bios      = "ovmf"
        boot_disk = { datastore_id = "local-zfs" }
        efi_disk  = { datastore_id = "local-zfs" }
        disk_image = {
          url                = "https://example.test/haos.qcow2"
          file_name          = "haos.qcow2"
          checksum           = "deadbeef"
          checksum_algorithm = "sha256"
        }
        tags = ["terraform", "haos"]
      }
    }
  }

  assert {
    condition     = output.ansible_inventory.vms["haos"].node == "proxmox-2"
    error_message = "disk_image VM (vendor image import, no clone_template/cdrom) must plan and land on its node"
  }
}

# --- base LXC template ---
#
# ansible-proxmox ensures this exact filename on every node's local storage
# (pve_repositories role). It used to re-declare the value in its own defaults,
# kept aligned with this module by a code comment; publishing it here makes
# deployment.json the single place the base image is named.

run "ansible_inventory_ct_template_published" {
  command = plan

  assert {
    condition     = output.ansible_inventory.ct_template != ""
    error_message = "ansible_inventory must publish a non-empty ct_template — ansible-proxmox downloads this filename onto each node and container creation references it by name"
  }
}

run "ansible_inventory_ct_template_reflects_input" {
  command = plan

  variables {
    proxmox_ct_template_debian = "debian-13-standard_13.6-1_amd64.tar.zst"
  }

  assert {
    condition     = output.ansible_inventory.ct_template == "debian-13-standard_13.6-1_amd64.tar.zst"
    error_message = "ct_template must carry the configured template through to the inventory, so bumping the base image in deployment.json reaches ansible-proxmox"
  }
}

# The stack's own object type is where `on_boot` went missing: `modules/
# proxmox-vm` declared it, the resource wired it, but `var.vms` here did not
# list it, so an object type constraint dropped it before it ever reached the
# module. Every guest was pinned to the default. Nothing failed — the wiring
# used `try()`, which turns a missing attribute into a silent fallback.
#
# The passthrough test in modules/proxmox-vm cannot catch this: it feeds that
# module directly and never crosses this type boundary. So assert here that the
# fields survive the stack's own type. Referencing an attribute the type does
# not declare fails the run, which is exactly the regression.
run "startup_fields_survive_the_stack_object_type" {
  command = plan

  variables {
    vms = {
      manual = {
        vm_id     = 212
        group     = "proxmox"
        node_name = "proxmox-1"
        name      = "manual-start-only"
        vlan      = "apps"
        on_boot   = false
        started   = false
      }
    }
  }

  # Assert through the published output, NOT through `var.vms`. A test's own
  # `variables` block bypasses the variable's type constraint, so an assertion
  # reading `var.vms["manual"].on_boot` passes even with `on_boot` deleted from
  # the type — verified by deleting it. That reads as coverage and is none.
  assert {
    condition     = output.ansible_inventory.vms["manual"].on_boot == false
    error_message = "on_boot did not survive the stack's vms object type — deployment.json could ask a guest not to start with its node and be silently ignored."
  }

  assert {
    condition     = output.ansible_inventory.vms["manual"].started == false
    error_message = "started did not survive the stack's vms object type — deployment.json could ask for a manually-started guest and terraform would power it on anyway."
  }
}

# The VDI split-tunnel routes are (destination, gateway) pairs assembled from two
# separate places in this file, and BOTH halves are useless alone. Assert them
# through the output for the same reason as the startup fields above: a test's
# own `variables` block bypasses the object type, so reading `var.vms[...]`
# would pass with the attribute deleted from the type.
run "vdi_route_inputs_reach_the_inventory" {
  command = plan

  variables {
    vdi_preserved_vlans = ["apps", "siem"]

    vms = {
      desktop = {
        vm_id     = 213
        group     = "proxmox"
        node_name = "proxmox-1"
        name      = "vdi-desktop"
        vlan      = "apps"
        tags      = ["vdi"]
      }
    }
  }

  # The gateway half. cidrhost(<apps cidr>, 1) — derived, never written down, so
  # the assertion derives it the same way rather than pinning an octet.
  assert {
    condition     = output.ansible_inventory.vms["desktop"].gateway == cidrhost(var.network_cidrs["apps"], 1)
    error_message = "A VM's gateway did not reach the inventory — a VDI guest cannot discover it once a VPN client owns the default route, so the persistent LAN routes cannot be built."
  }

  # The destination half, in the order the vlan keys were listed.
  assert {
    condition = output.ansible_inventory.vdi_preserved_cidrs == [
      var.network_cidrs["apps"], var.network_cidrs["siem"],
    ]
    error_message = "vdi_preserved_vlans did not resolve into vdi_preserved_cidrs — the VDI role would receive no destinations and silently add no routes."
  }
}

# Negative control. Without this, the run above still passes if the feature were
# hard-wired on, which would push routes at every estate that never asked for
# them. Empty is the default and must stay a real no-op.
run "vdi_routes_stay_empty_when_no_vlans_are_listed" {
  command = plan

  assert {
    condition     = length(output.ansible_inventory.vdi_preserved_cidrs) == 0
    error_message = "vdi_preserved_cidrs is non-empty with vdi_preserved_vlans unset — the VDI routing standard must be opt-in."
  }
}

# vlan_cidrs publishes exactly the listed VLANs, keyed by name. The default lists
# one VLAN. An explicit list replaces it, and a key missing from network_cidrs is
# dropped, never invented, so a consumer that needs it fails closed.
run "vlan_cidrs_publish_the_default_vlan_only" {
  command = plan

  assert {
    condition     = output.ansible_inventory.vlan_cidrs == { apps = var.network_cidrs["apps"] }
    error_message = "vlan_cidrs did not publish exactly the default VLAN's subnet."
  }
}

run "vlan_cidrs_follow_the_listed_vlans" {
  command = plan

  variables {
    inventory_published_vlans = ["siem", "no-such-vlan"]
  }

  assert {
    condition     = output.ansible_inventory.vlan_cidrs == { siem = var.network_cidrs["siem"] }
    error_message = "vlan_cidrs published a VLAN that was not listed, or kept a key that network_cidrs lacks."
  }
}

# Regression: the published gateway was originally the cloud-init one, which is
# null on a DHCP-first guest. The estate is DHCP-first by design, so that guard
# rejected every real VDI guest while every test passed — none of them declared
# dhcp. A VDI guest addressed by lease must still publish its VLAN's gateway.
run "a_dhcp_first_vdi_guest_still_publishes_its_gateway" {
  command = plan

  variables {
    vdi_preserved_vlans = ["apps"]

    vms = {
      leased = {
        vm_id     = 995119
        group     = "proxmox"
        node_name = "proxmox-1"
        name      = "vdi-leased"
        vlan      = "apps"
        dhcp      = true
        tags      = ["vdi"]
      }
    }
  }

  assert {
    condition     = output.ansible_inventory.vms["leased"].gateway == cidrhost(var.network_cidrs["apps"], 1)
    error_message = "A DHCP-first VDI guest published no gateway — its split-tunnel routes cannot be built, and DHCP-first is the estate default rather than the exception."
  }
}

# Proxmox validates a downloaded file's extension against the content type it is
# filed under, and separately refuses an iso-type volume as a disk import source.
# Getting these out of step aborted two applies before the inventory published:
# .qcow2 under `iso` failed at download, .img under `iso` failed one step later
# at disk creation. `import` is the content type that accepts a disk image, and
# UPLOAD_IMPORT_EXT_RE_1 is what it accepts.
run "the_cloud_image_filename_matches_the_import_content_type" {
  command = plan

  assert {
    condition     = can(regex("(?i)\\.(qcow2|raw|vmdk|ova)$", var.debian_cloudimg_file_name))
    error_message = "debian_cloudimg_file_name must end in .qcow2, .raw, .vmdk or .ova — those are the extensions Proxmox accepts for `import` content, and a mismatch aborts the apply before the inventory is published."
  }
}

# --- host_services removal ---

# The former global host_services.nas had no node selector, so every node built
# an identical NAS. Shares now live on the dataset they serve, in node_storage.
# Asserted rather than merely deleted: a consumer still reading host_services
# would otherwise fail at converge time, not here.
run "ansible_inventory_has_no_host_services" {
  command = plan

  assert {
    condition     = !can(output.ansible_inventory.host_services)
    error_message = "ansible_inventory must no longer expose 'host_services'; shares are declared per dataset in node_storage"
  }
}


# --- guest sizing, for Nautobot's VirtualMachine fields ---

# Nautobot models vcpus/memory/disk natively and every guest read null, because
# nothing carried the declared sizing downstream: the desired state has it, the
# inventory did not, so the seed bundle could not either.
#
# Asserted as a CONTRACT rather than trusted: these are plain attribute reads
# (not try()), so an undeclared attribute breaks the plan instead of publishing
# a null that looks like "this guest has no sizing".
run "ansible_inventory_publishes_guest_sizing" {
  command = plan

  # This run needs its OWN containers: the file-level fixture declares none, and
  # `alltrue([])` is TRUE — so every assertion below would pass vacuously against
  # an empty map. Caught by mutation: rescaling memory x1024 left the suite green
  # until this fixture existed.
  variables {
    containers = {
      "sizing-probe" = {
        node_name        = "proxmox-1"
        vm_id            = 199
        group            = "proxmox"
        hostname         = "sizing-probe"
        vlan             = "dns"
        cpu_cores        = 4
        memory_dedicated = 8192
        root_disk        = { size = 24 }
      }
    }
    # A VM too. Same reason the containers fixture exists: `alltrue([])` is TRUE,
    # so the VM assertions below were vacuous until something was here. This was
    # caught by mutation twice -- fixed for containers, then reintroduced for
    # vms, and only the mutation showed it.
    vms = {
      "sizing-probe-vm" = {
        node_name        = "proxmox-1"
        vm_id            = 198
        group            = "proxmox"
        name             = "sizing-probe-vm"
        vlan             = "apps"
        cpu_cores        = 8
        memory_dedicated = 16384
        boot_disk        = { size = 64 }
      }
    }
  }

  # The fixture must actually reach the output, or the checks below are vacuous
  # again for a different reason.
  assert {
    condition     = length(output.ansible_inventory.containers) > 0 && length(output.ansible_inventory.vms) > 0
    error_message = "containers or vms published empty, so the sizing assertions below would pass vacuously against an empty map"
  }

  assert {
    condition     = alltrue([for k, c in output.ansible_inventory.containers : can(c.cpu_cores) && can(c.memory_mb) && can(c.disk_gb)])
    error_message = "every published container must carry cpu_cores, memory_mb and disk_gb; a missing field leaves Nautobot's VirtualMachine sizing null"
  }

  # Zero or null would populate Nautobot with confident nonsense, which is worse
  # than an empty field: an empty field is honestly unknown, a 0 reads as real.
  assert {
    condition     = alltrue([for k, c in output.ansible_inventory.containers : c.cpu_cores > 0 && c.memory_mb > 0 && c.disk_gb > 0])
    error_message = "published sizing must be positive; a 0 or null would record a guest as having no CPU, memory or disk"
  }

  # Units are the guest's own and match Nautobot's (memory MB, disk GB) so they
  # map across without conversion. This pins the magnitude: a value rescaled to
  # bytes or GB-as-MB still passes the > 0 check above while being wrong by
  # three orders of magnitude.
  assert {
    condition     = alltrue([for k, c in output.ansible_inventory.containers : c.memory_mb >= 64 && c.memory_mb <= 65536])
    error_message = "memory_mb is outside the declared MB range, which means the unit was rescaled somewhere"
  }

  # VMs too, not just containers. Publishing sizing for containers only left the
  # actual VMs -- the guests the Nautobot field name refers to -- reading null,
  # which looked like success because most guests here ARE containers.
  assert {
    condition     = alltrue([for k, v in output.ansible_inventory.vms : can(v.cpu_cores) && can(v.memory_mb) && can(v.disk_gb)])
    error_message = "every published VM must carry cpu_cores, memory_mb and disk_gb; containers alone is not the field Nautobot means by VM sizing"
  }

  assert {
    condition     = alltrue([for k, v in output.ansible_inventory.vms : v.cpu_cores > 0 && v.memory_mb > 0 && v.disk_gb > 0])
    error_message = "published VM sizing must be positive; a 0 records a guest as having no CPU, memory or disk"
  }

  # EVERY guest-publishing slice, not one at a time. Sizing was added to
  # containers, then vms, then docker_vms and splunk_vm -- three rounds, because
  # each fix addressed the instance instead of the class, and each time the
  # count went UP and looked like success. This asserts across all four slices
  # at once, so a new slice added later fails here rather than shipping blank.
  assert {
    condition = alltrue(flatten([
      for slice in [
        output.ansible_inventory.containers,
        output.ansible_inventory.vms,
        output.ansible_inventory.docker_vms,
        output.ansible_inventory.splunk_vm,
        ] : [
        for k, g in slice : can(g.cpu_cores) && can(g.memory_mb) && can(g.disk_gb)
      ]
    ]))
    error_message = "a guest slice publishes no sizing; every slice must, or those guests read null in Nautobot while the others look fine"
  }

  # splunk_vm is a single fixed key, so it is never empty and needs no
  # non-emptiness guard -- unlike the maps above, where alltrue([]) is TRUE.
  assert {
    condition     = output.ansible_inventory.splunk_vm.splunk.cpu_cores > 0 && output.ansible_inventory.splunk_vm.splunk.disk_gb > 0
    error_message = "the splunk guest must carry positive sizing; it is built by its own module and was missed when vms was fixed"
  }
}

# WHERE a guest's root disk lives must reach the inventory, not just how big it
# is. Cost of it being absent, paid on 2026-08-24: six guests moved from rpool
# to ssd on one node, and the sanoid policy — which can only name datasets it
# can compute — kept snapshotting the old rpool paths. Those paths still held
# the retained pre-move copies, so snapshot counts and timestamps stayed
# healthy while capturing nothing live, on two OpenBao raft voters.
run "ansible_inventory_publishes_container_datastore" {
  command = plan

  # Its own fixture, and deliberately BOTH shapes: one guest that names a
  # datastore explicitly and one that says nothing and must inherit the node
  # default. `alltrue([])` is TRUE, so a single-shape fixture would let the
  # inherit case rot undetected — which is the case that actually matters,
  # because an unset datastore_id is null and null is the failure mode.
  variables {
    datastore_default = "local-zfs"
    containers = {
      "ds-explicit" = {
        node_name        = "proxmox-1"
        vm_id            = 197
        group            = "proxmox"
        hostname         = "ds-explicit"
        vlan             = "dns"
        cpu_cores        = 1
        memory_dedicated = 512
        root_disk        = { size = 8, datastore_id = "ssd" }
      }
      "ds-inherits" = {
        node_name        = "proxmox-1"
        vm_id            = 196
        group            = "proxmox"
        hostname         = "ds-inherits"
        vlan             = "dns"
        cpu_cores        = 1
        memory_dedicated = 512
        root_disk        = { size = 8 }
      }
    }
  }

  assert {
    condition     = length(output.ansible_inventory.containers) == 2
    error_message = "the datastore fixture did not reach the output, so every assertion below would pass vacuously"
  }

  assert {
    condition     = alltrue([for k, c in output.ansible_inventory.containers : can(c.datastore)])
    error_message = "every published container must carry datastore; without it no downstream consumer can compute the guest's dataset path, and a snapshot policy silently keeps naming the old pool"
  }

  # The explicit value must survive unchanged.
  assert {
    condition     = output.ansible_inventory.containers["ds-explicit"].datastore == "ssd"
    error_message = "an explicitly declared root_disk.datastore_id must be published verbatim"
  }

  # The whole point of the coalesce: a guest that declares nothing must publish
  # the EFFECTIVE datastore it will actually be created on, never null. A plain
  # attribute read passes the can() check above while publishing null here.
  assert {
    condition     = output.ansible_inventory.containers["ds-inherits"].datastore == "local-zfs"
    error_message = "a container with no declared datastore_id must publish the node default, not null; null is exactly what makes a consumer fall back to a hardcoded pool"
  }

  # Belt and braces on the same failure: null is falsy-ish in odd ways, so pin
  # non-emptiness independently of the two equality checks above.
  assert {
    condition     = alltrue([for k, c in output.ansible_inventory.containers : c.datastore != null && c.datastore != ""])
    error_message = "published datastore must never be null or empty"
  }
}

# Same contract on the VM side, and it is NOT redundant with the container run
# above: the two resolve the datastore differently. A container's
# root_disk.datastore_id is optional with no default and needs a coalesce; a
# VM's boot_disk.datastore_id is optional(string, "local-lvm") and is therefore
# never null, so it is a plain read. Publishing it for containers only left the
# actual VMs blank — including Splunk's, whose disks pve-w1700's sanoid policy
# names literally.
run "ansible_inventory_publishes_vm_datastore" {
  command = plan

  variables {
    vms = {
      "vm-ds-explicit" = {
        vm_id     = 212
        group     = "proxmox"
        node_name = "proxmox-1"
        name      = "vm-ds-explicit"
        vlan      = "apps"
        tags      = ["docker"]
        boot_disk = { size = 32, datastore_id = "nvme" }
      }
      "vm-ds-default" = {
        vm_id     = 213
        group     = "proxmox"
        node_name = "proxmox-1"
        name      = "vm-ds-default"
        vlan      = "apps"
      }
    }
  }

  assert {
    condition     = length(output.ansible_inventory.vms) == 2
    error_message = "the vm datastore fixture did not reach the output, so every assertion below would pass vacuously"
  }

  assert {
    condition     = alltrue([for k, v in output.ansible_inventory.vms : can(v.datastore)])
    error_message = "every published VM must carry datastore; without it a snapshot policy for a VM disk has to hardcode a pool"
  }

  assert {
    condition     = output.ansible_inventory.vms["vm-ds-explicit"].datastore == "nvme"
    error_message = "an explicitly declared boot_disk.datastore_id must be published verbatim"
  }

  # The type's own default, not null. This is what makes the plain read correct
  # here while the container side needs a coalesce.
  assert {
    condition     = output.ansible_inventory.vms["vm-ds-default"].datastore == "local-lvm"
    error_message = "a VM with no declared boot_disk.datastore_id must publish the type default"
  }

  assert {
    condition     = alltrue([for k, v in output.ansible_inventory.vms : v.datastore != null && v.datastore != ""])
    error_message = "published VM datastore must never be null or empty"
  }

  # docker_vms republishes the same guests under a second key. It had drifted
  # from the vms block before on the sizing fields, so pin the placement field
  # here rather than trusting the two maps to stay in step.
  assert {
    condition     = alltrue([for k, v in output.ansible_inventory.docker_vms : v.datastore != null && v.datastore != ""])
    error_message = "docker_vms is a filtered VIEW of vms and must carry datastore too"
  }

  assert {
    condition     = output.ansible_inventory.docker_vms["vm-ds-explicit"].datastore == "nvme"
    error_message = "docker_vms must publish the same datastore as the vms entry for the same guest"
  }
}

# Every disk a VM actually has, not just its boot disk. `datastore` alone
# advertises coverage that misses the data: docker VM 250 keeps 100G on a
# SECOND disk, so a snapshot policy reading only `datastore` would protect the
# 50G boot volume and silently skip the 100G one.
#
# `path` is READ BACK from the provider (path_in_datastore), never derived by
# counting declared disks. Indices are allocated per (vmid, storage) as
# next-free, so counting is wrong wherever a volume was ever moved -- VM 200
# has fast:vm-200-disk-0 as a RETAINED pre-move rollback and disk-1 as the live
# cold disk. A count-derivation would name the frozen copy.
run "ansible_inventory_publishes_every_vm_disk" {
  command = plan

  variables {
    vms = {
      "multi-disk" = {
        vm_id     = 214
        group     = "proxmox"
        node_name = "proxmox-1"
        name      = "multi-disk"
        vlan      = "apps"
        tags      = ["docker"]
        boot_disk = { size = 50, datastore_id = "ssd", interface = "scsi0" }
        additional_disks = [
          { interface = "scsi1", size = 100, datastore_id = "ssd" },
        ]
      }
    }
  }

  assert {
    condition     = length(output.ansible_inventory.vms) == 1
    error_message = "the multi-disk fixture did not reach the output, so every assertion below would pass vacuously"
  }

  assert {
    condition     = can(output.ansible_inventory.vms["multi-disk"].disks)
    error_message = "every published VM must carry a disks list; without it a consumer can only see the boot disk"
  }

  # The whole point: BOTH disks, not one. A boot-disk-only publish passes the
  # can() check above while silently halving coverage.
  assert {
    condition     = length(output.ansible_inventory.vms["multi-disk"].disks) == 2
    error_message = "a VM declaring a boot disk plus one additional disk must publish TWO disks; publishing one is the silent-half-coverage failure this run exists to catch"
  }

  # Every entry must be usable as a dataset path. A null/empty path is worse
  # than a missing key: it renders as "<pool>/" and looks plausible.
  assert {
    condition = alltrue([
      for d in output.ansible_inventory.vms["multi-disk"].disks :
      d.datastore != null && d.datastore != "" && d.path != null && d.path != ""
    ])
    error_message = "each published disk needs a non-empty datastore AND path; either being empty yields a plausible-looking but wrong dataset path"
  }

  assert {
    condition = alltrue([
      for d in output.ansible_inventory.vms["multi-disk"].disks : d.datastore == "ssd"
    ])
    error_message = "each disk must publish its OWN datastore, not the VM's boot datastore"
  }

  # docker_vms is a filtered view of the same guests and had already drifted
  # from vms once on the sizing fields.
  assert {
    condition     = length(output.ansible_inventory.docker_vms["multi-disk"].disks) == 2
    error_message = "docker_vms must publish the same disks list as the vms entry for the same guest"
  }
}

# Splunk's own disks. This guest is built by a dedicated module, so it is NOT in
# var.vms and gets none of the vms-block coverage. `splunk_storage` is DECLARED
# shape only (literally var.tiered_disks) and carries no volume NAME, so before
# this nothing downstream could build Splunk's dataset paths -- which is exactly
# why pve-w1700's sanoid policy names `rpool/data/vm-200-disk-0` literally.
run "ansible_inventory_publishes_splunk_vm_disks" {
  command = plan

  # NOTE ON WHAT A PLAN-TIME TEST CAN AND CANNOT PROVE HERE.
  # `path` comes from path_in_datastore, a COMPUTED attribute. For a resource
  # being created, it is unknown at plan time, so asserting on its VALUE proves
  # nothing -- and iterating the list errors outright with "Iteration over null
  # value". So this run pins only what is knowable statically: that the key is
  # declared and reaches the output at all. Publishing it for containers and
  # var.vms guests while silently omitting Splunk is the regression worth
  # catching, and that is a shape question, not a value one.
  #
  # The VALUE is verified where it is actually knowable: in the apply-time plan
  # diff, which must show `+ path = "vm-200-disk-N"` with the REAL Proxmox-
  # assigned index -- never a counted 0..n-1. On this guest that distinction is
  # load-bearing: fast:vm-200-disk-0 is the retained pre-move rollback and
  # disk-1 is the live cold disk.
  assert {
    condition     = can(output.ansible_inventory.splunk_vm.splunk.disks)
    error_message = "splunk_vm must declare a disks list; splunk_storage is declared shape only (literally var.tiered_disks) and carries no volume name, so without this a snapshot policy has to hardcode Splunk's dataset paths -- which is exactly what pve-w1700's sanoid.conf does today"
  }
}

# --- HA relocation target + primary node (declared-attribute contract) -------
#
# Both of these replace values a consumer used to carry itself: the relocation
# partner was a node pair configured in the consuming repo, and "which node is
# primary" came from an environment variable naming nodes by positional
# ordinal. Neither failed loudly when it drifted — the pair simply excluded
# guests it could not express, and the ordinal resolved to a placeholder.
#
# These attributes are therefore only useful if they actually reach the
# published inventory, and a type that does not NAME an attribute strips it
# silently. That is exactly what these runs catch: without the reads in
# inventory_containers.tf / inventory_assembly.tf they return null, not an
# error, and the consumer is back to guessing.

run "ansible_inventory_publishes_ha_replication_target" {
  command = plan

  variables {
    nodes = {
      proxmox-1 = { role = "node-1" }
      proxmox-2 = { role = "node-2", cluster_roles = ["storage"] }
    }
    containers = {
      "replicated-ct" = {
        vm_id                 = 220
        group                 = "proxmox"
        node_name             = "proxmox-1"
        hostname              = "replicated-ct"
        vlan                  = "media_svc"
        ha_replication_target = "proxmox-2"
      }
      "standalone-ct" = {
        vm_id     = 221
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "standalone-ct"
        vlan      = "media_svc"
      }
    }
  }

  assert {
    condition     = output.ansible_inventory.containers["replicated-ct"].ha_replication_target == "proxmox-2"
    error_message = "containers must publish ha_replication_target — it is the only node an HA manager may relocate the guest to, and an unpublished value sends the consumer back to a hardcoded node pair"
  }

  assert {
    condition     = output.ansible_inventory.containers["standalone-ct"].ha_replication_target == null
    error_message = "a guest with no replica must publish ha_replication_target as null, so a consumer can tell 'not replicated' from 'replicated somewhere I cannot see' — never a default node"
  }
}

# --- models_mount_path (llama_cpp role's tofu-derived models dir) -----------

run "ansible_inventory_publishes_models_mount_path" {
  command = plan

  variables {
    nodes = {
      "proxmox-2" = { role = "node-2", tags = ["nvidia-gpu"], commissioned = null }
    }
    containers = {
      "llm-fast" = {
        vm_id     = 610010
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "llm-fast"
        vlan      = "ai"
        dhcp      = true
        tags      = ["llm-fast"]
        mount_points = [
          { volume = "/models-pool/llama-cpp", path = "/var/lib/llm" },
          { volume = "/models-pool/llm-origin", path = "/var/lib/llm-origin", read_only = false },
          { volume = "/var/lib/llm-cache", path = "/var/lib/llm-cache" },
        ]
      }
      "llm-ada-lovelace-6X-16GB-embed" = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "proxmox-2"
        hostname  = "llm-ada-lovelace-6X-16GB-embed"
        vlan      = "ai"
        dhcp      = true
        tags      = ["llm-fast", "gpu-passthrough"]
      }
    }
    node_storage = {
      "proxmox-1" = {
        pools = {
          bulk = {
            datasets = {
              models = {
                quota      = "300G"
                nfs_export = "rw,all_squash"
                nfs_export_permissions = {
                  owner = "65534"
                  group = "65534"
                  mode  = "0775"
                }
              }
            }
          }
        }
        nfs_mounts = [
          { src = "storage:/bulk/models", path = "/var/lib/llm" },
        ]
      }
    }
  }

  assert {
    condition     = output.ansible_inventory.containers["llm-fast"].models_mount_path == "/var/lib/llm"
    error_message = "a container with a mount_point at var.llm_models_mount_path must publish that path as models_mount_path — the llama_cpp role derives llama_cpp_models_dir from this instead of a hardcoded default"
  }

  assert {
    condition     = output.ansible_inventory.containers["llm-ada-lovelace-6X-16GB-embed"].models_mount_path == null
    error_message = "a container with no mount at var.llm_models_mount_path must publish models_mount_path as null, so the consumer can tell 'no shared mount' from 'mount not yet known' — never a guessed path"
  }

  assert {
    condition     = output.ansible_inventory.containers["llm-fast"].models_origin_mount_path == "/var/lib/llm-origin"
    error_message = "a container with a mount at var.llm_models_origin_mount_path must publish that path as models_origin_mount_path"
  }

  assert {
    condition     = output.ansible_inventory.containers["llm-fast"].models_origin_mount_read_only == false
    error_message = "a writable declared model-origin mount must publish its actual read_only setting"
  }

  assert {
    condition     = output.ansible_inventory.containers["llm-ada-lovelace-6X-16GB-embed"].models_origin_mount_path == null
    error_message = "a container without a model-origin mount must publish null instead of a guessed path"
  }

  assert {
    condition     = output.ansible_inventory.containers["llm-ada-lovelace-6X-16GB-embed"].models_origin_mount_read_only == null
    error_message = "a container without a model-origin mount must publish null instead of a guessed read_only setting"
  }

  assert {
    condition     = output.ansible_inventory.containers["llm-fast"].models_cache_mount_path == "/var/lib/llm-cache"
    error_message = "a container with a mount at var.llm_models_cache_mount_path must publish that path for the GPU serving role"
  }

  assert {
    condition     = output.ansible_inventory.containers["llm-ada-lovelace-6X-16GB-embed"].models_cache_mount_path == null
    error_message = "a container without a model-cache mount must publish null instead of a guessed cache path"
  }

  assert {
    condition     = output.ansible_inventory.node_storage["proxmox-1"].nfs_mounts[0].src == "storage:/bulk/models"
    error_message = "node-declared NFS client mounts must survive the typed node_storage inventory contract"
  }

  assert {
    condition     = output.ansible_inventory.node_storage["proxmox-1"].pools.bulk.datasets.models.nfs_export_permissions.mode == "0775"
    error_message = "declared NFS export permissions must survive the typed node_storage inventory contract"
  }
}

# --- models_mount_storage / _size / _read_only (a consumer that must CREATE
# the mount, not just read a path assumed to already exist — e.g.
# ansible-proxmox's llm_model_store_seed attaching a newly-declared mount to
# an existing guest, since mount_point is ignore_changes'd here and terraform
# never applies it after first creation) -------------------------------------

run "ansible_inventory_publishes_models_mount_allocation_spec" {
  command = plan

  variables {
    nodes = {
      "proxmox-2" = { role = "node-2", tags = ["nvidia-gpu"], commissioned = null }
    }
    containers = {
      "llm-fast" = {
        vm_id     = 610012
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "llm-fast"
        vlan      = "ai"
        dhcp      = true
        tags      = ["llm-fast"]
        mount_points = [
          { volume = "fast", size = "120G", path = "/var/lib/llm" },
        ]
      }
      "llm-ada-lovelace-6X-16GB-embed" = {
        vm_id     = 503020
        group     = "proxmox"
        node_name = "proxmox-2"
        hostname  = "llm-ada-lovelace-6X-16GB-embed"
        vlan      = "ai"
        dhcp      = true
        tags      = ["llm-fast", "gpu-passthrough"]
      }
    }
  }

  assert {
    condition     = output.ansible_inventory.containers["llm-fast"].models_mount_storage == "fast"
    error_message = "a declared models mount's storage pool must be published — a consumer that has to CREATE the mount (pct set) cannot invent a target storage pool"
  }

  assert {
    condition     = output.ansible_inventory.containers["llm-fast"].models_mount_size == "120G"
    error_message = "a declared models mount's size must be published — a consumer creating the mount cannot invent an allocation size"
  }

  assert {
    condition     = output.ansible_inventory.containers["llm-fast"].models_mount_read_only == true
    error_message = "an llm-fabric member's models mount with no explicit read_only must publish the SAME derived true main.tf itself would apply — not the raw (null) desired-state value"
  }

  assert {
    condition = (
      output.ansible_inventory.containers["llm-fast"].models_mount_read_only
      == module.containers[0].container_mount_points["llm-fast"]["/var/lib/llm"]
    )
    error_message = "the published inventory's models_mount_read_only must equal the CREATED container's own mount_point.read_only (both read local.container_mount_points) — a second, separately-derived copy of either could drift from the other"
  }

  assert {
    condition = alltrue([
      output.ansible_inventory.containers["llm-ada-lovelace-6X-16GB-embed"].models_mount_storage == null,
      output.ansible_inventory.containers["llm-ada-lovelace-6X-16GB-embed"].models_mount_size == null,
      output.ansible_inventory.containers["llm-ada-lovelace-6X-16GB-embed"].models_mount_read_only == null,
    ])
    error_message = "a container with no mount at var.llm_models_mount_path must publish null allocation fields too, matching models_mount_path"
  }
}

run "ansible_inventory_models_mount_read_only_explicit_override_published" {
  command = plan

  variables {
    containers = {
      "llm-fast" = {
        vm_id     = 610014
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "llm-fast"
        vlan      = "ai"
        dhcp      = true
        tags      = ["llm-fast"]
        mount_points = [
          { volume = "fast", size = "120G", path = "/var/lib/llm", read_only = false },
        ]
      }
    }
  }

  assert {
    condition     = output.ansible_inventory.containers["llm-fast"].models_mount_read_only == false
    error_message = "an explicit read_only = false in the desired state must be published as-is, not overridden by the fabric derivation"
  }
}

run "ansible_inventory_publishes_primary_node" {
  command = plan

  variables {
    proxmox_node = "proxmox-1"
    nodes = {
      proxmox-1 = { role = "node-1" }
      proxmox-2 = { role = "node-2", cluster_roles = ["storage"] }
    }
  }

  assert {
    condition     = output.ansible_inventory.proxmox_node == "proxmox-1"
    error_message = "ansible_inventory must publish proxmox_node so consumers resolve the primary node from the desired state instead of an environment variable"
  }

  assert {
    condition = one([
      for node_key, node in output.ansible_inventory.nodes : node_key
      if contains(node.cluster_roles, "storage")
    ]) == "proxmox-2"
    error_message = "nodes must publish cluster_roles so a consumer can resolve 'the node that serves bulk storage' by role rather than by name"
  }

  assert {
    condition     = output.ansible_inventory.proxmox_user == "root"
    error_message = "ansible_inventory must publish proxmox_user so ansible-proxmox reads the same login user this module uses, instead of a hardcoded default"
  }
}

# --- GPU serving, pinned-small, and classifier guests: inventory, mounts, fronted names --

run "gpu_medium_and_small_guests_publish_inventory_and_ingress" {
  command = plan

  variables {
    containers = {
      "llm-blackwell-7-96GB-medium" = {
        vm_id            = 503030
        group            = "proxmox"
        node_name        = "proxmox-1"
        hostname         = "llm-blackwell-7-96GB-medium"
        vlan             = "ai"
        dhcp             = true
        unprivileged     = false
        cpu_cores        = 12
        memory_dedicated = 49152
        root_disk        = { size = 64 }
        tags             = ["terraform", "container", "ai", "llm-fast", "llm-gpu", "gpu-passthrough"]
        mount_points = [
          { volume = "/var/lib/llm-cache", path = "/var/lib/llm-cache", backup = false },
          { volume = "/var/lib/llm-origin", path = "/var/lib/llm-origin", read_only = false, backup = false },
        ]
      }
      "llm-blackwell-7-96GB-small" = {
        vm_id            = 503040
        group            = "proxmox"
        node_name        = "proxmox-1"
        hostname         = "llm-blackwell-7-96GB-small"
        vlan             = "ai"
        dhcp             = true
        memory_dedicated = 4096
        tags             = ["terraform", "container", "ai", "llm-fast", "llm-gpu-small", "gpu-passthrough"]
      }
      "llm-blackwell-7-96GB-classify" = {
        vm_id            = 503050
        group            = "proxmox"
        node_name        = "proxmox-1"
        hostname         = "llm-blackwell-7-96GB-classify"
        vlan             = "ai"
        dhcp             = true
        memory_dedicated = 8192
        tags             = ["terraform", "container", "ai", "llm-gpu-classify", "gpu-passthrough"]
      }
    }
    nodes = {
      "proxmox-1" = { role = "node-1", tags = ["nvidia-gpu"], commissioned = null }
    }
    node_storage = {
      "proxmox-1" = {
        pools = {}
        nfs_mounts = [
          { src = "storage:/bulk/models", path = "/var/lib/llm-origin", opts = "rw,hard,nofail,_netdev,timeo=600" },
        ]
      }
    }
  }

  assert {
    condition     = output.ansible_inventory.containers["llm-blackwell-7-96GB-medium"].models_cache_mount_path == "/var/lib/llm-cache"
    error_message = "the single-GPU guest must publish its node-local cache mount path"
  }

  assert {
    condition     = output.ansible_inventory.containers["llm-blackwell-7-96GB-medium"].models_origin_mount_path == "/var/lib/llm-origin" && output.ansible_inventory.containers["llm-blackwell-7-96GB-medium"].models_origin_mount_read_only == false
    error_message = "the single-GPU guest must publish a writable origin mount (explicit read_only = false)"
  }

  assert {
    condition     = output.ansible_inventory.containers["llm-blackwell-7-96GB-medium"].models_mount_path == null
    error_message = "the single-GPU guest declares no shared serving mount and must publish null for it"
  }

  assert {
    condition     = output.ansible_inventory.containers["llm-blackwell-7-96GB-small"].memory_mb == 4096 && contains(output.ansible_inventory.containers["llm-blackwell-7-96GB-small"].tags, "llm-gpu-small") && !contains(output.ansible_inventory.containers["llm-blackwell-7-96GB-small"].tags, "llm-gpu")
    error_message = "the pinned small guest must publish its memory and small-role tag without engine selection"
  }

  assert {
    condition     = can(regex("(^|,)hard(,|$)", output.ansible_inventory.node_storage["proxmox-1"].nfs_mounts[0].opts)) && !can(regex("(^|,)soft(,|$)", output.ansible_inventory.node_storage["proxmox-1"].nfs_mounts[0].opts))
    error_message = "the writable origin NFS mount must be declared hard, never soft"
  }

  assert {
    condition     = one([for r in output.ansible_inventory.ingress : r if r.name == "llm-blackwell-7-96GB-medium"]).port == local.pipeline_constants.service_ports.llm_fast_api && !one([for r in output.ansible_inventory.ingress : r if r.name == "llm-blackwell-7-96GB-medium"]).sso
    error_message = "the single-GPU guest must publish an ungated ingress route to the serving port"
  }

  assert {
    condition     = one([for r in output.ansible_inventory.ingress : r if r.name == "llm-blackwell-7-96GB-small"]).port == local.pipeline_constants.service_ports.llm_fast_api && !one([for r in output.ansible_inventory.ingress : r if r.name == "llm-blackwell-7-96GB-small"]).sso
    error_message = "the pinned small guest must publish an ungated ingress route to the serving port"
  }

  assert {
    condition     = keys(local.llm_classify_container_ids) == ["llm-blackwell-7-96GB-classify"]
    error_message = "only guests tagged llm-gpu-classify must receive classifier firewall rules"
  }

  assert {
    condition     = length([for route in output.ansible_inventory.ingress : route if route.name == "llm-blackwell-7-96GB-classify"]) == 0
    error_message = "the classifier guest must not receive a public ingress route"
  }
}

run "gpu_engine_selector_drives_the_published_pair_state" {
  command = plan

  variables {
    llm_gpu_engine = "llama_cpp"
    nodes = {
      compute-a = { role = "compute", tags = ["nvidia-gpu"] }
    }
    containers = {
      "engine-a" = {
        hostname                = "llm-ada-lovelace-6-24GB-engine-a"
        vm_id                   = 610021
        group                   = "proxmox"
        node_name               = "compute-a"
        vlan                    = "ai"
        dhcp                    = true
        tags                    = ["gpu-passthrough"]
        llm_gpu_engine_identity = "llama_cpp"
        llm_gpu_accelerator     = "gpu-secondary"
      }
      "engine-b" = {
        hostname                = "llm-ada-lovelace-6-24GB-engine-b"
        vm_id                   = 610022
        group                   = "proxmox"
        node_name               = "compute-a"
        vlan                    = "ai"
        dhcp                    = true
        tags                    = ["gpu-passthrough"]
        llm_gpu_engine_identity = "vllm"
      }
      "legacy-gpu" = {
        hostname      = "llm-ada-lovelace-6-24GB-legacy"
        vm_id         = 610023
        group         = "proxmox"
        node_name     = "compute-a"
        vlan          = "ai"
        dhcp          = true
        tags          = ["llm-gpu", "gpu-passthrough"]
        started       = true
        start_on_boot = true
      }
    }
  }

  assert {
    condition     = output.ansible_inventory.llm_gpu_engine == "llama_cpp"
    error_message = "the inventory must publish the single selected GPU serving engine."
  }

  assert {
    condition = (
      output.ansible_inventory.containers["engine-a"].llm_gpu_engine_identity == "llama_cpp" &&
      output.ansible_inventory.containers["engine-b"].llm_gpu_engine_identity == "vllm"
    )
    error_message = "each GPU guest must publish its fixed engine identity."
  }

  assert {
    condition = (
      output.ansible_inventory.containers["engine-a"].llm_gpu_accelerator == "gpu-secondary" &&
      !can(output.ansible_inventory.containers["engine-b"].llm_gpu_accelerator)
    )
    error_message = "a GPU guest must publish its accelerator lane only when it declares one."
  }

  assert {
    condition = (
      output.ansible_inventory.containers["engine-a"].started == true &&
      output.ansible_inventory.containers["engine-a"].start_on_boot == true &&
      output.ansible_inventory.containers["engine-b"].started == false &&
      output.ansible_inventory.containers["engine-b"].start_on_boot == false &&
      output.ansible_inventory.containers["legacy-gpu"].started == false &&
      output.ansible_inventory.containers["legacy-gpu"].start_on_boot == false &&
      output.ansible_inventory.containers["legacy-gpu"].llm_gpu_engine_legacy_runtime_managed == true
    )
    error_message = "only the selector-matched engine may run; the legacy guest must be stopped and disabled at boot."
  }
}

run "legacy_gpu_guest_runtime_is_untouched_until_the_pair_is_declared" {
  command = plan

  variables {
    llm_gpu_engine = "llama_cpp"
    containers = {
      "legacy-gpu" = {
        vm_id         = 610023
        group         = "proxmox"
        node_name     = "proxmox-1"
        vlan          = "ai"
        dhcp          = true
        tags          = ["llm-gpu"]
        started       = true
        start_on_boot = true
      }
    }
  }

  assert {
    condition = (
      output.ansible_inventory.containers["legacy-gpu"].started == true &&
      output.ansible_inventory.containers["legacy-gpu"].start_on_boot == true &&
      output.ansible_inventory.containers["legacy-gpu"].llm_gpu_engine_legacy_runtime_managed == false
    )
    error_message = "the legacy GPU guest must keep serving until the replacement pair is declared."
  }
}

run "gpu_engine_pair_rejects_duplicate_engine_identity" {
  command = plan

  variables {
    llm_gpu_engine = "vllm"
    nodes = {
      compute-a = { role = "compute", tags = ["nvidia-gpu"] }
    }
    containers = {
      "engine-a" = {
        hostname                = "llm-ada-lovelace-6-24GB-engine-a"
        vm_id                   = 610021
        group                   = "proxmox"
        node_name               = "compute-a"
        vlan                    = "ai"
        dhcp                    = true
        tags                    = ["gpu-passthrough"]
        llm_gpu_engine_identity = "llama_cpp"
      }
      "engine-b" = {
        hostname                = "llm-ada-lovelace-6-24GB-engine-b"
        vm_id                   = 610022
        group                   = "proxmox"
        node_name               = "compute-a"
        vlan                    = "ai"
        dhcp                    = true
        tags                    = ["gpu-passthrough"]
        llm_gpu_engine_identity = "llama_cpp"
      }
      "legacy-gpu" = {
        hostname      = "llm-ada-lovelace-6-24GB-legacy"
        vm_id         = 610023
        group         = "proxmox"
        node_name     = "compute-a"
        vlan          = "ai"
        dhcp          = true
        tags          = ["llm-gpu", "gpu-passthrough"]
        started       = true
        start_on_boot = true
      }
    }
  }

  expect_failures = [terraform_data.llm_gpu_engine_pair_guard]
}

run "gpu_engine_selector_enables_only_its_matching_guest" {
  command = plan

  variables {
    llm_gpu_engine = "vllm"
    nodes = {
      compute-a = { role = "compute", tags = ["nvidia-gpu"] }
    }
    containers = {
      "engine-a" = {
        hostname                = "llm-ada-lovelace-6-24GB-engine-a"
        vm_id                   = 610021
        group                   = "proxmox"
        node_name               = "compute-a"
        vlan                    = "ai"
        dhcp                    = true
        tags                    = ["gpu-passthrough"]
        llm_gpu_engine_identity = "llama_cpp"
      }
      "engine-b" = {
        hostname                = "llm-ada-lovelace-6-24GB-engine-b"
        vm_id                   = 610022
        group                   = "proxmox"
        node_name               = "compute-a"
        vlan                    = "ai"
        dhcp                    = true
        tags                    = ["gpu-passthrough"]
        llm_gpu_engine_identity = "vllm"
      }
      "legacy-gpu" = {
        hostname      = "llm-ada-lovelace-6-24GB-legacy"
        vm_id         = 610023
        group         = "proxmox"
        node_name     = "compute-a"
        vlan          = "ai"
        dhcp          = true
        tags          = ["llm-gpu", "gpu-passthrough"]
        started       = true
        start_on_boot = true
      }
    }
  }

  assert {
    condition     = output.ansible_inventory.llm_gpu_engine == "vllm"
    error_message = "the selected engine must be published to inventory."
  }

  assert {
    condition = (
      output.ansible_inventory.containers["engine-a"].started == false &&
      output.ansible_inventory.containers["engine-a"].start_on_boot == false &&
      output.ansible_inventory.containers["engine-b"].started == true &&
      output.ansible_inventory.containers["engine-b"].start_on_boot == true
    )
    error_message = "only the selector-matched engine guest may be running."
  }
}

run "node_memory_budgets_are_optional_in_published_inventory" {
  command = plan
  variables {
    nodes = {
      compute-a = { role = "compute", memory_budget_mb = 29761 }
      server-a  = { role = "server", cluster_roles = ["storage"] }
    }
  }
  assert {
    condition     = output.ansible_inventory.nodes["compute-a"].memory_budget_mb == 29761
    error_message = "The published inventory must retain configured node budgets."
  }
  assert {
    condition     = !contains(keys(output.ansible_inventory.nodes["server-a"]), "memory_budget_mb")
    error_message = "Legacy nodes must omit the absent budget rather than publish null."
  }
  assert {
    condition     = output.ansible_inventory.nodes["server-a"].cluster_roles == tolist(["storage"])
    error_message = "Budget omission must preserve the existing node contract."
  }
}

run "ansible_inventory_publishes_storage_mounts_and_excludes_bind_mounts" {
  command = plan

  variables {
    containers = {
      "storage-test" = {
        vm_id     = 610030
        group     = "proxmox"
        node_name = "proxmox-1"
        hostname  = "storage-test"
        vlan      = "data"
        dhcp      = true
        mount_points = [
          { volume = "/bulk/data", path = "/data" },
          { volume = "bulk", size = "500G", path = "/srv/object-storage" },
          { volume = "fast", size = "20G", path = "/var/cache" },
        ]
      }
    }
  }

  assert {
    condition = (
      output.ansible_inventory.containers["storage-test"].storage_mount_points == [
        { mp_index = 1, path = "/srv/object-storage", size = "500G", volume = "bulk" },
        { mp_index = 2, path = "/var/cache", size = "20G", volume = "fast" },
      ]
    )
    error_message = "only size-backed storage mounts must be published, with their creation-time mp indexes, path, size, and storage id"
  }
}
