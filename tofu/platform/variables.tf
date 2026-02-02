variable "aws_region" {
  description = "AWS region for all resources"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name (used for resource naming)"
  type        = string
  default     = "demo"
}

variable "bucket_prefix" {
  description = "Prefix for S3 bucket name (will be suffixed with random string)"
  type        = string
  default     = "bedrock-docs"
}

variable "foundation_model_id" {
  description = "Bedrock foundation model ID"
  type        = string
  # Claude 4 Sonnet via US inference profile
  default     = "us.anthropic.claude-sonnet-4-20250514-v1:0"
}
