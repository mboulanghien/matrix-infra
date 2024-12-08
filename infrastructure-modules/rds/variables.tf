variable "env" {
  description = "The name of the environment (e.g., 'dev', 'staging', 'prod')."
  type        = string
}

# --- Cluster --- #
variable "create_replica" {
  description = "Specifies whether to create a read replica for the database. Defaults to true."
  type        = bool
  default     = true
}

variable "vpc_id" {
  description = "The ID of the VPC where the resources will be deployed."
  type        = string
  default     = ""
}

variable "db_name" {
  description = "The name of the database to be created."
  type        = string
  default     = "rds-db"
}

variable "master_username" {
  description = "The master username for the database."
  type        = string
  default     = "postgres"
}

variable "instance_class" {
  description = "The instance class for the database."
  type        = string
  default     = "db.t4g.small"
}

variable "deletion_protection" {
  description = "Indicates whether deletion protection is enabled for the database."
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "The number of days to retain backups for the database."
  type        = number
  default     = 7
}

# --- DB Subnet Group --- #
variable "subnet_group_name" {
  description = "The name of the database subnet group."
  type        = string
  default     = "rds-subnet-group"
}

variable "db_subnet_ids" {
  description = "A list of subnet IDs to be included in the database subnet group."
  type        = list(string)
  default     = []
}

variable "password_length" {
  description = "The length of the generated password for the database master user."
  type        = number
  default     = 20
}

# --- Bootstrap DB --- #
variable "lambda_zip_file" {
  description = "The file path to the Lambda function ZIP file used for bootstrapping the database."
  type        = string
}

variable "lambda_handler" {
  description = "The handler function for the Lambda function."
  type        = string
}

variable "lambda_runtime" {
  description = "The runtime environment for the Lambda function."
  type        = string
}
