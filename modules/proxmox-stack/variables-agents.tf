variable "agents" {
  description = "Agent owner roster: physical entries remain keyed by container key; logical entries use an owner slug key."
  type = map(object({
    name               = optional(string)
    display            = string
    purpose            = string
    group              = optional(string)
    packs              = optional(list(string), [])
    domains            = optional(list(string), [])
    avatar             = optional(string)
    persona            = optional(string)
    eval               = optional(string)
    capabilities       = optional(any, {})
    owns               = optional(list(string), [])
    router_key_class   = optional(string, "standard")
    trust_tier         = optional(string)
    native_binding_ref = optional(string)
    specializations = optional(list(object({
      name        = string
      description = string
    })))
    secret_paths = optional(list(object({
      zone     = string
      service  = string
      instance = string
      access   = string
      optional = optional(bool)
    })))
    slack = optional(object({
      home_channel     = optional(string)
      requests_channel = optional(string)
      profile_channels = optional(map(string))
    }))
    a2a = optional(object({
      port    = string
      path    = optional(string, "/")
      callers = optional(list(string), [])
      peers   = optional(list(string), [])
    }))
  }))
  default = {}

  validation {
    condition = alltrue(flatten([
      for agent in values(var.agents) : [
        for profile, channel in try(coalesce(agent.slack.profile_channels, {}), {}) :
        can(regex("^[a-z][a-z0-9-]*$", profile)) && can(regex("^C[A-Z0-9]+$", channel))
      ]
    ]))
    error_message = "slack.profile_channels keys must be profile slugs and values Slack channel ids (C followed by uppercase letters or digits)."
  }

  validation {
    condition = alltrue([
      for agent in values(var.agents) :
      agent.a2a == null ? true : startswith(agent.a2a.path, "/")
    ])
    error_message = "Agent A2A paths must start with '/'."
  }

  validation {
    condition = alltrue([
      for agent in values(var.agents) :
      agent.secret_paths == null ? true : try(
        alltrue([
          for path in agent.secret_paths : (
            contains(["ro", "rw", "admin"], path.access) &&
            can(regex("^[a-z0-9][a-z0-9-]*$", path.zone)) &&
            can(regex("^[a-z0-9][a-z0-9-]*$", path.service)) &&
            can(regex("^[a-z0-9][a-z0-9-]*$", path.instance))
          )
        ]),
        false
      )
    ])
    error_message = "Agent secret_paths entries must use lowercase kebab-case zone, service, and instance values, and access must be one of ro, rw, or admin."
  }

  validation {
    condition = alltrue([
      for agent in values(var.agents) :
      agent.group == null ? true : try(contains(
        jsondecode(file("${path.module}/../../deployment.schema.json")).properties.agents.additionalProperties.properties.group.enum,
        agent.group
      ), false)
    ])
    error_message = "Agent group must be assistant, specialist, clerk, or research."
  }

  validation {
    condition = alltrue([
      for agent in values(var.agents) : try(
        alltrue([
          for capability in values(agent.capabilities) : (
            jsonencode(capability) == "true" ||
            jsonencode(capability) == "false" ||
            startswith(jsonencode(capability), "\"")
          )
        ]),
        false
      )
    ])
    error_message = "Agent capabilities values must be strings or booleans."
  }

  validation {
    condition = alltrue([
      for agent_key, agent in var.agents :
      (
        agent.name == null
        ? can(regex("^[a-z][a-z0-9-]*$", agent_key))
        : can(regex("^[a-z]+-[a-z]+$", agent.name))
      )
      &&
      length(agent.display) > 0 &&
      length(agent.purpose) > 0 &&
      contains(
        jsondecode(file("${path.module}/../../deployment.schema.json")).properties.agents.additionalProperties.properties.router_key_class.enum,
        agent.router_key_class
      ) &&
      (
        agent.trust_tier == null ||
        try(contains(["trusted", "untrusted"], agent.trust_tier), false)
      ) &&
      (
        agent.native_binding_ref == null ||
        try(
          length(trimspace(agent.native_binding_ref)) > 0,
          false
        )
      ) &&
      (
        agent.name != null ? true : (
          agent.trust_tier != null &&
          try(contains(["trusted", "untrusted"], agent.trust_tier), false) &&
          try(
            length(trimspace(agent.native_binding_ref)) > 0,
            false
          )
        )
      ) &&
      alltrue([for owned in agent.owns : can(regex("^[a-z][a-z0-9-]*$", owned))]) &&
      (
        agent.specializations == null ? true : try(
          alltrue([
            for specialization in agent.specializations : (
              can(regex("^[a-z][a-z0-9-]*$", specialization.name)) &&
              length(trimspace(specialization.description)) > 0
            )
          ]) &&
          length([for specialization in agent.specializations : specialization.name]) ==
          length(distinct([for specialization in agent.specializations : specialization.name])),
          false
        )
      )
    ])
    error_message = "Physical agents keep a <function>-<persona> name; logical owners omit name and use an owner slug key. Every owner needs a non-empty display and purpose, valid owns slugs, and a valid router_key_class. Logical owners also need an explicit valid trust_tier and a nonblank native_binding_ref. Specialization names must be unique slugs with non-empty descriptions."
  }
}
