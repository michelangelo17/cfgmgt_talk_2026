/**
 * CDK Bedrock Agent Stack - TypeScript Implementation
 *
 * Same agent as the HCL version, different syntax. Compare to tofu/agent-hcl/.
 *
 * What's in this file:
 *   1. SSM Parameter lookup - reads platform outputs (compare to HCL remote_state)
 *   2. Lambda + addPermission() - contrast with aws_lambda_permission resource
 *   3. CfnAgent with typed properties - compile-time validation
 *   4. buildActionGroup() helper - TypeScript method vs HCL dynamic blocks
 *
 * This is still CloudFormation underneath - same AWS API, different DX.
 */

import * as cdk from 'aws-cdk-lib'
import * as bedrock from 'aws-cdk-lib/aws-bedrock'
import * as iam from 'aws-cdk-lib/aws-iam'
import * as lambda from 'aws-cdk-lib/aws-lambda'
import { Construct } from 'constructs'
import {
  PlatformConfig,
  readPlatformConfigFromSsm,
  readTofuOutputs,
  readAgentInstructions,
  readToolSchema,
  ToolSchema,
} from './tofu-outputs'

/**
 * Stack properties
 */
export interface AgentStackProps extends cdk.StackProps {
  /**
   * Environment name for resource naming
   */
  environment?: string

  /**
   * Use SSM Parameter Store for platform config.
   * If false, reads from the local outputs.json file.
   * @default true
   */
  useSsm?: boolean

  /**
   * Optional: Override the platform config (useful for testing)
   */
  platformConfig?: PlatformConfig
}

/**
 * CDK Stack that creates a Bedrock Agent
 *
 * This implementation reads shared configuration from the same files as OpenTofu,
 * ensuring both agents have identical behavior. The difference is in how the
 * configuration is expressed and validated.
 */
export class AgentStack extends cdk.Stack {
  /**
   * The Bedrock Agent resource
   */
  public readonly agent: bedrock.CfnAgent

  /**
   * The Agent Alias for stable invocation
   */
  public readonly agentAlias: bedrock.CfnAgentAlias

