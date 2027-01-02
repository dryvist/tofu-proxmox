variable "ai_orchestration_ingress_src" {
  description = "Comma-separated ingress proxy addresses allowed to reach the Hatchet engine health listener and both LangGraph ports. Derived from the ingress inventory."
  type        = string
  default     = ""
}
