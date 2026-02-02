###############################################################################
# Outputs
#
# Export agent details for testing and comparison
###############################################################################

output "agent_id" {
  description = "ID of the Bedrock agent"
  value       = aws_bedrockagent_agent.document_agent.id
}

output "agent_arn" {
  description = "ARN of the Bedrock agent"
  value       = aws_bedrockagent_agent.document_agent.agent_arn
}

output "agent_name" {
  description = "Name of the Bedrock agent"
  value       = aws_bedrockagent_agent.document_agent.agent_name
}

output "agent_alias_id" {
  description = "ID of the agent alias"
  value       = aws_bedrockagent_agent_alias.test.agent_alias_id
}

output "agent_alias_arn" {
  description = "ARN of the agent alias"
  value       = aws_bedrockagent_agent_alias.test.agent_alias_arn
}

output "agent_version" {
  description = "Version of the agent (DRAFT or prepared version)"
  value       = "DRAFT"
}

output "tool_handler_lambda_arn" {
  description = "ARN of the Lambda function for tool execution"
  value       = aws_lambda_function.tool_handler.arn
}

output "tool_handler_lambda_name" {
  description = "Name of the Lambda function for tool execution"
  value       = aws_lambda_function.tool_handler.function_name
}
