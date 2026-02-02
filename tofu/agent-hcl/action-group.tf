###############################################################################
# Bedrock Agent Action Group with Lambda
#
# This is where things get interesting - is a tool schema "infrastructure"?
#
# What's in this file:
#   1. Lambda function - uses shared code from shared/lambda/
#   2. Lambda permission - Bedrock needs explicit aws_lambda_permission
#   3. Action group with dynamic blocks - iterates over shared/tool-schema.json
#   4. Agent alias - stable endpoint for invocation
#
# Compare the dynamic blocks here (line ~105) to the CDK buildActionGroup method.
###############################################################################

# Transform the schema into a list for dynamic iteration
locals {
  parameters = [
    for name, def in local.tool_schema.parameters.properties : {
      name        = name
      type        = def.type
      description = def.description
      required    = contains(local.tool_schema.parameters.required, name)
    }
  ]
}

###############################################################################
# Lambda Function for Tool Execution
#
# Shared logic with CDK implementation (see shared/lambda/).
###############################################################################

data "archive_file" "tool_handler" {
  type        = "zip"
  source_file = "${path.module}/../../shared/lambda/tool_handler.py"
  output_path = "${path.module}/tool_handler.zip"
}

resource "aws_lambda_function" "tool_handler" {
  function_name = "bedrock-tool-handler-hcl-${var.environment}"
  role          = aws_iam_role.lambda_execution.arn
  handler       = "tool_handler.handler"
  runtime       = "python3.11"
  timeout       = 30

  filename         = data.archive_file.tool_handler.output_path
  source_code_hash = data.archive_file.tool_handler.output_base64sha256
}

# Lambda execution role
resource "aws_iam_role" "lambda_execution" {
  name = "bedrock-tool-lambda-hcl-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

###############################################################################
# Lambda Permission for Bedrock
#
# Bedrock requires an explicit resource-based policy to invoke the Lambda function.
# This is handled here to allow the service principal 'bedrock.amazonaws.com'
# to call this specific function.
###############################################################################

resource "aws_lambda_permission" "bedrock_invoke" {
  statement_id  = "AllowBedrockInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.tool_handler.function_name
  principal     = "bedrock.amazonaws.com"

  # Allow invocation from this account's Bedrock agents
  source_account = data.terraform_remote_state.platform.outputs.aws_account_id
}

###############################################################################
# Action Group with Lambda Executor
###############################################################################

resource "aws_bedrockagent_agent_action_group" "search_documents" {
  agent_id          = aws_bedrockagent_agent.document_agent.id
  agent_version     = "DRAFT"
  action_group_name = "search-documents"
  description       = "Search through documents in the S3 bucket"

  # Lambda executor configuration
  action_group_executor {
    lambda = aws_lambda_function.tool_handler.arn
  }

  # Function schema using dynamic blocks
  function_schema {
    member_functions {
      functions {
        name        = local.tool_schema.name
        description = local.tool_schema.description

        dynamic "parameters" {
          for_each = local.parameters
          content {
            map_block_key = parameters.value.name
            type          = parameters.value.type
            description   = parameters.value.description
            required      = parameters.value.required
          }
        }
      }
    }
  }

  # Ensure Lambda permission exists before action group
  depends_on = [aws_lambda_permission.bedrock_invoke]
}

###############################################################################
# Prepare Agent (Extra Credit)
#
# Note: The agent resource has `prepare_agent = true`, which handles
# standard preparation natively. This null_resource is OPTIONAL—use it
# when you need to trigger re-preparation based on external changes
# (e.g., S3 document updates) that the provider doesn't detect.
###############################################################################

# Uncomment if you need to trigger preparation on external changes:
#
# resource "null_resource" "prepare_agent_on_external_change" {
#   triggers = {
#     agent_id     = aws_bedrockagent_agent.document_agent.id
#     action_group = aws_bedrockagent_agent_action_group.search_documents.id
#     # Add external triggers here, e.g.:
#     # documents_hash = data.aws_s3_bucket_objects.docs.id
#   }
#
#   provisioner "local-exec" {
#     command = "aws bedrock-agent prepare-agent --agent-id ${aws_bedrockagent_agent.document_agent.id} --region ${local.platform.aws_region}"
#   }
#
#   depends_on = [aws_bedrockagent_agent_action_group.search_documents]
# }

###############################################################################
# Agent Alias
###############################################################################

resource "aws_bedrockagent_agent_alias" "test" {
  agent_id         = aws_bedrockagent_agent.document_agent.id
  agent_alias_name = "test-alias"
  description      = "Test alias for the HCL-defined agent"

  # Wait for action group to be created (agent uses prepare_agent = true)
  depends_on = [aws_bedrockagent_agent_action_group.search_documents]
}
