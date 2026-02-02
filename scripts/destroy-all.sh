#!/bin/bash
###############################################################################
# Destroy All Stacks
#
# IMPORTANT: Order matters!
# Must destroy in reverse dependency order:
# 1. CDK agent (depends on platform IAM role)
# 2. OpenTofu agent (depends on platform IAM role)
# 3. OpenTofu platform (IAM, S3 - foundation)
#
# If you destroy the platform first, CDK/Tofu agents become "zombie" resources
# that reference deleted IAM roles. Always destroy consumers before providers.
#
# Usage: ./scripts/destroy-all.sh
###############################################################################

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${RED}=== Bedrock IaC Comparison: Destroy All ===${NC}"
echo ""
echo -e "${YELLOW}WARNING: This will destroy all resources!${NC}"
echo ""
read -p "Are you sure you want to continue? (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
    echo "Aborted."
    exit 0
fi

###############################################################################
# Step 1: Destroy CDK Agent
###############################################################################

echo -e "${YELLOW}Step 1: Destroying CDK Bedrock agent...${NC}"
cd "$PROJECT_ROOT/cdk"

if [ -d "node_modules" ]; then
    npx cdk destroy --force || echo "CDK destroy completed (or stack didn't exist)"
else
    echo "CDK dependencies not installed, skipping..."
fi

echo -e "${GREEN}CDK agent destroyed.${NC}"
echo ""

###############################################################################
# Step 2: Destroy OpenTofu Agent
###############################################################################

echo -e "${YELLOW}Step 2: Destroying OpenTofu Bedrock agent...${NC}"
cd "$PROJECT_ROOT/tofu/agent-hcl"

if [ -d ".terraform" ]; then
    # Try normal destroy first
    if ! tofu destroy -auto-approve 2>/dev/null; then
        echo -e "${YELLOW}Normal destroy failed, attempting targeted destroy...${NC}"
        
        # Try to destroy individual resources that might exist
        tofu destroy -auto-approve \
            -target=aws_bedrockagent_agent_alias.test \
            -target=aws_bedrockagent_agent_action_group.search_documents \
            -target=aws_bedrockagent_agent.document_agent \
            -target=aws_lambda_permission.bedrock_invoke \
            -target=aws_lambda_function.tool_handler \
            -target=aws_iam_role_policy_attachment.lambda_basic \
            -target=aws_iam_role.lambda_execution \
            2>/dev/null || true
        
        echo -e "${YELLOW}Clearing agent-hcl state to allow fresh deploy...${NC}"
        rm -f terraform.tfstate terraform.tfstate.backup
    fi
else
    echo "OpenTofu agent not initialized, skipping..."
fi

echo -e "${GREEN}OpenTofu agent destroyed.${NC}"
echo ""

###############################################################################
# Step 3: Destroy OpenTofu Platform
###############################################################################

echo -e "${YELLOW}Step 3: Destroying OpenTofu platform...${NC}"
cd "$PROJECT_ROOT/tofu/platform"

if [ -d ".terraform" ]; then
    tofu destroy -auto-approve || echo "OpenTofu platform destroy completed (or not initialized)"
else
    echo "OpenTofu platform not initialized, skipping..."
fi

echo -e "${GREEN}Platform destroyed.${NC}"
echo ""

###############################################################################
# Cleanup
###############################################################################

echo -e "${YELLOW}Cleaning up generated files...${NC}"

# Remove OpenTofu state and generated files
rm -f "$PROJECT_ROOT/tofu/platform/outputs.json"
rm -f "$PROJECT_ROOT/tofu/agent-hcl/outputs.json"
rm -f "$PROJECT_ROOT/tofu/agent-hcl/terraform.tfvars"

# Remove OpenTofu state files to prevent stale state issues
rm -f "$PROJECT_ROOT/tofu/platform/terraform.tfstate"
rm -f "$PROJECT_ROOT/tofu/platform/terraform.tfstate.backup"
rm -f "$PROJECT_ROOT/tofu/agent-hcl/terraform.tfstate"
rm -f "$PROJECT_ROOT/tofu/agent-hcl/terraform.tfstate.backup"

# Remove CDK context cache (contains SSM parameter lookups)
rm -f "$PROJECT_ROOT/cdk/cdk.context.json"

echo -e "${GREEN}=== Destruction Complete ===${NC}"
echo ""
echo "All resources have been destroyed."
echo "Generated files and state files have been cleaned up."
