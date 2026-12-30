variable "aws_region" {
  type        = string
  description = "AWS region for the production stack. The API defaults AWS_REGION to us-east-1."
  default     = "us-east-1"
}

variable "aws_profile" {
  type        = string
  description = "Optional named AWS CLI profile. Leave empty to use the default credential chain."
  default     = ""
}

variable "dynamodb_table_prefix" {
  type        = string
  description = "Prefix used by the API as DYNAMODB_TABLE_PREFIX. Tables are named <prefix>-users, <prefix>-games, <prefix>-devices, and <prefix>-activity."
  default     = "pawly"
}

variable "google_application_credentials" {
  type        = string
  description = "Path inside the Lambda package to the Firebase Admin service-account JSON. The file itself is not stored in git."
  default     = "/var/task/service-account.json"
}

variable "lambda_memory_size" {
  type        = number
  description = "Lambda memory in MB."
  default     = 1024
}

variable "lambda_timeout" {
  type        = number
  description = "Lambda timeout in seconds. HTTP API integration timeout is 30 seconds."
  default     = 30
}