  constructor(scope: Construct, id: string, props?: AgentStackProps) {
    super(scope, id, props)

    const environment = props?.environment ?? 'demo'

    // =========================================================================
    // Read configuration
    //
    // Configuration is read from SSM Parameter Store (recommended for production)
    // with a file-based fallback for local development.
    // =========================================================================

    const useSsm = props?.useSsm ?? true
    let platformConfig: PlatformConfig

    if (props?.platformConfig) {
      // Explicit config provided (testing)
      platformConfig = props.platformConfig
    } else if (useSsm) {
      // SSM lookup (recommended)
      platformConfig = readPlatformConfigFromSsm(this, environment)
    } else {
      // File-based fallback
      platformConfig = readTofuOutputs()
    }
    const agentInstructions = readAgentInstructions()
    const toolSchema = readToolSchema()

    // =========================================================================
    // Import the IAM role from OpenTofu
    //
    // Use the existing role without re-creation.
    // Handle SSM lookup placeholder values during first synthesis pass.
    // =========================================================================

    // During first synthesis, valueFromLookup returns a dummy placeholder.
    // We detect this and construct the ARN from the role name instead.
    let agentRoleArn = platformConfig.agentExecutionRoleArn
    if (agentRoleArn.startsWith('dummy-value-for-')) {
      // Construct ARN from role name during first synthesis pass
      agentRoleArn = `arn:aws:iam::${this.account}:role/${platformConfig.agentExecutionRoleName}`
    }

    const agentRole = iam.Role.fromRoleArn(this, 'AgentRole', agentRoleArn)

    // =========================================================================
    // Lambda Function for Tool Execution
    //
    // Demonstrates managing the Lambda handler and associated permissions.
    // Bedrock requires a resource-based policy to invoke the function.
    // =========================================================================

    // Uses shared Lambda code from shared/lambda/
    // Same code used by HCL agent - proving IaC tools can share app logic
    const toolHandler = new lambda.Function(this, 'ToolHandler', {
      functionName: `bedrock-tool-handler-${environment}`,
      runtime: lambda.Runtime.PYTHON_3_11,
      handler: 'tool_handler.handler',
      timeout: cdk.Duration.seconds(30),
      code: lambda.Code.fromAsset('../shared/lambda'),
    })

    // =========================================================================
    // Lambda Permission for Bedrock
    //
    // Bedrock requires a resource-based policy to invoke the function.
    // CDK manages this via addPermission, providing the necessary access
    // to the service principal 'bedrock.amazonaws.com'.
    // =========================================================================

    toolHandler.addPermission('BedrockInvoke', {
      principal: new iam.ServicePrincipal('bedrock.amazonaws.com'),
      action: 'lambda:InvokeFunction',
      // Note: We use a wildcard here because the agent doesn't exist yet
      // In production, you'd use a more specific source ARN
      sourceAccount: cdk.Stack.of(this).account,
    })

    // =========================================================================
    // Create the Bedrock Agent with inline Action Groups
    //
    // CfnAgent is an L1 construct with typed properties.
    // Your IDE will autocomplete all available properties and show
    // documentation inline. Try typing "agent." to see!
    //
    // Notice how the action groups are defined inline as TypeScript objects.
    // Compare this to tofu/agent-hcl/action-group.tf where the same structure
    // requires deeply nested HCL blocks with no type checking.
    // =========================================================================

    this.agent = new bedrock.CfnAgent(this, 'DocumentAgent', {
      agentName: `document-agent-cdk-${platformConfig.agentNameSuffix}`,
      agentResourceRoleArn: agentRole.roleArn,
      foundationModel: platformConfig.foundationModelId,

      // Instructions are handled as a standard string property.
      // TypeScript template literals make multi-line prompts easy.
      // You could even use string interpolation for dynamic content.
      instruction: agentInstructions,

      description: 'Document assistant agent defined in AWS CDK TypeScript',
      idleSessionTtlInSeconds: 600,

      // Auto-prepare the agent
      autoPrepare: true,

      // =====================================================================
      // Action Groups (Tool Definitions)
      //
      // Note: This uses CfnAgent (L1 construct) - a direct CloudFormation mapping.
      // We still have to understand the raw AWS API structure.
      // True CDK power would be L2/L3 constructs with methods like addTool().
      //
      // The TypeScript benefit here is type checking on the nested structure,
      // not high-level abstractions. It's "CloudFormation in TypeScript."
      // =====================================================================
      actionGroups: [
        this.buildActionGroup(toolSchema, toolHandler.functionArn),
      ],
    })

    // =========================================================================
    // Create Agent Alias
    //
    // Simplified construct with typed properties.
    // =========================================================================

    this.agentAlias = new bedrock.CfnAgentAlias(this, 'TestAlias', {
      agentId: this.agent.attrAgentId,
      agentAliasName: 'test-alias',
      description: 'Test alias for the CDK-defined agent',
    })

    // Ensure alias waits for agent to be fully created
    this.agentAlias.addDependency(this.agent)

    // =========================================================================
    // Outputs
    //
    // CfnOutput provides type safety and consistent CloudFormation outputs.
    // =========================================================================

    new cdk.CfnOutput(this, 'AgentId', {
      value: this.agent.attrAgentId,
      description: 'ID of the Bedrock agent',
    })

    new cdk.CfnOutput(this, 'AgentArn', {
      value: this.agent.attrAgentArn,
      description: 'ARN of the Bedrock agent',
    })

    new cdk.CfnOutput(this, 'ToolHandlerArn', {
      value: toolHandler.functionArn,
      description: 'ARN of the Lambda function that handles tool invocations',
    })

    new cdk.CfnOutput(this, 'AgentAliasId', {
      value: this.agentAlias.attrAgentAliasId,
      description: 'ID of the agent alias',
    })

    new cdk.CfnOutput(this, 'AgentAliasArn', {
      value: this.agentAlias.attrAgentAliasArn,
      description: 'ARN of the agent alias',
    })
  }

  /**
   * Build an action group from the shared tool schema.
   *
   * This helper method demonstrates how to use TypeScript
   * to transform and validate configuration. In OpenTofu, you'd have to
   * do this with complex HCL expressions or external scripts.
   *
   * @param schema - The tool schema from shared/tool-schema.json
   * @param lambdaArn - ARN of the Lambda function to handle tool invocations
   * @returns A properly formatted action group for Bedrock
   */
  private buildActionGroup(
    schema: ToolSchema,
    lambdaArn: string,
  ): bedrock.CfnAgent.AgentActionGroupProperty {
    // TypeScript validates the required structure during synthesis.
    // If AgentActionGroupProperty changes in a CDK update, this code will
    // fail to compile until we fix it. OpenTofu would silently accept
    // invalid schemas.

    // Build parameters object with type-safe structure
    const parameters: Record<string, bedrock.CfnAgent.ParameterDetailProperty> =
      {}

    // Transform each parameter from our schema format to Bedrock's format
    for (const [paramName, paramDef] of Object.entries(
      schema.parameters.properties,
    )) {
      parameters[paramName] = {
        type: paramDef.type.toLowerCase(), // Bedrock expects lowercase types: string, integer, boolean, array, number
        description: paramDef.description,
        required: schema.parameters.required.includes(paramName),
      }
    }

    return {
      actionGroupName: 'search-documents',
      description: 'Search through documents in the S3 bucket',

      // =====================================================================
      // Action group executor - Lambda function
      //
      // Configures the Lambda function that will process tool invocations
      // for this specific action group.
      // =====================================================================
      actionGroupExecutor: {
        lambda: lambdaArn,
      },

      // Function schema with the tool definition
      // This is defined as a TypeScript object, avoiding escaped JSON strings.
      functionSchema: {
        functions: [
          {
            name: schema.name,
            description: schema.description,
            parameters,
          },
        ],
      },
    }
  }
}
