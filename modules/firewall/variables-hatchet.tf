variable "hatchet_health_ingress_src" {
  description = "Comma-separated ingress proxy addresses allowed to reach the Hatchet engine health listener and the LangGraph API and chat ports. Derived from the ingress inventory."
  type        = string
  default     = ""
}
