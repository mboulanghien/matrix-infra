variable "actions" {
  description = "Authorized actions in policy"
  type        = list(string)
  default     = []
}

variable "resources" {
  description = "Targeted resources by policy"
  type        = list(string)
  default     = []
}

variable "effect" {
  description = "Effect"
  type        = string
}

