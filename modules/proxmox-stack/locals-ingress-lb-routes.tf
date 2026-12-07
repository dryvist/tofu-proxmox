# Load-balanced ingress ROUTES, split from locals-ingress-backends.tf so that
# file stays under the shared _file-size 12 KB error threshold. Locals merge
# across files in the module, so this is a pure relocation — the list is
# concatenated into local.ingress_pre exactly as before, the same treatment
# local.iac_platform_routes and local.firecrawl_routes already get.
#
# Routes only. The backend ADDRESS pools these reference live in
# locals-ingress-pools.tf.

locals {
  # Shared by the primary pool and its failover_fallback below, so the two
  # never drift apart.
  openbao_health_check_interval = "30s"
  openbao_health_check_timeout  = "20s"

  ingress_lb_routes = concat(
    # OpenBao HA: one openbao.<domain> route load-balancing the Raft peers.
    # backends (plural) -> multi-server loadBalancer; health_check drops a down
    # node. Omitted if no peer exists.
    #
    # health_check_path is /v1/sys/health WITHOUT ?standbyok — only the active
    # peer returns 200; standbys return 429 and Traefik evicts them, routing
    # every request straight to the active node. Deliberate: writes must hit the
    # Raft leader anyway, and pooling standbys amplifies a real forward-to-leader
    # failure. The `traefik` role renders this path for the route's health check
    # (default "/").
    length(local.openbao_backends) > 0 ? [
      {
        name     = "openbao"
        backends = local.openbao_backends
        port     = local.pipeline_constants.service_ports.openbao_api
        # No sticky: active-only health checks leave exactly one healthy backend,
        # so a cookie adds nothing — and one minted before a fence/election pins
        # the client to an evicted backend.
        sticky            = false
        health_check      = true
        health_check_path = "/v1/sys/health"
        # The pool has one eligible member at any moment, so a single probe
        # that exceeds the estate default empties it. Probe less often and
        # allow a slow answer; the timeout stays below the interval.
        health_check_interval = local.openbao_health_check_interval
        health_check_timeout  = local.openbao_health_check_timeout
        sso                   = false # token/AppRole/JWT API clients (CLI, Terrakube, roles)
        ui                    = true
        public                = false
        # A nested standby-eligible pool a `failover` service can route to
        # only when the primary pool above has no healthy server — never
        # published as its own route (would leak into ingress/dashboard
        # consumers as a tile with no Host rule).
        failover_fallback = {
          backends              = local.openbao_backends
          health_check_path     = "/v1/sys/health?standbyok=true&perfstandbyok=true"
          health_check_interval = local.openbao_health_check_interval
          health_check_timeout  = local.openbao_health_check_timeout
        }
      }
    ] : [],
    # LiteLLM router pool: llm.<domain> is the OpenAI-compatible API;
    # llm-ui.<domain> is the admin UI on its own hostname, so its browser
    # calls to the API land on the same origin. root_redirect sends the UI
    # host's bare root to its own /ui/ path (rendered as a redirectRegex
    # middleware scoped to that one router in the traefik role).
    # health_check_path reads the router readiness endpoint: it fails when the
    # database is unreachable and makes no model call. strategy = "hrw"
    # (Rendezvous hashing, Traefik's non-cookie sticky-by-source-IP option)
    # pins a caller to one router without a cookie, which a machine-API client
    # never carries.
    length(local.llm_router_backends) > 0 ? [
      {
        name              = "llm-ui"
        backends          = local.llm_router_backends
        port              = local.pipeline_constants.service_ports.llm_router_api
        root_redirect     = "/ui/"
        strategy          = "hrw"
        health_check      = true
        health_check_path = local.llm_router_probe_paths.readiness
        sso               = true # browser admin UI — gated
      }
    ] : [],
    # llm.<domain>/ui: the pre-existing admin UI path on the API hostname,
    # kept gated so that path never falls through to the ungated API row
    # below. Same pattern as nautobot/nautobot-api/nautobot-graphql — priority
    # wins the match ahead of the catch-all "llm" row. dashboard = false: this
    # is a compat path for the same UI llm-ui already tiles, not a second
    # tile.
    length(local.llm_router_backends) > 0 ? [
      {
        name              = "llm-ui-legacy"
        hostname          = "llm"
        backends          = local.llm_router_backends
        port              = local.pipeline_constants.service_ports.llm_router_api
        path_prefix       = "/ui"
        priority          = 100 # must win the match before the catch-all "llm" row
        health_check      = true
        health_check_path = local.llm_router_probe_paths.readiness
        sso               = true # browser admin UI — gated
        dashboard         = false
      }
    ] : [],
    # A SEPARATE conditional, not a second element of the one above. The two
    # rows carry different attribute sets (this one takes the default hostname
    # and has no path_prefix/priority), and a tuple holding two differently
    # shaped objects has no common element type to convert to — the conditional
    # then fails to type-check against the empty branch. One row per
    # conditional keeps each pair trivially unifiable, which is why every other
    # block in this file is shaped this way. Adding null placeholders here
    # would type-check but is worse: an explicit null is not an unset optional,
    # so `try()` returns it instead of falling through to the default.
    length(local.llm_router_backends) > 0 ? [
      {
        name              = "llm"
        backends          = local.llm_router_backends
        port              = local.pipeline_constants.service_ports.llm_router_api
        strategy          = "hrw"
        local_first       = true
        backend_nodes     = local.llm_router_backend_nodes
        health_check      = true
        health_check_path = local.llm_router_probe_paths.readiness
        sso               = false # OpenAI-compatible API clients
        # The router bounds every request itself (its per-attempt timeout and
        # fallback ladder); a non-streaming completion sends no byte until the
        # whole answer exists. The ingress therefore applies no first-header
        # limit to this route - "0s" is Traefik's "none" - so its own default
        # cannot cut a request the router is still serving.
        response_header_timeout = "0s"
      }
    ] : [],
    local.agentgateway_ingress_routes,
    local.firecrawl_routes,
    local.next_ai_drawio_ingress_routes,
    # Docker AI's dashboard/API route replaces the legacy single Hatchet route
    # only when at least one docker-ai guest exists. The engine is a separate
    # machine gRPC route and probes its HTTP health listener on 8733.
    length(local.docker_ai_backends) > 0 ? [
      {
        name              = "hatchet"
        backends          = local.docker_ai_backends
        port              = local.pipeline_constants.service_ports.hatchet_web
        sso               = true
        health_check      = true
        health_check_path = "/api/ready"
      }
    ] : [],
    length(local.docker_ai_backends) > 0 ? [
      {
        name                = "hatchet-engine"
        backends            = local.docker_ai_backends
        port                = local.pipeline_constants.service_ports.hatchet_grpc
        scheme              = "h2c"
        sso                 = false
        health_check        = true
        health_check_path   = "/ready"
        health_check_scheme = "http"
        health_check_port   = local.pipeline_constants.service_ports.hatchet_health
      }
    ] : [],
    # Hindsight agent memory: one hindsight.<domain> route load-balancing the
    # stateless API replicas. No sticky — every replica serves every bank from
    # the same Postgres. /health is the upstream readiness endpoint.
    length(local.hindsight_backends) > 0 ? [
      {
        name              = "hindsight"
        backends          = local.hindsight_backends
        port              = local.pipeline_constants.memory_ports.hindsight_api
        health_check      = true
        health_check_path = "/health"
        sso               = false # agent/machine memory API
        # A synchronous retain answers only after fact extraction finishes,
        # which outlasts the ingress default first-header limit. The service
        # caps a retain at 720s, so this route allows 780s for the first
        # response header. Only this route; every other route keeps the default.
        response_header_timeout = "780s"
      }
    ] : [],
    length(local.hindsight_backends) > 0 ? [
      {
        # Control Plane admin UI (access-key gated in the app). A SEPARATE
        # conditional from the API row: the rows carry different attribute
        # sets, so they cannot share one tuple.
        name              = "hindsight-cp"
        backends          = local.hindsight_backends
        port              = local.pipeline_constants.memory_ports.hindsight_cp
        health_check      = false
        health_check_path = "/"
        sso               = true # browser admin UI — gated
      }
    ] : [],
    # Zammad HA: one zammad.<domain> route load-balancing the application nodes.
    # sticky keeps a browser UI session pinned to one node.
    length(local.zammad_backends) > 0 ? [
      {
        name         = "zammad"
        backends     = local.zammad_backends
        port         = local.pipeline_constants.service_ports.zammad_web
        sticky       = true
        health_check = true
        sso          = true # browser UI — gated
      }
    ] : [],
    # Cribl Stream OTLP trace-span ingest: one otel.<domain> route load-balancing
    # the cribl+stream LXCs' in_otel OTLP/HTTP listener. Backend is plain HTTP
    # (default scheme) — Traefik terminates TLS at websecure and forwards http.
    # Health is probed on the Cribl Stream API port (health_check_port), which
    # serves GET /api/v1/health, so a down node is evicted rather than left in
    # the pool to drop spans.
    length(local.cribl_stream_backends) > 0 ? [
      {
        name              = "otel"
        backends          = local.cribl_stream_backends
        port              = local.pipeline_constants.service_ports.otel_traces_http
        health_check      = true
        health_check_path = "/api/v1/health"
        health_check_port = local.pipeline_constants.service_ports.cribl_stream_api
        sso               = false # OTLP trace-span producers (Claude Code, machines)
      }
    ] : [],
    # Cribl Stream Prometheus remote_write ingest: one remote-write.<domain> route
    # load-balancing the same cribl+stream LXCs' in_prometheus_rw listener. Health
    # is probed on the Cribl Stream API port, as for the otel route above.
    length(local.cribl_stream_backends) > 0 ? [
      {
        name              = "remote-write"
        backends          = local.cribl_stream_backends
        port              = local.pipeline_constants.service_ports.cribl_prometheus_rw
        health_check      = true
        health_check_path = "/api/v1/health"
        health_check_port = local.pipeline_constants.service_ports.cribl_stream_api
        sso               = false # machine clients (Prometheus remote_write)
      }
    ] : [],
  )
}
