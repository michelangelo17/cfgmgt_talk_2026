# Bedrock IaC Comparison: OpenTofu + AWS CDK

A project demonstrating Infrastructure as Code (IaC) patterns for Amazon Bedrock. This repository explores the trade-offs between declarative HCL (OpenTofu) and programmatic TypeScript (AWS CDK) for managing Generative AI resources.

## Hybrid Integration Pattern

This project implements a cross-tool handoff pattern using cloud-native services:
- **SSM Parameter Store**: Bridges the gap between the platform layer (OpenTofu) and the agent layer (CDK).
- **Terraform Remote State**: Manages dependencies between modular OpenTofu layers.
- **Shared Lambda Logic**: Both agent implementations share common tool logic located in `shared/lambda/`.
- **Automated Lifecycle**: Includes automated agent preparation within the IaC workflow.

## Project Structure

```
.
├── shared/                 # Shared configuration (single source of truth)
│   ├── agent-instructions.txt
│   ├── tool-schema.json
│   └── lambda/             # Shared Lambda code for tool execution
│       └── tool_handler.py
│
├── samples/
│   └── documents/          # Sample documents for S3
│
├── tofu/
│   ├── platform/           # S3, IAM, SSM parameters
│   └── agent-hcl/          # Agent + Lambda + dynamic blocks
│
├── cdk/                    # Agent + Lambda (reads SSM)
│
├── docs/
│   ├── COMPARISON.md       # Detailed side-by-side analysis
│   ├── TALK_SCRIPT.md      # Speaker notes (~15 min)
│   └── SLIDES.md           # Slide deck outline
│
└── scripts/
    ├── deploy-all.sh       # Deploy everything
    ├── test-agents.sh      # Test both agents
    └── destroy-all.sh      # Tear down everything
```

## Prerequisites

- AWS CLI configured with appropriate credentials
- [OpenTofu](https://opentofu.org/docs/intro/install/) >= 1.6.0
- Node.js >= 18.x
- [uv](https://docs.astral.sh/uv/getting-started/installation/) (Python package manager)
- jq (for JSON parsing)

## Quick Start

```bash
# Deploy everything
./scripts/deploy-all.sh

# Test both agents
./scripts/test-agents.sh "What documents are available?"

# Clean up
./scripts/destroy-all.sh
```

## Architecture

```
OpenTofu Platform              OpenTofu Agent              CDK Agent
       │                              │                        │
       │  terraform.tfstate           │                        │
       │  ───────────────────────────▶│ (remote_state)         │
       │                              │                        │
       │  SSM: /bedrock-demo/demo/*   │                        │
       │  ────────────────────────────┼───────────────────────▶│
       │                              │                        │
       │  shared/lambda/              │                        │
       │  ───────────────────────────▶│ ◀─────────────────────│
       │                              │                        │
       ▼                              ▼                        ▼
  S3 + IAM + SSM              Agent + Lambda           Agent + Lambda
```

## Key Comparison Points

| Aspect | OpenTofu | CDK |
|--------|----------|-----|
| Cross-project refs | `terraform_remote_state` | SSM Parameter Store |
| Tool schema | Dynamic blocks (DRY) | TypeScript loop (DRY) |
| Lambda permission | `aws_lambda_permission` resource | `addPermission()` one-liner |
| Agent preparation | `null_resource` provisioner | `autoPrepare: true` |
| Type safety | Apply-time validation | Compile-time validation |

See [docs/COMPARISON.md](docs/COMPARISON.md) for detailed analysis.

## Talk Materials

- **[docs/TALK_SCRIPT.md](docs/TALK_SCRIPT.md)** - Full speaker notes (~15 min)
- **[docs/SLIDES.md](docs/SLIDES.md)** - Slide deck outline

## Technical Considerations

### Inference Profiles
Uses Claude Sonnet 4 via regional inference profiles. Ensure model access is enabled in your AWS account for the target region.

### Design Constraints
- **Regional Deployment**: Currently configured for `us-east-1` (US East).
- **Resource Dependencies**: When tearing down the environment, the CDK stack should be destroyed before the OpenTofu platform layer to avoid orphaned resources.
- **Versioning**: Deploys to the `DRAFT` agent version; numeric alias versioning is currently handled as a manual step.
- **Mock Tooling**: The Lambda tool returns simulated results to focus on the IaC wiring rather than specific business logic.

## Why Both Tools?

### OpenTofu Excels At:
- Stable platform infrastructure (S3, IAM)
- `terraform_remote_state` for cross-project refs
- `moved` blocks for safe state migration
- `null_resource` for custom automation

### CDK Excels At:
- Complex configurations (agents, Lambda wiring)
- Type-safe schema definitions
- SSM Parameter Store lookups
- `addPermission()` for resource policies

### Together:
- OpenTofu: platform layer (S3, IAM, SSM)
- CDK: application layer (agents, Lambda)
- Shared Lambda code (`shared/lambda/`)

## Estimated AWS Costs

- S3 bucket (minimal)
- Bedrock agent (per invocation)
- Claude Sonnet 4 (per token)
- 2x Lambda functions (minimal)

**Estimated:** < $10 for typical demo usage

**Remember:** `./scripts/destroy-all.sh` when done!

## License

MIT - Use freely for your own talks and demos.
