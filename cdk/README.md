# CDK Bedrock Agent (TypeScript Implementation)

This stack creates a Bedrock agent using AWS CDK with TypeScript.

## Purpose

This implementation demonstrates the **advantages** of using CDK for complex
infrastructure like Bedrock agents with tool schemas. Compare this to the
OpenTofu implementation to see the difference in developer experience.

## Benefits You'll Experience

1. **Type-safe tool schemas** - IDE autocomplete, compile-time validation
2. **Native JavaScript objects** - Natural to read, easy to refactor
3. **Full TypeScript language** - Loops, conditionals, helper functions
4. **IntelliSense for AWS APIs** - Discover properties without docs

## Prerequisites

1. Node.js 18+ installed
2. AWS credentials configured
3. OpenTofu platform layer deployed first

## Usage

```bash
cd cdk
npm install
npm run build
npx cdk synth   # Preview CloudFormation
npx cdk deploy  # Deploy to AWS
```

## Dependencies

Requires the OpenTofu platform layer to be deployed first. This stack reads
the outputs from `tofu/platform/outputs.json` to reference shared infrastructure.
