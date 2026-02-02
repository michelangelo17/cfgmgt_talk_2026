###############################################################################
# OpenTofu Platform Layer
# 
# Shared infrastructure consumed by both the HCL and CDK Bedrock agents.
# This is "clearly infrastructure" - S3, IAM, nothing Bedrock-specific yet.
#
# What's in this file:
#   1. S3 Bucket for document storage
#   2. IAM Role + policies for Bedrock agent execution
#   3. SSM Parameters - how we pass values to CDK (no file handoffs)
#
# The SSM section at the bottom is the key integration point.
###############################################################################

terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "bedrock-iac-comparison"
      Environment = var.environment
      ManagedBy   = "opentofu"
    }
  }
}

# Random suffix for globally unique resource names
resource "random_id" "bucket_suffix" {
  byte_length = 4
}

resource "random_id" "agent_suffix" {
  byte_length = 4
}

locals {
  bucket_name = "${var.bucket_prefix}-${var.environment}-${random_id.bucket_suffix.hex}"

  # Extract base model ID from inference profile (remove us. or global. prefix)
  # e.g., "us.anthropic.claude-sonnet-4-20250514-v1:0" -> "anthropic.claude-sonnet-4-20250514-v1:0"
  base_model_id = replace(var.foundation_model_id, "/^(us|global)\\./", "")

  # Construct explicit ARNs for IAM permissions
  inference_profile_arn = "arn:aws:bedrock:${var.aws_region}:${data.aws_caller_identity.current.account_id}:inference-profile/${var.foundation_model_id}"
  foundation_model_arn  = "arn:aws:bedrock:${var.aws_region}::foundation-model/${local.base_model_id}"
}

###############################################################################
# S3 Bucket for Document Storage
###############################################################################

resource "aws_s3_bucket" "documents" {
  bucket = local.bucket_name

  # DEMO SHORTCUT: force_destroy allows deletion even with objects inside
  # PRODUCTION: Set to false and use lifecycle policies instead
  # WARNING: This will delete ALL objects when you run tofu destroy!
  force_destroy = true
}

