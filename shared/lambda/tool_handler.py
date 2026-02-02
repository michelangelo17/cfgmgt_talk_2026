"""
Shared Lambda handler for Bedrock Agent tool invocations.

This exact file is deployed by BOTH the HCL and CDK agents:
  - tofu/agent-hcl/action-group.tf references ../../shared/lambda/
  - cdk/lib/agent-stack.ts references ../shared/lambda/

The business logic doesn't care which IaC tool deployed it.
(Returns simulated results - a real implementation would query S3.)
"""

import json


def handler(event, context):
    """
    Handle tool invocations from the Bedrock Agent.
    
    In a real app, this would query S3, a database, or external APIs.
    For the demo, we return simulated search results.
    """
    print(f"Received event: {json.dumps(event)}")
    
    # Parse the action group invocation
    action_group = event.get('actionGroup', '')
    function_name = event.get('function', '')
    parameters = event.get('parameters', [])
    
    # Extract query parameter
    query = next((p['value'] for p in parameters if p['name'] == 'query'), '')
    max_results = int(next((p['value'] for p in parameters if p['name'] == 'max_results'), 5))
    
    # Simulate search results (in reality, this would search S3/OpenSearch/etc.)
    results = [
        {"title": "Document 1", "excerpt": f"Content matching '{query}'..."},
        {"title": "Document 2", "excerpt": f"Another result for '{query}'..."},
        {"title": "Document 3", "excerpt": f"More information about '{query}'..."},
    ][:max_results]
    
    # Return in the format Bedrock expects
    return {
        'messageVersion': '1.0',
        'response': {
            'actionGroup': action_group,
            'function': function_name,
            'functionResponse': {
                'responseBody': {
                    'TEXT': {
                        'body': json.dumps(results)
                    }
                }
            }
        }
    }
