#!/usr/bin/env node
/**
 * CDK Application Entry Point
 *
 * USAGE:
 * 1. Deploy OpenTofu platform: cd tofu/platform && tofu apply
 * 2. Install CDK dependencies: npm install
 * 3. Deploy: npx cdk deploy
 *
 * CDK reads platform config from SSM Parameter Store at synthesis time.
 * No manual file export needed.
 */

import 'source-map-support/register';
import * as cdk from 'aws-cdk-lib';
import { AgentStack } from '../lib/agent-stack';

const app = new cdk.App();

// Get environment from context or use default
const environment = app.node.tryGetContext('environment') ?? 'demo';

// Create the agent stack
// Reads platform config from SSM Parameter Store (set by OpenTofu)
new AgentStack(app, 'BedrockAgentCdkStack', {
  environment,

  // Stack-level tags
  tags: {
    Project: 'bedrock-iac-comparison',
    Environment: environment,
    ManagedBy: 'aws-cdk',
    Component: 'agent-cdk',
  },

  // Use the same region as the OpenTofu platform layer
  // This ensures resources are co-located
  env: {
    region: 'us-east-1',
    account: process.env.CDK_DEFAULT_ACCOUNT,
  },

  // Enable termination protection for production
  // terminationProtection: environment === 'prod',
});

// Add app-level aspects or other global configuration here
