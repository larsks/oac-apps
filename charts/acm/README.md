<!-- Chart values documentation: docs/contributing/chart-values-documentation.md -->

# acm

Advanced Cluster Management

## Values

### Installation

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| namespace | string | `"open-cluster-management"` | Namespace where the acm resources are created. |
| operatorgroup | object | See the individual settings below. | Settings for operatorgroup. |
| operatorgroup.targetNamespaces | bool | `true` | Whether the OperatorGroup targets its own namespace or all namespaces. |
| subscription | object | See the individual settings below. | Settings for subscription. |
| subscription.channel | string | `"release-2.17"` | OLM update channel for the operator subscription. |
| subscription.name | string | `"advanced-cluster-management"` | Name of the operator Subscription. |
| subscription.source | string | `"redhat-operators"` | OLM catalog source that provides the operator. |
| subscription.sourceNamespace | string | `"openshift-marketplace"` | Namespace containing the OLM catalog source. |
| subscription.installPlanApproval | string | `"Automatic"` | Whether OLM installs operator upgrades automatically or waits for approval. |

### Multi cluster hub

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| multiClusterHub | object | See the individual settings below. | Settings for multi cluster hub. |
| multiClusterHub.availabilityConfig | string | `"Basic"` | Availability config setting for multi cluster hub. |

### Cim

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| cim | object | See the individual settings below. | Settings for cim. |
| cim.enabled | bool | `false` | Whether cim is enabled. |
| cim.agentservice_database_size | string | `"100Gi"` | Agentservice database size setting for cim. |
| cim.agentservice_filesystem_size | string | `"500Gi"` | Agentservice filesystem size setting for cim. |
| cim.agentservice_image_size | string | `"200Gi"` | Agentservice image size setting for cim. |
| cim.pull_secret_name | string | `"pull-secret"` | Pull secret name setting for cim. |
| cim.location | string | `"DataCenter"` | Location setting for cim. |
| cim.inventory_namespace | string | `"hardware-inventory"` | Inventory namespace setting for cim. |
| cim.inventory_name | string | `"hardware-inventory"` | Inventory name setting for cim. |
| cim.additionalNTPSources | list | See the individual settings below. | Settings for additional ntpsources. |
| cim.kernelArguments | list | `[]` | Extra kernel arguments for the discovery image, e.g. [{operation: append, value: fips=1}]. |

### Configuration

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| guardrails | object | `{}` | NetworkPolicies and quotas for ACM's namespaces on the hub, including the ones ACM creates itself (open-cluster-management-agent-addon and others), keyed by namespace. Settings are described in charts/namespace-guardrails/templates/_guardrails.tpl. |
