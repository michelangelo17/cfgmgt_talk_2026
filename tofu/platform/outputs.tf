###############################################################################
# Outputs
# 
# These values are consumed by:
# - tofu/agent-hcl/ (via terraform_remote_state or manual reference)
# - cdk/lib/tofu-outputs.ts (via outputs.json file)
###############################################################################

output "document_bucket_name" {
  description = "Name of the S3 bucket for document storage"
  value       = aws_s3_bucket.documents.id
}

output "document_bucket_arn" {
  description = "ARN of the S3 bucket for document storage"
  value       = aws_s3_bucket.documents.arn
}

output "agent_execution_role_arn" {
  description = "ARN of the IAM role for Bedrock agent execution"
  value       = aws_iam_role.bedrock_agent.arn
}

output "agent_execution_role_name" {
  description = "Name of the IAM role for Bedrock agent execution"
  value       = aws_iam_role.bedrock_agent.name
}

output "aws_region" {
  description = "AWS region where resources are deployed"
  value       = var.aws_region
}

output "aws_account_id" {
  description = "AWS account ID"
  value       = data.aws_caller_identity.current.account_id
}

output "foundation_model_id" {
  description = "Bedrock foundation model ID"
  value       = var.foundation_model_id
}

output "test_lambda_name" {
  description = "Name of the test Lambda function"
  value       = aws_lambda_function.test_agent.function_name
}

output "agent_name_suffix" {
  description = "Random suffix for Bedrock agent names"
  value       = random_id.agent_suffix.hex
}
