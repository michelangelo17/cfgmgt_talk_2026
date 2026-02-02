/**
 * Platform Configuration Reader
 *
 * This module reads outputs from the OpenTofu platform layer.
 * Supports two modes:
 *   1. SSM Parameter Store (recommended for production)
 *   2. File-based JSON (fallback for local development)
 *
 * USAGE (SSM mode):
 * 1. Deploy the OpenTofu platform: cd tofu/platform && tofu apply
 * 2. CDK reads SSM parameters directly at synthesis time
 *
 * USAGE (File mode - fallback):
 * 1. Deploy the OpenTofu platform: cd tofu/platform && tofu apply
 * 2. Export outputs: tofu output -json > outputs.json
 * 3. CDK reads outputs.json at synthesis time
 */

import * as fs from 'fs';
import * as path from 'path';
import * as cdk from 'aws-cdk-lib';
import * as ssm from 'aws-cdk-lib/aws-ssm';
import { Construct } from 'constructs';

/**
 * Structure of OpenTofu outputs.json file (for file-based mode)
 */
interface TofuOutputs {
  document_bucket_name: { value: string };
  document_bucket_arn: { value: string };
  agent_execution_role_arn: { value: string };
  agent_execution_role_name: { value: string };
  aws_region: { value: string };
  aws_account_id: { value: string };
  foundation_model_id: { value: string };
}

/**
 * Parsed platform configuration
 */
export interface PlatformConfig {
  documentBucketName: string;
  documentBucketArn: string;
  agentExecutionRoleArn: string;
  agentExecutionRoleName: string;
  awsRegion: string;
  awsAccountId: string;
  foundationModelId: string;
  agentNameSuffix: string;
}

/**
 * SSM Parameter paths for platform configuration.
 * Environment-aware: pass the environment name to get the correct paths.
 */
export function getSsmPaths(environment: string = 'demo') {
  const prefix = `/bedrock-demo/${environment}`;
  return {
    PREFIX: prefix,
    DOCUMENT_BUCKET_NAME: `${prefix}/document-bucket-name`,
    DOCUMENT_BUCKET_ARN: `${prefix}/document-bucket-arn`,
    AGENT_EXECUTION_ROLE_ARN: `${prefix}/agent-execution-role-arn`,
    AGENT_EXECUTION_ROLE_NAME: `${prefix}/agent-execution-role-name`,
    FOUNDATION_MODEL_ID: `${prefix}/foundation-model-id`,
    AGENT_NAME_SUFFIX: `${prefix}/agent-name-suffix`,
  };
}

/**
 * Read platform config from SSM Parameter Store.
 *
 * This uses CDK's valueFromLookup for synthesis-time resolution.
 * The values are cached in cdk.context.json after the first synthesis.
 *
 * Benefits over file-based:
 * - No JSON files to manage
 * - Single source of truth in AWS
 * - Works across CI/CD environments
 *
 * @param scope - CDK construct scope
 * @param environment - Environment name (must match OpenTofu's var.environment)
 */
export function readPlatformConfigFromSsm(scope: Construct, environment: string = 'demo'): PlatformConfig {
  const paths = getSsmPaths(environment);

  // valueFromLookup resolves at synthesis time (requires AWS credentials)
  // Values are cached in cdk.context.json
  const documentBucketName = ssm.StringParameter.valueFromLookup(
    scope,
    paths.DOCUMENT_BUCKET_NAME
  );
  const documentBucketArn = ssm.StringParameter.valueFromLookup(
    scope,
    paths.DOCUMENT_BUCKET_ARN
  );
  const agentExecutionRoleArn = ssm.StringParameter.valueFromLookup(
    scope,
    paths.AGENT_EXECUTION_ROLE_ARN
  );
  const agentExecutionRoleName = ssm.StringParameter.valueFromLookup(
    scope,
    paths.AGENT_EXECUTION_ROLE_NAME
  );
  const foundationModelId = ssm.StringParameter.valueFromLookup(
    scope,
    paths.FOUNDATION_MODEL_ID
  );
  const agentNameSuffix = ssm.StringParameter.valueFromLookup(
    scope,
    paths.AGENT_NAME_SUFFIX
  );

  // Get region/account from the stack
  const stack = cdk.Stack.of(scope);

  return {
    documentBucketName,
    documentBucketArn,
    agentExecutionRoleArn,
    agentExecutionRoleName,
    awsRegion: stack.region,
    awsAccountId: stack.account,
    foundationModelId,
    agentNameSuffix,
  };
}

