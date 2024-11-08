variable "env" {
  description = "Environment name"
  type        = string
}

# --- Password ---
variable "password_length" {
  description = "Password length"
  type        = number
  default     = 20
}

# --- Secret ---
variable "description" {
  description = "Description of the new secret."
  type        = string
}

variable "name" {
  description = "Name of the new secret."
  type        = string
}

variable "recovery_window_in_days" {
  description = "Number of days that AWS Secrets Manager waits before it can delete the secret. This value can be `0` to force deletion without recovery or range from `7` to `30` days."
  type        = number
  default     = 0
}

# --- Rotation ---

variable "needrotation" {
  description = "Do the secret need to be rotated ?"
  type        = bool
  default     = false
}

variable "rotation_interval" {
  description = "The rotation interval of the new secret"
  type        = number
  default     = 7
}

variable "lambda_zip_file" {
  description = "File path to the lambda function ZIP file"
  type        = string
}

variable "lambda_handler" {
  description = "Lmabda function handler"
  type        = string
}

variable "lambda_runtime" {
  description = "Runtime"
  type        = string
}

