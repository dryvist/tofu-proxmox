# Tag-generated Traefik routes, one set per Hermes agent guest.
#
# These rows used to be hand-listed in ingress.tf: a dashboard/webhook/api
# triplet for hermes-agent plus a separate hand-added row for hermes-donna.
# The set is derived from tag-selected containers and physical roster entries,
# so adding an agent to desired state publishes its whole route set with no edit.
#
# Split into its own file so ingress.tf stays under the shared _file-size
# workflow's 12 KB gate — same reason locals-hermes-ui.tf was split out. Locals
# merge across files in a module, so this is a pure relocation of the mechanism.

locals {
  # Hostname overrides, keyed by container. An agent's routes default to its
  # container key, but hermes-agent's dashboard is long-published at
  # `hermes`, and that hostname is LOAD-BEARING: the Hermes dashboard rebuilds
  # its OIDC redirect_uri from the statically configured public_url rather than
  # from the request Host, so renaming the route silently breaks login (proved
  # in the #742 revert). New agents need no entry.
  hermes_route_hostnames = {
    "hermes-agent" = "hermes"
  }

  # Generated routes left out because the agent does not run that surface.
  hermes_routes_unused = ["hermes-private-api"]

  # Agent display name for the board. coalesce, not a try chain: an unset
  # optional attribute is null, which try returns rather than falling through.
  hermes_route_agent_name = {
    for k, _ in local.hermes_agent_route_container_ids :
    k => coalesce(try(var.containers[k].summary, ""), k)
  }

  # Per-route descriptions. Without these every route on an agent guest
  # inherits that guest's single `summary`, so the route tiles read identically
  # on the boards. The agent name comes from the summary; only the role differs.
  hermes_route_roles = {
    ""          = "agent dashboard"
    "-webhooks" = "webhook receiver"
    "-api"      = "job submission API"
  }

  # Board TILE TITLES. Separate from hermes_route_roles above: `desc` is a
  # one-line subtitle already scoped to one guest's summary, but the route
  # NAME (the board tile's title today) is a raw slug — "hermes-donna-webui",
  # "hermes-agent-studio" — indistinguishable at a glance from every other
  # agent's tiles. Every generated route gets an explicit title instead of
  # falling through to its name.
  hermes_route_title_surfaces = {
    ""          = "(dashboard)"
    "-webhooks" = "(webhooks)"
    "-api"      = "(job API)"
  }

  # The opt-in lives on the existing physical-agent roster entry, keyed by its
  # container key. Tagged or rostered agents without an entry default off.
  hermes_route_webapp_enabled = {
    for k, _ in local.hermes_agent_route_container_ids :
    k => try(var.agents[k].webapp_enabled, false)
  }

  hermes_webapp_container_ids = {
    for k, container_id in local.hermes_agent_route_container_ids : k => container_id
    if local.hermes_route_webapp_enabled[k]
  }

  # Per-agent route set. Every generated name is a SINGLE label: the wildcard
  # certificate covers one level below the ingress subdomain, so a dot in a
  # route name would put the host outside it.
  #
  # Browser surfaces take the default SSO gate (sso omitted => true). The
  # webhook receiver and the job API opt out: their callers are machines that
  # authenticate natively (HMAC signature / bearer token) and cannot complete a
  # browser login.
  hermes_agent_routes = { for name, route in merge([
    for k, _ in local.hermes_agent_route_container_ids : {
      # The host root stays on the dashboard unless the roster opts this agent
      # into Hermes Webapp. Webapp handles OIDC itself; mobile cannot pass
      # through a forward-auth gate. One object with per-attribute conditionals
      # keeps port a number and sso a bool; ingress already defaults sso to true.
      (k) = {
        hostname = try(local.hermes_route_hostnames[k], k)
        backend  = k
        port     = local.hermes_route_webapp_enabled[k] ? local.pipeline_constants.service_ports.hermes_webapp : local.pipeline_constants.service_ports.hermes_dashboard
        sso      = !local.hermes_route_webapp_enabled[k]
        desc     = "${local.hermes_route_agent_name[k]} — ${local.hermes_route_roles[""]}"
        title    = "Hermes · ${local.hermes_route_agent_name[k]} ${local.hermes_route_webapp_enabled[k] ? "(Webapp)" : local.hermes_route_title_surfaces[""]}"
      }
      # Webhook receiver — keeps its established path on the dashboard's host.
      "${k}-webhooks" = {
        hostname    = try(local.hermes_route_hostnames[k], k)
        path_prefix = "/webhooks/"
        priority    = 100
        backend     = k
        port        = local.pipeline_constants.service_ports.hermes_webhook
        desc        = "${local.hermes_route_agent_name[k]} — ${local.hermes_route_roles["-webhooks"]}"
        title       = "Hermes · ${local.hermes_route_agent_name[k]} ${local.hermes_route_title_surfaces["-webhooks"]}"
        sso         = false # HMAC-signed webhooks
      }
      # Job-submission API (`hermes gateway` api_server platform).
      "${k}-api" = {
        hostname = "${try(local.hermes_route_hostnames[k], k)}-api"
        backend  = k
        port     = local.pipeline_constants.service_ports.hermes_api
        desc     = "${local.hermes_route_agent_name[k]} — ${local.hermes_route_roles["-api"]}"
        title    = "Hermes · ${local.hermes_route_agent_name[k]} ${local.hermes_route_title_surfaces["-api"]}"
        sso      = false # bearer-authenticated job API
      }
    }
  ]...) : name => route if !contains(local.hermes_routes_unused, name) }

  # Every Hermes agent's OpenAI-compatible endpoint, published to the Ansible
  # inventory. This is what lets ONE Open WebUI be the single pane over every
  # agent: the consuming role creates one connection per entry, and each agent
  # then appears as its own selectable model. Adding an agent to the desired
  # state wires it up with no edit here and no second login — which is the whole
  # point, since the agents' own dashboards are machine-level and have no fleet
  # view.
  #
  # The /v1 suffix is part of the contract, not decoration: Open WebUI's
  # connection test passes without it and then lists no models at all, which is
  # the most common way this integration looks configured but is not.
  #
  # Only the address is published. Each agent's API_SERVER_KEY is read from the
  # secret store by the consuming role; no credential belongs in this artifact.
  hermes_agents_inventory = {
    for k, _ in local.hermes_agent_route_container_ids : k => {
      api_url        = "http://${local.container_address[k]}:${local.pipeline_constants.service_ports.hermes_api}/v1"
      model_name     = k
      webapp_enabled = local.hermes_route_webapp_enabled[k]
    }
  }
}