/**
 * Read OpenTofu outputs from JSON file (fallback).
 *
 * @param outputsPath - Path to outputs.json file (default: tofu/platform/outputs.json)
 * @returns Parsed platform configuration
 * @throws Error if outputs.json doesn't exist or is invalid
 */
export function readTofuOutputs(outputsPath?: string): PlatformConfig {
  const defaultPath = path.join(__dirname, '../../tofu/platform/outputs.json');
  const filePath = outputsPath ?? defaultPath;

  if (!fs.existsSync(filePath)) {
    throw new Error(
      `OpenTofu outputs not found at ${filePath}.\n` +
        'Please deploy the platform layer first:\n' +
        '  cd tofu/platform && tofu apply\n' +
        '  tofu output -json > outputs.json\n\n' +
        'Or use SSM mode by deploying the platform and running:\n' +
        '  npx cdk synth  (will lookup SSM parameters)'
    );
  }

  const rawData = fs.readFileSync(filePath, 'utf-8');
  const outputs: TofuOutputs = JSON.parse(rawData);

  // Validate required outputs exist
  const requiredKeys: (keyof TofuOutputs)[] = [
    'document_bucket_name',
    'document_bucket_arn',
    'agent_execution_role_arn',
    'aws_region',
    'foundation_model_id',
  ];

  for (const key of requiredKeys) {
    if (!outputs[key]?.value) {
      throw new Error(`Missing required output: ${key}`);
    }
  }

  return {
    documentBucketName: outputs.document_bucket_name.value,
    documentBucketArn: outputs.document_bucket_arn.value,
    agentExecutionRoleArn: outputs.agent_execution_role_arn.value,
    agentExecutionRoleName: outputs.agent_execution_role_name?.value ?? '',
    awsRegion: outputs.aws_region.value,
    awsAccountId: outputs.aws_account_id?.value ?? '',
    foundationModelId: outputs.foundation_model_id.value,
    agentNameSuffix: (outputs as any).agent_name_suffix?.value ?? 'demo',
  };
}

/**
 * Read shared agent instructions from the shared folder.
 *
 * This ensures both OpenTofu and CDK agents use identical prompts.
 */
export function readAgentInstructions(): string {
  const instructionsPath = path.join(__dirname, '../../shared/agent-instructions.txt');

  if (!fs.existsSync(instructionsPath)) {
    throw new Error(`Agent instructions not found at ${instructionsPath}`);
  }

  return fs.readFileSync(instructionsPath, 'utf-8').trim();
}

/**
 * Tool schema definition
 */
export interface ToolSchema {
  name: string;
  description: string;
  parameters: {
    type: string;
    properties: {
      [key: string]: {
        type: string;
        description: string;
        default?: number | string | boolean;
        minimum?: number;
        maximum?: number;
      };
    };
    required: string[];
  };
}

/**
 * Read shared tool schema from the shared folder.
 */
export function readToolSchema(): ToolSchema {
  const schemaPath = path.join(__dirname, '../../shared/tool-schema.json');

  if (!fs.existsSync(schemaPath)) {
    throw new Error(`Tool schema not found at ${schemaPath}`);
  }

  const rawData = fs.readFileSync(schemaPath, 'utf-8');
  const schema: ToolSchema = JSON.parse(rawData);

  return schema;
}