resource "aws_s3_bucket_versioning" "documents" {
  bucket = aws_s3_bucket.documents.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "documents" {
  bucket = aws_s3_bucket.documents.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "documents" {
  bucket = aws_s3_bucket.documents.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

###############################################################################
# IAM Role for Bedrock Agents
###############################################################################

data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "bedrock_agent_trust" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["bedrock.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = ["arn:aws:bedrock:${var.aws_region}:${data.aws_caller_identity.current.account_id}:agent/*"]
    }
  }
}

resource "aws_iam_role" "bedrock_agent" {
  name               = "bedrock-agent-execution-${var.environment}"
  assume_role_policy = data.aws_iam_policy_document.bedrock_agent_trust.json
}

###############################################################################
# IAM Policy: S3 Read Access
###############################################################################

data "aws_iam_policy_document" "s3_read" {
  statement {
    sid    = "S3ReadAccess"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:ListBucket",
    ]

    resources = [
      aws_s3_bucket.documents.arn,
      "${aws_s3_bucket.documents.arn}/*",
    ]
  }
}

resource "aws_iam_role_policy" "s3_read" {
  name   = "s3-read-access"
  role   = aws_iam_role.bedrock_agent.id
  policy = data.aws_iam_policy_document.s3_read.json
}

###############################################################################
# IAM Policy: Bedrock Model Invocation
###############################################################################

data "aws_iam_policy_document" "bedrock_invoke" {
  # Permission to invoke models via inference profiles
  statement {
    sid    = "InvokeModels"
    effect = "Allow"

    actions = [
      "bedrock:InvokeModel",
      "bedrock:InvokeModelWithResponseStream",
    ]

    resources = [
      # All inference profiles in account
      "arn:aws:bedrock:${var.aws_region}:${data.aws_caller_identity.current.account_id}:inference-profile/*",
      # All foundation models (AWS-owned, empty account)
      "arn:aws:bedrock:${var.aws_region}::foundation-model/*",
      # Also allow cross-region inference profiles
      "arn:aws:bedrock:*:${data.aws_caller_identity.current.account_id}:inference-profile/*",
      "arn:aws:bedrock:*::foundation-model/*",
    ]
  }

  # Additional Bedrock permissions for agent operations
  statement {
    sid    = "BedrockAgentOperations"
    effect = "Allow"

    actions = [
      "bedrock:GetFoundationModel",
      "bedrock:GetInferenceProfile",
      "bedrock:ListFoundationModels",
      "bedrock:ListInferenceProfiles",
    ]

    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "bedrock_invoke" {
  name   = "bedrock-model-invocation"
  role   = aws_iam_role.bedrock_agent.id
  policy = data.aws_iam_policy_document.bedrock_invoke.json
}

###############################################################################
# Test Lambda - Invokes the agent to verify permissions work from AWS
###############################################################################

data "aws_iam_policy_document" "lambda_trust" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "test_lambda" {
  name               = "bedrock-test-lambda-${var.environment}"
  assume_role_policy = data.aws_iam_policy_document.lambda_trust.json
}

data "aws_iam_policy_document" "lambda_permissions" {
  statement {
    sid    = "InvokeBedrockAgent"
    effect = "Allow"
    actions = [
      "bedrock:InvokeAgent",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "InvokeBedrockModel"
    effect = "Allow"
    actions = [
      "bedrock:InvokeModel",
      "bedrock:InvokeModelWithResponseStream",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "CloudWatchLogs"
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "lambda_permissions" {
  name   = "lambda-permissions"
  role   = aws_iam_role.test_lambda.id
  policy = data.aws_iam_policy_document.lambda_permissions.json
}

resource "aws_lambda_function" "test_agent" {
  function_name = "bedrock-agent-test-${var.environment}"
  role          = aws_iam_role.test_lambda.arn
  runtime       = "python3.12"
  handler       = "index.handler"
  timeout       = 60

  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
}

data "archive_file" "lambda_zip" {
  type        = "zip"
  output_path = "${path.module}/lambda.zip"

  source {
    content  = <<-PYTHON
import boto3
import json
import os

def handler(event, context):
    # If model_id is provided, test direct model invocation
    if event.get('model_id'):
        return test_model(event.get('model_id'), event.get('query', 'Hello'))
    
    # Otherwise test agent invocation
    agent_id = event.get('agent_id')
    alias_id = event.get('alias_id')
    query = event.get('query', 'What documents do you have access to?')
    
    client = boto3.client('bedrock-agent-runtime', region_name=os.environ.get('AWS_REGION', 'us-east-1'))
    
    try:
        response = client.invoke_agent(
            agentId=agent_id,
            agentAliasId=alias_id,
            sessionId='lambda-test-session',
            inputText=query
        )
        
        result = []
        for evt in response['completion']:
            if 'chunk' in evt:
                result.append(evt['chunk']['bytes'].decode('utf-8'))
            elif 'returnControl' in evt:
                result.append(f"[Tool call requested: {json.dumps(evt['returnControl'])}]")
        
        return {
            'statusCode': 200,
            'body': ''.join(result) if result else '[Agent returned control]'
        }
    except Exception as e:
        return {
            'statusCode': 500,
            'body': str(e)
        }

def test_model(model_id, query):
    """Test direct model invocation"""
    client = boto3.client('bedrock-runtime', region_name=os.environ.get('AWS_REGION', 'us-east-1'))
    
    try:
        body = json.dumps({
            "anthropic_version": "bedrock-2023-05-31",
            "max_tokens": 100,
            "messages": [{"role": "user", "content": query}]
        })
        
        response = client.invoke_model(
            modelId=model_id,
            contentType='application/json',
            accept='application/json',
            body=body
        )
        
        result = json.loads(response['body'].read())
        return {
            'statusCode': 200,
            'body': json.dumps(result)
        }
    except Exception as e:
        return {
            'statusCode': 500,
            'body': str(e)
        }
PYTHON
    filename = "index.py"
  }
}

###############################################################################
# SSM Parameters for Cross-Tool Integration
#
# This implementation uses a cloud-native handoff pattern via SSM.
# CDK reads these parameters at synthesis time using SSM lookups.
# No more outputs.json files to manage!
###############################################################################

locals {
  ssm_prefix = "/bedrock-demo/${var.environment}"
}

resource "aws_ssm_parameter" "document_bucket_name" {
  name        = "${local.ssm_prefix}/document-bucket-name"
  description = "Name of the S3 bucket for document storage"
  type        = "String"
  value       = aws_s3_bucket.documents.id

  tags = {
    Component = "platform"
  }
}

resource "aws_ssm_parameter" "document_bucket_arn" {
  name        = "${local.ssm_prefix}/document-bucket-arn"
  description = "ARN of the S3 bucket for document storage"
  type        = "String"
  value       = aws_s3_bucket.documents.arn

  tags = {
    Component = "platform"
  }
}

resource "aws_ssm_parameter" "agent_execution_role_arn" {
  name        = "${local.ssm_prefix}/agent-execution-role-arn"
  description = "ARN of the IAM role for Bedrock agent execution"
  type        = "String"
  value       = aws_iam_role.bedrock_agent.arn

  tags = {
    Component = "platform"
  }
}

resource "aws_ssm_parameter" "agent_execution_role_name" {
  name        = "${local.ssm_prefix}/agent-execution-role-name"
  description = "Name of the IAM role for Bedrock agent execution"
  type        = "String"
  value       = aws_iam_role.bedrock_agent.name

  tags = {
    Component = "platform"
  }
}

resource "aws_ssm_parameter" "foundation_model_id" {
  name        = "${local.ssm_prefix}/foundation-model-id"
  description = "Bedrock foundation model ID"
  type        = "String"
  value       = var.foundation_model_id

  tags = {
    Component = "platform"
  }
}

resource "aws_ssm_parameter" "agent_name_suffix" {
  name        = "${local.ssm_prefix}/agent-name-suffix"
  description = "Random suffix for Bedrock agent names to ensure uniqueness"
  type        = "String"
  value       = random_id.agent_suffix.hex

  tags = {
    Component = "platform"
  }
}
