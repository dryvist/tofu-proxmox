# Ingress backend pools + assembled route list — split from ingress.tf so the
# route TABLE (ingress.tf) stays under the shared _file-size workflow's 12 KB
# error threshold (same locals-split treatment as locals-ingress-ha.tf).
# Locals merge across files in the module.
locals {
  # Ingress HA (keepalived VRRP VIP) locals — ingress_vip / ingress_hosts /
  # ingress_container_keys — live in locals-ingress-ha.tf so this file stays under
  # the shared _file-size workflow's 12 KB error threshold (locals merge across
  # files in the module, same split as locals-honeypot.tf / locals-vm-network.tf).

  # Proxmox cluster UI apex backend pool. Load-balanced across commissioned
  # nodes by role FQDN. Traefik skips backend cert verification.
  proxmox_ui_backends = [
    for name, n in var.nodes : "${n.role}.${var.domain}"
    if n.commissioned
  ]

  # Traefik resolves this class to source networks from its non-committed config.
  owned_route_source_class = "agent-owner"
  splunk_route_source_class = anytrue([
    for agent in values(local.agent_firewall_containers) : contains(agent.owns, "splunk")
  ]) ? local.owned_route_source_class : null

  # Assembled routes: one {name, ip, port} per fronted service whose backend
  # container is actually defined (others are skipped, so a partial deployment
  # never emits a dangling route). The backend address comes from
  # local.container_address: a static guest's cidrhost IP, or a DNS-first
  # (dhcp = true) guest's FQDN — same hostname-not-IP shape as proxmox_ui_backends.
  # The Splunk VM is appended separately: it is a VM (not in var.containers), so
  # its IP comes from splunk_derived_ip (siem VLAN) rather than container_address.
  ingress_base = [for route in concat(
    [
      for name, svc in local.ingress_services : merge({
        name        = name
        hostname    = try(svc.hostname, name)
        path_prefix = try(svc.path_prefix, null)
        priority    = try(svc.priority, null)
        ip          = local.container_address[svc.backend]
        port        = svc.port
        # Serving guest. Published so desc and section derive from it.
        owner = svc.backend
        # Authelia forwardAuth gate flag, consumed by the ansible traefik role.
        # Defaults true (gated) unless the table row opts out (sso = false).
        sso           = try(svc.sso, true)
        source_ranges = try(svc.source_ranges, null)
        # Dashboard grouping — see locals-ingress-groups.tf. Inherited from the
        # backend container's VLAN so no second tag list is maintained.
        group = try(svc.group, try(var.containers[svc.backend].vlan, "other"))
        # A route may state its own desc and/or title — several routes on one
        # guest cannot all read as that guest's summary, or all show the same
        # tile name. Each is merged in only when set, so an absent one still
        # falls through to its default below (summary for desc, route name
        # for title).
        }, merge(
        try(svc.desc, null) != null ? { desc = svc.desc } : {},
        try(svc.title, null) != null ? { title = svc.title } : {},
        try(svc.ui, null) != null ? { ui = svc.ui } : {},
        try(svc.public, null) != null ? { public = svc.public } : {},
        try(svc.response_header_timeout, null) != null ? { response_header_timeout = svc.response_header_timeout } : {},
      ))
      if contains(keys(var.containers), svc.backend)
    ],
    [
      merge({
        name  = "splunk"
        owner = "splunk"
        ip    = split("/", local.splunk_derived_ip)[0]
        port  = local.pipeline_constants.service_ports.splunk_web
        # Splunk Web serves HTTPS with a self-signed cert, unlike the HTTP
        # container backends. Traefik must speak https to it and skip verify.
        # Consumers default scheme=http / insecure_tls=false when absent.
        scheme       = "https"
        insecure_tls = true
        sso          = true # browser UI — gated
        }, local.splunk_route_source_class == null ? {} : {
        source_class = local.splunk_route_source_class
      }),
      merge({
        # Splunk management / REST API (splunkd, 8089) fronted at
        # splunk-mgmt.<domain>. Single label deliberately: the *.<domain>
        # wildcard cert covers splunk-mgmt.<domain> but NOT a nested
        # mgmt.splunk.<domain>. splunkd's mgmt port is HTTPS self-signed, so
        # same https + skip-verify backend as the web route above.
        name         = "splunk-mgmt"
        owner        = "splunk"
        ip           = split("/", local.splunk_derived_ip)[0]
        port         = local.pipeline_constants.service_ports.splunk_mgmt
        scheme       = "https"
        insecure_tls = true
        sso          = false # REST API clients (CLI, automation)
        }, local.splunk_route_source_class == null ? {} : {
        source_class = local.splunk_route_source_class
      }),
      {
        # Splunk HEC (8088) fronted at splunk-hec.<domain> on the standard
        # TLS entrypoint. HEC senders (the Cribl edges) must use this name.
        # Same HTTPS self-signed backend treatment as the other Splunk routes
        # above.
        name         = "splunk-hec"
        owner        = "splunk"
        ip           = split("/", local.splunk_derived_ip)[0]
        port         = local.pipeline_constants.service_ports.splunk_hec
        scheme       = "https"
        insecure_tls = true
        sso          = false # HEC token senders (Cribl edges)
      }
    ],
    # Proxmox cluster UI apex (the ingress subdomain apex), load-balanced.
    # apex=true -> the Traefik Host rule is the base domain itself (no <name>.
    # prefix). backends (plural) -> a multi-server loadBalancer; sticky + health
    # checks give a stable per-browser session + drop a down node from the pool.
    # Omitted entirely if no node is commissioned (empty pool -> no route).
    length(local.proxmox_ui_backends) > 0 ? [
      merge({
        name         = "proxmox"
        apex         = true
        backends     = local.proxmox_ui_backends
        port         = local.pipeline_constants.service_ports.proxmox_web
        scheme       = "https"
        insecure_tls = true
        sticky       = true
        health_check = true
        sso          = false # tofu provider / API clients share this route
        ui           = true
        public       = false
        }, { for key, value in {
          fqdn = try(var.proxmox_ingress.fqdn, "")
          } : key => value if var.proxmox_ingress != null }, { for key, value in {
          host_aliases = distinct(try(var.proxmox_ingress.aliases, []))
          tls_domains  = distinct(concat([try(var.proxmox_ingress.fqdn, "")], try(var.proxmox_ingress.aliases, [])))
      } : key => value if var.proxmox_ingress != null })
    ] : [],
    # Proxmox Backup Server appliance: prefer its container during migration,
    # then retain the VM backend until the VM leaves desired state.
    (contains(keys(var.containers), "pbs") || contains(keys(var.vms), "pbs")) ? [
      {
        name         = "pbs"
        owner        = "pbs"
        ip           = contains(keys(var.containers), "pbs") ? local.container_address["pbs"] : local.vm_address["pbs"]
        port         = local.pipeline_constants.service_ports.pbs_web
        scheme       = "https"
        insecure_tls = true
        sso          = false # browser UI and API clients share this route
        ui           = true
        public       = false
      }
    ] : [],
    # ZCode Web runs on the agent-sandbox VM that does not carry the "openhands"
    # tag (locals-ai-sandbox.tf), so a second agent-sandbox VM never displaces
    # it. The host publishes HTTP on 443; Traefik terminates external TLS and
    # applies the default SSO gate. The Ansible role supports one sandbox host.
    length(local.zcode_web_vm_ids) == 1 ? [
      {
        name   = "zcode"
        owner  = keys(local.zcode_web_vm_ids)[0]
        ip     = local.vm_address[keys(local.zcode_web_vm_ids)[0]]
        port   = local.pipeline_constants.service_ports.zcode_web
        scheme = "http"
        sso    = true
      }
    ] : [],
    local.ingress_lb_routes,
    # OpenHands routes (browser UI + automation-events webhook) live in
    # locals-ingress-openhands.tf to keep this file under the shared _file-size
    # 12 KB gate — same split as locals-ingress-iac.tf.
    local.openhands_routes,
    # IaC automation platform routes (Terrakube + Semaphore on the iac-platform
    # VM) — assembled in locals-ingress-iac.tf to keep this file under the shared
    # _file-size 12 KB gate.
    local.iac_platform_routes
    # hostname defaults to the route name; group for a backend-less route comes
    # from the map in locals-ingress-groups.tf. Route-supplied keys win over both.
    ) : merge({
      hostname = route.name
      group    = try(local.ingress_route_groups[route.name], "other")
      owner    = null
      # A row's explicit ui flag wins; otherwise ui follows sso. desc comes
      # from the guest.
      ui = try(route.ui, try(route.sso, true))
      # coalesce, not a try chain: an unset optional attribute is null, which
      # try returns rather than falling through. coalesce rejects "" as an
      # argument, so the outer try supplies the empty default.
      desc = try(coalesce(
        try(var.containers[route.owner].summary, null),
        try(local.ingress_pool_descriptions[route.name], null),
      ), "")
      # Board tile title. Defaults to the route name (unchanged behaviour for
      # every route that does not set one); a route sets its own title when
      # the name is a raw slug that reads as indistinguishable from a sibling
      # route's (see locals-hermes-routes.tf).
      title = route.name
  }, route)]

  ingress_pre = concat(local.ingress_base, [
    for name, route in var.external_ingress : {
      name     = name
      hostname = name
      ip       = route.address
      port     = route.port
      scheme   = "http"
      sso      = route.sso
      public   = route.public
      ui       = true
      owner    = null
      group    = "other"
      desc     = ""
      title    = name
    }
  ])

  # Routes per guest — from the assembled list, so pools/VMs count too.
  ingress_owner_route_count = {
    for owner, routes in {
      for r in local.ingress_pre : r.owner => r... if r.owner != null
    } : owner => length(routes)
  }

  # A guest serving 2+ routes is a section. Derived, so nothing declares it.
  # The header itself prefers the same friendly agent name the tile titles
  # use (hermes_route_agent_name) over the raw owner key, so a Hermes agent's
  # section reads the same as its tiles instead of the container slug.
  # Public exposure flags and name: ingress-public.tf.
  ingress = [
    for i, r in local.ingress_pre : merge(r, local.ingress_public[i], {
      section = try(local.ingress_owner_route_count[r.owner], 0) > 1 ? try(local.hermes_route_agent_name[r.owner], r.owner) : null
    })
  ]
}

locals {
  # Table rows whose backend is not in var.containers. The assembly above drops
  # them without a trace, which is the normal state of a partial deployment, so
  # they are named here. The check block below reports them on every plan.
  ingress_dropped_routes = sort([
    for name, svc in local.ingress_services : name
    if !contains(keys(var.containers), svc.backend)
  ])
}
