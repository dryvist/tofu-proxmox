# Container schema notes

Long-form rationale for fields of the `containers` variable in
`modules/proxmox-stack/variables-containers.tf`. It lives here rather than
inline so that file stays under the repository's per-file size gate; each
field there carries a one-line summary and a pointer to its section below.

## `group` — what the guest is and who changes it (required)

Every guest names one group from the
[shared list](https://github.com/jpe-ansible/homelab-contracts/blob/main/schemas/groups-v1.json); the plan refuses any
other. It becomes the tag `group-<name>`, prefixed because bare words such as `media` already select backups and
firewall rules. It also decides which state owns the guest
([One state per group](GUEST_GROUP_STATE_UNITS.md)). A per-node service sets it in `container_defaults`.

## `dhcp` — DNS-first addressing

DNS-first addressing (see docs vmid-network-tiers). When true the guest
takes its address by DHCP and is referenced by FQDN everywhere — no
vm_id-derived IP is computed, so it may carry a 6-digit positional VMID
the /24 cidrhost math could not express. DNS owns the address, so the
guest stays reachable across re-IP and rebuild.

This is the DEFAULT for ordinary guests, and it is a plain pool lease: there
is no reserved octet to declare, because there is nothing to declare it
against. The gateway answers DNS for its own lease-table clients, so a
leased guest is reachable by name with its address written down nowhere.
(A `reserved_host` field once pinned a hand-chosen octet here, in the
controller, and in the DNS zone at once — one address in three systems,
which drifted repeatedly. Removed; do not reintroduce it.)

Set dhcp = false ONLY for network and critical guests (resolvers, ingress,
secrets) — they pin ip_config.ipv4_address so that relocating one of them
never requires touching the guests that point at it.

## `network_interfaces[].vlan` — ingress VLAN legs

Each container's first network interface keeps the container-level `vlan`;
leave `network_interfaces[0].vlan` unset. A later interface may set `vlan` to
a key present in both `network_cidrs` and `vlan_ids`. This is an extra VLAN leg
and is valid only for a container tagged `ingress`. An unset value on any NIC
inherits the container-level VLAN.

Extra VLAN legs are static. For ingress containers sorted by their map key, the
first leg on each extra VLAN receives host 7, the next receives host 8, and the
address mask comes from that VLAN's CIDR. These legs have no gateway and use a
provider-generated MAC. The first NIC retains the container's existing DHCP or
static IP, gateway and MAC behavior. With at least two ingress containers, the
inventory publishes `ingress_vips_by_vlan` and `ingress_legs` only for VLANs
that every ingress container has a NIC on; each VIP uses host 9. The existing
`ingress_vip` and `ingress_hosts` fields keep their current meaning.

```hcl
containers = {
  "traefik-10" = {
    vlan = "mgmt"
    tags = ["terraform", "container", "ingress"]
    network_interfaces = [
      { name = "eth0" },
      { name = "eth1", vlan = "apps" },
    ]
  }
  "traefik-30" = {
    vlan = "mgmt"
    tags = ["terraform", "container", "ingress"]
    network_interfaces = [
      { name = "eth0" },
      { name = "eth1", vlan = "apps" },
    ]
  }
}
```

## Expected resources (SHOULD)

Declare the expected sustained average and the maximum observed or expected
peak for capacity planning and comparison with measured telemetry. Each field
is optional, but when the same field appears in both periods, peak must be at
least avg.

| Field | Unit |
| --- | --- |
| `cpu_cores` | Fractional cores |
| `memory_mib` | MiB |
| `io_read_mbps`, `io_write_mbps` | Megabytes per second |
| `io_read_iops`, `io_write_iops` | Operations per second |
| `net_in_mbps`, `net_out_mbps` | Megabits per second |

This declaration is warn-only today; every guest should have both `avg` and
`peak`. It will become required in a later change.

```hcl
expected_resources = {
  avg  = { cpu_cores = 0.5, memory_mib = 384 }
  peak = { cpu_cores = 1.0, memory_mib = 512 }
}
```

## Disk placement

Each pool in `node_storage` can declare `media` as `hdd` or `ssd`. The plan
fails when a guest whose `avg` read plus write is 1 MB/s or more has a disk on an
`hdd` pool. Move the disk to an `ssd` pool, or set `hdd_reason` on the guest to
say why it belongs there. A guest without `avg` figures, or a pool without
`media`, is not judged.

## Resource caps and node headroom

An unset cap takes the module default, except a container's NIC cap, which is
opt-in (see below). An explicit `0` (Proxmox's "unlimited") is rejected.

| Field | Default | Applies to |
| --- | --- | --- |
| `cpu_profile` | `standard` (weight `100`); `critical` (weight `200`, containers at least 2 cores) | containers, VMs |
| `cpu_limit` | Profile-adjusted core count (containers); `cpu_cores` (VMs) | containers, VMs |
| `cpu_units` | Profile weight (cgroup v2) | containers, VMs |
| `network_rate_limit` | VMs from `proxmox-vm`: `100` MB/s per NIC. Splunk VM and containers: none unless set | containers, VMs |
| `disk_iops`, `disk_mbps` | `15000` IOPS, `250` MB/s per disk and direction | VMs only |

Proxmox has no IO cap for container volumes, so containers carry none. A
container's NIC cap is opt-in because the provider reboots a running container
whenever its network interface changes: setting `network_rate_limit` on a
container restarts it on the next apply. The Splunk VM's NIC cap is opt-in too;
VMs from the `proxmox-vm` module keep the 100 MB/s default.

The defaults live in one place, `modules/guest-caps`. The Splunk guest takes
them too, but its `disk` attribute is in `ignore_changes`, so its disk caps reach
a recreated guest only; the live guest's disks take them by a supervised
`qm set`.

`cpu_profile = "standard"` sets weight `100`; `cpu_profile = "critical"` sets
weight `200` and gives containers at least 2 cores. The plan-time CPU profile
guard limits critical guests to 50% of a node's CPU weight, counted separately
for containers and VMs. This is separate from `critical = true`, which means a
container needs a failover replica.

The node headroom law has two plan-time preconditions. Under it, a node keeps
25% of its RAM free and no guest takes more than half of its cores or RAM.

- `memory_budget_mb` is the RAM the node's guests may declare in total. Set it
  to 75% of the node's RAM to keep the 25% reserve (`checks-node-memory.tf`).
- `guest_max = { cpu_cores, memory_mb }` is the largest single guest the node
  accepts. Set it to half the node's cores and RAM. A guest's `cpu_limit` (or,
  unset, its `cpu_cores`) and `memory_dedicated` must fit
  (`checks-node-headroom.tf`).

A node that declares neither is not judged, so nodes join one at a time as their
guests are sized to fit. CPU headroom is read back from monitoring after an
apply; the plan does not sum cores.

See [container storage and stateful data](CONTAINER_STORAGE.md) for the `mount_points` and `stateful` requirements.

## `cpu_vendor` — placement guard

Nodes, containers and VMs may declare `cpu_vendor` as `amd` or `intel`. When a
guest and its `node_name` node both declare it, the values must match, or plan
fails. Missing values remain valid.

Why: a live migration between CPU vendors can hang the guest, even with a
generic CPU model, and the provider live-migrates a running HA guest on any
`node_name` change. To move a guest to another vendor, migrate it cold (stop,
migrate, start) first, then change `node_name` and `cpu_vendor` together, so the
plan shows no move. HA failover is a cold restart from a replica, so it may
still land on another vendor. No strict vendor HA rule is emitted, because that
would block the fallback.

## `ha_replication_target` — the only relocation target

The node holding this guest's storage-replication (pvesr) copy, and so the
ONLY node a cluster HA manager may relocate it to on node loss. Unset
means the guest has no replica and must be restarted in place.

Declared per guest rather than as a global node pair: a pair is a property
of a guest's storage, not of the cluster, and the single global pair this
replaces could not express a guest whose replica lived anywhere else — so
such guests were simply left out of HA, which is how a singleton with no
relocation target went unrecovered through a node failure.

Consumers must treat a missing value as "not replicated", never as a
default node: relocating a guest onto a node with no copy of its data
fails the start and latches the service in an error state.

## `migrate` — node-change behavior

If omitted, `migrate` defaults to `true` when `ha_replication_target` is set and `false` otherwise; an explicit value always wins.

## `startup_order` — boot ordering

Unset, boot order is derived from the VMID in
`modules/proxmox-container/main.tf` (and `modules/proxmox-vm/locals.tf`, which
carries the identical field for VMs): a guest below 1000 uses its VMID
directly, everything else uses the VMID's thousands prefix. That encodes tier
only by accident of the numbering scheme, so a legacy three-digit guest sorts
ahead of every six-digit one and boots before the ingress, the secret store
and the log collectors. Set `startup_order` on any guest whose boot position
is load-bearing; lower starts first. Leaving it unset keeps the derivation, so
adding the field changes no existing guest.

The desired state reserves the low end for the guests everything else waits
on, lower first:

| Order | Tier |
| --- | --- |
| 10 | DNS resolvers |
| 20 | The secret store |
| 30 | Databases |
| 40 | Ingress |

Every VMID-derived value in this estate is 100 or above, so an explicitly
ordered guest always precedes an unordered one and the rest of the estate
needs no field at all.

`up_delay` stays at the shared 10 s for every guest, tier-0 included. It is a
blind sleep between one guest and the next, not a readiness gate — nothing
checks that the secret store unsealed or that Postgres is accepting
connections — so a larger number would be a guess that lengthens every cold
boot without making any dependant's first connection succeed. The dependants'
own retry is what covers the gap. Raise it only against a measured start time.

### Ordering is per node

Proxmox sequences guest startup **within one node**. There is no cluster-wide
ordering: a guest on one node and a service it depends on on another start
concurrently, and no value of `startup_order` on either changes that. Ordering
is therefore only a guarantee for a dependant colocated with its dependency;
across nodes, the dependant must tolerate the service being absent and retry.

## GPU engine set and Strata isolation

`llm_gpu_engine_identity` assigns each replacement GPU serving guest one of
`llama_cpp`, `vllm`, or `strata`. Declare one guest per identity on the same
node. The shared `llm_gpu_engine` selector chooses the only guest that starts
and starts on boot; its default remains `llama_cpp`, so a declared Strata guest
stays stopped by default. Every engine candidate must carry `gpu-passthrough`.

`llm_gpu_accelerator` names the accelerator lane a GPU guest runs on:
`gpu-primary` or `gpu-secondary`. The inventory publishes it only when set.

The Strata guest is a separate, disposable LXC. Keep secrets and secret mounts
out of it. Before a Strata run, select `strata` and set every other container on
that node to `started = false` and `start_on_boot = false` in the desired
configuration. The plan guard rejects a Strata selection if any other
container would remain running. After the run, restore the previous selector
and container states, then remove the disposable guest from desired state.
