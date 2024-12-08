variable "env" {
  description = "The name of the environment (e.g., 'dev', 'staging', 'prod')."
  type        = string
}

# --- Password ---
variable "password_length" {
  description = "The length of the password to be generated for the secret."
  type        = number
  default     = 20
}

# --- Secret ---
variable "description" {
  description = "A description of the secret to help identify its purpose in AWS Secrets Manager."
  type        = string
}

variable "name" {
  description = "The name of the new secret to be created in AWS Secrets Manager."
  type        = string
}

variable "recovery_window_in_days" {
  description = "Number of days that AWS Secrets Manager waits before it can delete the secret. This value can be `0` to force deletion without recovery or range from `7` to `30` days."
  type        = number
  default     = 0
}

# --- Rotation ---

variable "needrotation" {
  description = "Indicates whether the secret requires automatic rotation."
  type        = bool
  default     = false
}

variable "rotation_interval" {
  description = "The rotation interval, in days, for the secret. This defines how often the secret is rotated."
  type        = number
  default     = 7
}

variable "lambda_zip_file" {
  description = "The file path to the ZIP file containing the Lambda function used for secret rotation."
  type        = string
}

variable "lambda_handler" {
  description = "The handler function in the Lambda function ZIP file that will be executed for secret rotation (e.g., 'rotate.lambda_handler')."
  type        = string
}

variable "lambda_runtime" {
  description = "The runtime environment for the Lambda function (e.g., 'python3.11')."
  type        = string
}

