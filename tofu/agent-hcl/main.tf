###############################################################################
# OpenTofu Bedrock Agent - HCL Implementation
#
# Same agent as the CDK version, different syntax. Uses:
#   - terraform_remote_state to read platform outputs (no manual tfvars)
#   - Shared config files (shared/agent-instructions.txt, shared/tool-schema.json)
#
# What's in this file:
#   1. Remote State data source - pulls from platform layer
#   2. Shared config locals - same files CDK uses
#   3. Bedrock Agent resource - the actual agent definition
#
# See action-group.tf for Lambda wiring and dynamic blocks.
###############################################################################

terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

###############################################################################
# Remote State - Modular Handoff
#
# Read outputs from the platform layer directly from its state file.
# No more manual tfvars generation in bash scripts!
###############################################################################

data "terraform_remote_state" "platform" {
  backend = "local"

  config = {
    path = "${path.module}/../platform/terraform.tfstate"
  }
}

locals {
  # Pull values from platform state - single source of truth
  platform = data.terraform_remote_state.platform.outputs
}

provider "aws" {
  region = local.platform.aws_region

  default_tags {
    tags = {
      Project     = "bedrock-iac-comparison"
      Environment = var.environment
      ManagedBy   = "opentofu"
      Component   = "agent-hcl"
    }
  }
}

###############################################################################
# Read shared configuration files
###############################################################################

locals {
  # Read agent instructions from shared file
  agent_instructions = file("${path.module}/../../shared/agent-instructions.txt")

  # Read tool schema from shared file
  tool_schema = jsondecode(file("${path.module}/../../shared/tool-schema.json"))
}

###############################################################################
# Bedrock Agent Resource
###############################################################################

resource "aws_bedrockagent_agent" "document_agent" {
  agent_name              = "document-agent-hcl-${local.platform.agent_name_suffix}"
  agent_resource_role_arn = local.platform.agent_execution_role_arn
  foundation_model        = local.platform.foundation_model_id

  instruction = local.agent_instructions
  description = "Document assistant agent defined in OpenTofu HCL"

  idle_session_ttl_in_seconds = 600

  # Prepare the agent automatically
  prepare_agent = true
}
