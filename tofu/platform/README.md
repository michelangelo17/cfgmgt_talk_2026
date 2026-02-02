# OpenTofu Platform Layer

This module creates shared infrastructure used by both the OpenTofu and CDK Bedrock agents.

## Resources Created

- S3 bucket for document storage
- IAM execution role for Bedrock agents
- IAM policies for S3 read and Bedrock model invocation

## Usage

```bash
cd tofu/platform
tofu init
tofu plan
tofu apply
```

## Outputs

After applying, export outputs for CDK consumption:

```bash
tofu output -json > outputs.json
```

The CDK agent stack reads these outputs to reference the shared infrastructure.
