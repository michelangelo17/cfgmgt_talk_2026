#!/bin/bash
###############################################################################
# Test Both Agents
#
# Invokes both the OpenTofu and CDK Bedrock agents with the same test query
# to verify they produce equivalent responses.
#
# Prerequisites: uv, AWS credentials configured
#
# Usage: ./scripts/test-agents.sh [query]
# Example: ./scripts/test-agents.sh "What documents are available?"
###############################################################################

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Check prerequisites
for cmd in uv aws jq; do
    if ! command -v $cmd &> /dev/null; then
        echo -e "${RED}Error: $cmd is not installed${NC}"
        exit 1
    fi
done

# Default test query
DEFAULT_QUERY="What documents do you have access to?"
QUERY="${1:-$DEFAULT_QUERY}"

echo -e "${GREEN}=== Bedrock Agent Comparison Test ===${NC}"
echo ""
echo -e "Test query: ${BLUE}$QUERY${NC}"
echo ""

###############################################################################
# Get Agent IDs (directly from Tofu state, no outputs.json file needed)
###############################################################################

# OpenTofu agent - read directly from state
cd "$PROJECT_ROOT/tofu/agent-hcl"
HCL_AGENT_ID=$(tofu output -raw agent_id 2>/dev/null || echo "")
HCL_ALIAS_ID=$(tofu output -raw agent_alias_id 2>/dev/null || echo "")
cd "$PROJECT_ROOT"

if [ -z "$HCL_AGENT_ID" ]; then
    echo -e "${RED}Warning: OpenTofu agent not deployed or state not found${NC}"
fi

# Region - hardcoded to match cdk/bin/app.ts and tofu/platform/variables.tf
# Override any environment settings to ensure consistency
export AWS_REGION="us-east-1"
export AWS_DEFAULT_REGION="us-east-1"
CDK_STACK_NAME="BedrockAgentCdkStack"
CDK_AGENT_ID=$(aws cloudformation describe-stacks \
    --stack-name "$CDK_STACK_NAME" \
    --region "$AWS_REGION" \
    --query "Stacks[0].Outputs[?OutputKey=='AgentId'].OutputValue" \
    --output text 2>/dev/null || echo "")
CDK_ALIAS_ID=$(aws cloudformation describe-stacks \
    --stack-name "$CDK_STACK_NAME" \
    --region "$AWS_REGION" \
    --query "Stacks[0].Outputs[?OutputKey=='AgentAliasId'].OutputValue" \
    --output text 2>/dev/null || echo "")

###############################################################################
# Python helper for invoking agents
###############################################################################

invoke_agent() {
    local AGENT_ID="$1"
    local ALIAS_ID="$2"
    local QUERY="$3"
    local SESSION_ID="test-session-$(date +%s)"
    
    uv run --project "$PROJECT_ROOT" python << EOF
import boto3
import json

client = boto3.client('bedrock-agent-runtime', region_name='${AWS_REGION}')

try:
    response = client.invoke_agent(
        agentId='${AGENT_ID}',
        agentAliasId='${ALIAS_ID}',
        sessionId='${SESSION_ID}',
        inputText='''${QUERY}'''
    )
    
    # Process the streaming response
    completion = ""
    for event in response['completion']:
        if 'chunk' in event:
            chunk_data = event['chunk']
            if 'bytes' in chunk_data:
                completion += chunk_data['bytes'].decode('utf-8')
        elif 'returnControl' in event:
            # Agent wants to call a tool - show what it would call
            control = event['returnControl']
            if 'invocationInputs' in control:
                for inp in control['invocationInputs']:
                    if 'functionInvocationInput' in inp:
                        func = inp['functionInvocationInput']
                        print(f"[Tool Call] {func.get('function', 'unknown')}")
                        print(f"  Parameters: {json.dumps(func.get('parameters', {}), indent=2)}")
    
    if completion:
        print(completion)
    else:
        print("[Agent returned control to client - tool execution required]")
        
except Exception as e:
    print(f"Error: {e}")
EOF
}

###############################################################################
# Test OpenTofu Agent
###############################################################################

if [ -n "$HCL_AGENT_ID" ] && [ "$HCL_AGENT_ID" != "null" ]; then
    echo -e "${YELLOW}=== Testing OpenTofu (HCL) Agent ===${NC}"
    echo "Agent ID: $HCL_AGENT_ID"
    echo "Alias ID: $HCL_ALIAS_ID"
    echo ""
    echo "Invoking agent..."
    echo -e "${GREEN}Response:${NC}"
    invoke_agent "$HCL_AGENT_ID" "$HCL_ALIAS_ID" "$QUERY"
    echo ""
else
    echo -e "${RED}Skipping OpenTofu agent test (not deployed)${NC}"
    echo ""
fi

###############################################################################
# Test CDK Agent
###############################################################################

if [ -n "$CDK_AGENT_ID" ] && [ "$CDK_AGENT_ID" != "None" ] && [ "$CDK_AGENT_ID" != "" ]; then
    echo -e "${YELLOW}=== Testing CDK (TypeScript) Agent ===${NC}"
    echo "Agent ID: $CDK_AGENT_ID"
    echo "Alias ID: $CDK_ALIAS_ID"
    echo ""
    echo "Invoking agent..."
    echo -e "${GREEN}Response:${NC}"
    invoke_agent "$CDK_AGENT_ID" "$CDK_ALIAS_ID" "$QUERY"
    echo ""
else
    echo -e "${RED}Skipping CDK agent test (not deployed)${NC}"
    echo ""
fi

###############################################################################
# Summary
###############################################################################

echo -e "${GREEN}=== Test Complete ===${NC}"
echo ""
echo "Both agents use:"
echo "  - Same foundation model (Claude Sonnet 4)"
echo "  - Identical instructions (shared/agent-instructions.txt)"
echo "  - Identical tool schemas (shared/tool-schema.json)"
echo "  - Shared Lambda code (shared/lambda/tool_handler.py)"
echo ""
echo "Note: The Lambda tool returns simulated results for demo purposes."
