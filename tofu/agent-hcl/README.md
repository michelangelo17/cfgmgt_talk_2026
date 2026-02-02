# OpenTofu Bedrock Agent (HCL Implementation)

This module creates a Bedrock agent using pure HCL/OpenTofu.

## Purpose

This implementation intentionally demonstrates the **awkwardness** of defining complex
JSON schemas inline within HCL. Compare this to the CDK implementation to see the
difference in developer experience.

## Pain Points You'll Encounter

1. **Tool schemas as JSON strings** - No IDE validation, easy syntax errors
2. **Nested JSON structures** - Escaped strings, manual quoting
3. **No type safety** - Errors discovered at `tofu apply`, not at write time
4. **Limited IDE support** - No autocomplete for Bedrock API properties

## Usage

```bash
cd tofu/agent-hcl
tofu init
tofu plan
tofu apply
```

## Dependencies

Requires the platform layer to be deployed first:

```bash
cd ../platform && tofu apply
```
