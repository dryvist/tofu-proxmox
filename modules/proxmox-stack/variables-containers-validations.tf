# Container variables: LXC container validations

variable "containers" {
  validation {
    condition = alltrue([
      for k, v in var.containers : v.tier == null || contains(["logging", "media", "ai", "infrastructure", "platform"], v.tier)
    ])
    error_message = "A guest tier must be one of logging, media, ai, infrastructure or platform."
  }

  validation {
    condition = alltrue([
      for k, v in var.containers : v.vm_id >= 100 && v.vm_id <= 999999999
    ])
    error_message = "Container IDs must be between 100 and 999999999."
  }

  validation {
    condition = alltrue([
      for k, v in var.containers : v.cpu_cores >= 1 && v.cpu_cores <= 32
    ])
    error_message = "Container CPU cores must be between 1 and 32."
  }

  validation {
    condition = alltrue([
      for k, v in var.containers : v.memory_dedicated >= 64 && v.memory_dedicated <= 65536
    ])
    error_message = "Container memory must be between 64 MB and 64 GB."
  }

  validation {
    condition = alltrue([
      for k, v in var.containers : v.memory_dedicated >= 4096
      if contains(coalesce(try(v.tags, null), []), "llm-router")
    ])
    error_message = "Containers tagged 'llm-router' require at least 4096 MB of dedicated memory."
  }

  # A static guest must actually declare its address. dhcp = false with no
  # ipv4_address falls through to the vm_id-derived cidrhost() branch, which
  # silently produces a wrong (or out-of-range) address for any guest carrying
  # a positional 6-digit VMID. The inverse of the old rule here demanded a
  # hand-picked octet from every LEASED guest — exactly backwards: leases need
  # no declaration, static addresses do.
  validation {
    condition = alltrue([
      for k, v in var.containers :
      try(v.ip_config.ipv4_address, null) != null || v.vm_id <= 254
      if !try(v.dhcp, false)
    ])
    error_message = "A static container (dhcp = false) with a positional VMID above 254 must pin ip_config.ipv4_address — the vm_id-derived fallback cannot express it. Static addressing is reserved for network/critical guests; everything else should take dhcp = true and a pool lease."
  }

  # An AI runner/agent guest runs a coding agent in permission-skipping mode, so
  # the container firewall is the ONLY safety control. Its egress profile is
  # selected by tag; the firewall module's per-profile maps are built by filtering
  # on that tag, so a MISSING or MISSPELLED profile tag silently matches no map
  # and the guest comes up with no firewall options or rules. That failure mode
  # is invisible in a plan diff, so this is a hard error: every ai-runner-tagged
  # guest must carry exactly one known profile tag.
  validation {
    condition = alltrue([
      for k, v in var.containers : length(setintersection(
        toset(coalesce(try(v.tags, null), [])),
        toset(["ai-github", "ai-terrakube", "ai-full-net", "ai-proxied"]),
      )) == 1
      if contains(coalesce(try(v.tags, null), []), "ai-runner")
    ])
    error_message = "Every container tagged 'ai-runner' must carry exactly one egress-profile tag from: ai-github, ai-terrakube, ai-full-net, ai-proxied. A missing or misspelled profile tag would leave the agent guest with NO firewall; two would attach conflicting rule sets."
  }

  # Hermes-specific tags rely on hermes-agent to select shared firewall resources.
  validation {
    condition = alltrue([
      for k, v in var.containers :
      contains(coalesce(try(v.tags, null), []), "hermes-agent")
      if length(setintersection(
        toset(coalesce(try(v.tags, null), [])),
        toset(["hermes-donna", "hermes-pepper", "hermes-isolated"]),
      )) > 0
    ])
    error_message = "Every container tagged 'hermes-donna', 'hermes-pepper' or 'hermes-isolated' must also carry the 'hermes-agent' tag to select its firewall resources."
  }

  # App-dependency tags on the agent guests. Unlike the two checks above these do
  # not gate a firewall map — they record what the guest's converge installs or
  # calls, including services that live outside the container, and are the
  # inventory answer to "which guests have Chromium" / "which break if the
  # extraction service is down". Enforced for the same reason as the firewall
  # tags: an agent guest missing 'chromium' is not a plan diff anyone would
  # notice, and the symptom (an agent reporting pages it never read) surfaces far
  # downstream. Pepper and isolated guests are the exception: their converge
  # installs no browser and calls neither service, so they carry none.
  validation {
    condition = alltrue([
      for k, v in var.containers : length(
        length(setintersection(toset(coalesce(try(v.tags, null), [])), toset(["hermes-pepper", "hermes-isolated"]))) > 0
        ? setintersection(toset(["chromium", "hindsight-client", "firecrawl-client"]), toset(coalesce(try(v.tags, null), [])))
        : setsubtract(toset(["chromium", "hindsight-client", "firecrawl-client"]), toset(coalesce(try(v.tags, null), [])))
      ) == 0
      if contains(coalesce(try(v.tags, null), []), "hermes-agent")
    ])
    error_message = "Every container tagged 'hermes-agent' must also carry 'chromium', 'hindsight-client' and 'firecrawl-client'; one tagged 'hermes-pepper' or 'hermes-isolated' must carry none of them. These name the app dependencies the agent converge installs or calls — the browser on the guest, and the memory and extraction services off it. Note the -client suffixes are load-bearing: a bare 'hindsight' or 'firecrawl' tag would put the agent guest into that SERVICE's firewall map and treat it as a server instance."
  }

  # Proxmox stores startup order as a positive integer; 0 and fractions are
  # silently coerced, which would reorder a guest without saying so.
  validation {
    condition = alltrue([
      for name, c in var.containers :
      c.startup_order == null || (c.startup_order >= 1 && floor(c.startup_order) == c.startup_order)
    ])
    error_message = "containers.<name>.startup_order must be a positive whole number (lower starts first), or unset to keep the VMID-derived order."
  }

  validation {
    condition = !anytrue([
      for c in values(var.containers) : try(contains(c.tags, "agentgateway"), false)
      ]) || alltrue([
      for k in ["agentgateway", "agentgateway-2"] :
      try(contains(var.containers[k].tags, "agentgateway"), false)
    ])
    error_message = "Tagged ingress requires both selected keys tagged 'agentgateway'."
  }
}