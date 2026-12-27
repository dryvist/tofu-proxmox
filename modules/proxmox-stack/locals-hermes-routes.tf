# Tag-generated Traefik routes, one per Hermes agent guest, derived from
# tag-selected containers and physical roster entries. The job API and webhook
# ports have no route: internal callers reach the guest directly.
#
# Split from ingress.tf to stay under the shared _file-size workflow's 12 KB gate.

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

  # Agent display name for the board. coalesce, not a try chain: an unset
  # optional attribute is null, which try returns rather than falling through.
  hermes_route_agent_name = {
    for k, _ in local.hermes_agent_route_container_ids :
    k => coalesce(try(var.containers[k].summary, ""), k)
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

  # Every route name is a SINGLE label: the wildcard certificate covers one
  # level below the ingress subdomain, so a dot would put the host outside it.
  #
  # The host root stays on the dashboard unless the roster opts this agent into
  # Hermes Webapp. Webapp handles OIDC itself; mobile cannot pass through a
  # forward-auth gate. One object with per-attribute conditionals keeps port a
  # number and sso a bool.
  hermes_agent_routes = {
    for k, _ in local.hermes_agent_route_container_ids : k => {
      hostname = try(local.hermes_route_hostnames[k], k)
      backend  = k
      port     = local.hermes_route_webapp_enabled[k] ? local.pipeline_constants.service_ports.hermes_webapp : local.pipeline_constants.service_ports.hermes_dashboard
      sso      = !local.hermes_route_webapp_enabled[k]
      desc     = "${local.hermes_route_agent_name[k]} — agent dashboard"
      title    = "Hermes · ${local.hermes_route_agent_name[k]} ${local.hermes_route_webapp_enabled[k] ? "(Webapp)" : "(dashboard)"}"
    }
  }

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
