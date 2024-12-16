variable "env" {
  description = "The name of the environment (e.g., 'dev', 'staging', 'prod')."
  type        = string
}

variable "twingate_network" {
  description = "The Twingate network where to deploy connectors"
  type        = string
  default     = "matrixdatascientest"
}

variable "twingate_remote_network" {
  description = "The Twingate remote network where to deploy connectors"
  type        = string
  default     = "aws-eks"
}

variable "twingate_api_token" {
  description = "The Twingate api token secret name - aws secrets manager"
  type        = string
  default     = "twingate/token"
}
