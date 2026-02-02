#!/bin/bash
###############################################################################
# Bedrock IaC Comparison: Orchestration Script
#
# The "hidden tax" of hybrid IaC - this script enforces deploy order.
# In production, this becomes your CI/CD pipeline.
#
# Deploy order (dependencies flow down):
#   1. tofu/platform   → writes to SSM Parameter Store
#   2. tofu/agent-hcl  → reads via terraform_remote_state
#   3. cdk/            → reads via SSM lookup at synthesis
#
# Destroy order: reverse (CDK first, platform last).
###############################################################################

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}=== Bedrock IaC Comparison: Starting Deployment ===${NC}"

# Check prerequisites
for cmd in tofu jq aws npm; do
    if ! command -v $cmd &> /dev/null; then
        echo -e "${RED}Error: $cmd is not installed${NC}"
        exit 1
    fi
done

# Step 1: Platform
echo -e "${YELLOW}Step 1: Deploying Platform Layer (OpenTofu)...${NC}"
cd "$PROJECT_ROOT/tofu/platform"
tofu init -upgrade && tofu apply -auto-approve

# Step 1b: Sync Documents
BUCKET_NAME=$(tofu output -raw document_bucket_name)
echo -e "${YELLOW}Syncing sample documents to s3://$BUCKET_NAME...${NC}"
if [ -d "$PROJECT_ROOT/samples/documents" ]; then
    aws s3 sync "$PROJECT_ROOT/samples/documents/" "s3://$BUCKET_NAME/documents/" --exclude ".*"
fi

# Step 2: HCL Agent
echo -e "${YELLOW}Step 2: Deploying HCL-based Agent...${NC}"
cd "$PROJECT_ROOT/tofu/agent-hcl"
tofu init -upgrade && tofu apply -auto-approve

# Step 3: CDK Agent
echo -e "${YELLOW}Step 3: Deploying CDK-based Agent...${NC}"
cd "$PROJECT_ROOT/cdk"
[ ! -d "node_modules" ] && (if [ -f "package-lock.json" ]; then npm ci; else npm install; fi)

# Clear CDK context cache to force fresh SSM parameter lookup
rm -f cdk.context.json

npm run build
npx cdk deploy --require-approval never

echo -e "${GREEN}=== Deployment Complete ===${NC}"
echo "Integration Summary:"
echo "  - Platform outputs written to SSM Parameter Store"
echo "  - HCL agent integrated via Remote State"
echo "  - CDK agent integrated via SSM lookup"
echo "  - Agent preparation automated via IaC provisioners"
