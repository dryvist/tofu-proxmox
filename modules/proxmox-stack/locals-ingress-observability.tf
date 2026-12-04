# Traefik ingress rows for the observability/status/static cluster — vmauth
# quota route, the VM metrics store, SmokePing, HAProxy stats, and the static
# file host.
#
# Split out of ingress.tf so the route TABLE stays under the shared _file-size
# workflow's 12 KB error threshold (same locals-split treatment as
# locals-ingress-ai-routes.tf and locals-hermes-routes.tf). Merged into
# local.ingress_services in ingress.tf; locals merge across files in the module,
# so this is a pure relocation of the rows.
locals {
  ingress_observability_services = {
    # Grafana metrics UI (observability guest). Browser-only, default gate.
    grafana = { backend = "grafana", port = local.pipeline_constants.service_ports.grafana_web }
    # Read-only quota route on the same guest, on its own hostname and limited to
    # the instant-query path. vmauth checks a bearer token on every request and
    # allows one fixed query, so an SSO redirect would only break the client.
    vmauth = { path_prefix = "/api/v1/query", backend = "grafana", port = local.pipeline_constants.service_ports.vmauth, sso = false }
    # The metrics store on the same guest. Agent metric exporters had no
    # fronted name to send to and reached the guest record directly on its
    # port, which is the one addressing form the estate does not use.
    #
    # Its OTLP ingest paths are exempted from the Authelia forwardAuth
    # middleware on the Ansible side (a resource regex in
    # ansible-proxmox-apps), exactly as phoenix is: exporters
    # are machine clients and cannot complete a browser login, so without
    # the exemption every push is redirected to the portal and dropped while
    # the pipeline still reports healthy. This stays ONE sso-gated row and
    # never a second sso = false row — the query and admin surfaces carry no
    # authentication of their own, so the gate is all that covers them.
    vm              = { backend = "grafana", port = local.pipeline_constants.service_ports.victoriametrics }
    smokeping       = { backend = "smokeping", port = local.pipeline_constants.service_ports.smokeping_web }
    "haproxy-stats" = { backend = "haproxy", port = local.pipeline_constants.service_ports.haproxy_stats }
    # Static file host. Browser-only, so it takes the default gate (sso omitted
    # -> true) rather than opting out the way the machine/API rows above do.
    "docs-static" = { backend = "docs-static", port = local.pipeline_constants.service_ports.docs_static_web }
  }
}
