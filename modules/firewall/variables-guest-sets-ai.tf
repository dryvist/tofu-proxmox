# AI/agent guest-set inputs for the firewall module, split out of
# variables-guest-sets.tf to keep that file under the shared _file-size 12 KB
# error threshold.

variable "hindsight_container_ids" {
  description = "Map of Hindsight agent-memory container names to their IDs (hindsight tag). Stateless API replicas — inbound 8888/9999 from internal; egress outbound-internal + HTTPS."
  type        = map(number)
  default     = {}
}

variable "mcp_gateway_container_ids" {
  description = "Map of MCP gateway container names to their IDs (mcp-gateway tag). Single HTTP/SSE endpoint (IBM mcp-context-forge) — inbound mcp_gateway_web (4444) from internal; egress needs outbound_https for pip install and upstream MCP server API calls."
  type        = map(number)
  default     = {}
}

variable "homarr_container_ids" {
  description = "Map of Homarr container names to their IDs (homarr tag). Dashboard — inbound homarr_web (7575) from internal; egress internal plus HTTPS/HTTP, because the app is installed by a borrowed community-scripts installer that resolves its release from GitHub at converge time."
  type        = map(number)
  default     = {}
}

variable "agentgateway_container_ids" {
  description = "Map of agentgateway MCP/LLM/A2A proxy LXC names to IDs (tag-driven: agentgateway). AI-first data plane — inbound proxy (8080) from internal, admin UI (15000) from the ingress, metrics (15020) from the ingress and the scraper; outbound internal (local LLM fabric) + HTTPS (external MCP servers, upstream LLM APIs)."
  type        = map(number)
  default     = {}
}

variable "ai_github_container_ids" {
  description = "Map of AI runner LXC names to IDs (tag-driven: ai-github). Headless coding-agent guest in the tightest AI-plane egress profile — inbound SSH/ICMP from internal (Ansible converge); egress to internal DNS/NTP/OpenBao/syslog only + outbound HTTPS (github.com + Anthropic/OpenAI, CDN-fronted). No blanket internal reach."
  type        = map(number)
  default     = {}
}

variable "ai_terrakube_container_ids" {
  description = "Map of AI runner LXC names to IDs (tag-driven: ai-terrakube). Headless OpenTofu runner for the private Terrakube backend — inbound SSH/ICMP from internal (Ansible converge); egress to internal DNS/NTP/OpenBao + Terrakube API/registry + RustFS S3 only. No WAN, no blanket internal reach."
  type        = map(number)
  default     = {}
}

variable "ai_full_net_container_ids" {
  description = "Map of AI runner LXC names to IDs (tag-driven: ai-full-net). Headless coding-agent guest needing general web access — inbound SSH/ICMP from internal (Ansible converge); egress to internal DNS/NTP/OpenBao only + outbound HTTPS (TCP 443) to any. Still tight on internal reach (no blanket RFC1918 egress)."
  type        = map(number)
  default     = {}
}

variable "ai_proxied_container_ids" {
  description = "Map of AI agent-pool LXC names to IDs (tag-driven: ai-proxied). Long-lived pooled agent guest — inbound SSH/ICMP from internal (Ansible converge); egress to internal DNS/NTP/OpenBao/syslog, the Squid forward proxy, and the Cribl AI log-ingest frontends only. NO direct WAN: every outbound web request goes through Squid, where the domain allowlist is enforced."
  type        = map(number)
  default     = {}
}

variable "agent_containers" {
  description = "Roster agents keyed by agent name, with the guest VM ID and owned system slugs."
  type = map(object({
    vm_id = number
    owns  = list(string)
  }))
  default = {}
}

variable "agent_system_ports" {
  description = "Agent-owned system ports keyed by system slug, resolved from the Proxmox stack port constants."
  type        = map(list(number))
  default     = {}
}

variable "agent_system_hosts" {
  description = "Agent-owned system host addresses keyed by system slug, derived from Proxmox guest addresses."
  type        = map(list(string))
  default     = {}
}

variable "agent_ingress_vip" {
  description = "Derived ingress VIP used as the only direct HTTPS destination for roster agents."
  type        = string
  default     = ""
}

variable "hermes_webapp_ingress_src" {
  description = "Comma-separated Traefik ingress host addresses allowed to reach Hermes Webapp on agent guests and the admin and stats ports of agentgateway."
  type        = string
  default     = ""
}

variable "hermes_webapp_container_ids" {
  description = "Enabled Hermes Webapp agent guests keyed by container name."
  type        = map(number)
  default     = {}
}

variable "squid_proxy_container_ids" {
  description = "Map of Squid forward-proxy LXC names to IDs (tag-driven: squid). The agent plane's audited egress chokepoint — inbound proxy port from the ai VLAN only, plus outbound 80/443 to any (narrowed by the in-guest domain allowlist)."
  type        = map(number)
  default     = {}
}
