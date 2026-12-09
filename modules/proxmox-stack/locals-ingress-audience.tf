# Board presentation for ingress routes.
#
#   ui      = sso by default — a source row sets it explicitly when the two
#             differ.
#   section = derived: a guest serving 2+ routes is a section (backends.tf).
#   desc    = the guest's `summary` in deployment.json; the map below covers
#             pool/apex routes that have no guest.
#
# Same shape as locals-ingress-groups.tf: inherit from the guest, list only
# what cannot. Replaces a 55-entry description table, an 18-entry deny-list
# and a 12-entry section map.
locals {
  # Routes with no owning guest to inherit a summary from: load-balanced pools,
  # the apex, and the VM-backed routes (a VM is not in var.containers).
  ingress_pool_descriptions = {
    traefik         = "Traefik ingress reverse-proxy dashboard"
    authelia        = "Authentication and single sign-on portal"
    agentgateway    = "MCP fabric admin UI"
    hindsight       = "Agent long-term memory API"
    "hindsight-cp"  = "Agent memory control plane"
    llm             = "OpenAI-compatible model router"
    "llm-ui"        = "LiteLLM router admin UI"
    "llm-ui-legacy" = "LiteLLM router admin UI (legacy /ui path)"
    mcp             = "MCP tool proxy"
    openbao         = "Secrets management"
    otel            = "OTLP trace ingest"
    proxmox         = "Hypervisor cluster UI"
    pbs             = "Proxmox Backup Server appliance"
    healthchecks    = "Healthchecks cron/deadman monitoring"
    immich          = "Immich photo and video backup"
    zot             = "Zot OCI container registry"
    autobrr         = "Autobrr download automation"
    "idrac-kvm"     = "iDRAC HTML5 remote KVM viewer"
    zammad          = "Incident and ticket tracking"
    gatus           = "Gatus catalog synthetics (front-door + OIDC client checks)"
    "uptime-kuma"   = "Uptime Kuma keystone status page"

    # Splunk VM.
    splunk        = "Log search and analytics"
    "splunk-mgmt" = "Splunk management REST API"
    "splunk-hec"  = "Splunk HTTP event collector"

    # iac-platform VM.
    terrakube            = "OpenTofu run platform"
    "terrakube-api"      = "Terrakube API"
    "terrakube-registry" = "Terrakube module registry"
    "terrakube-dex"      = "Terrakube OIDC provider"
    semaphore            = "Ansible run platform"
  }
}
