<!-- Chart values documentation: docs/contributing/chart-values-documentation.md -->

# lvmcluster

Deploy an lvmcluster storage pool

## Values

### Installation

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| namespace | string | `"openshift-storage"` | Namespace where the lvmcluster resources are created. |
| namespaceLabels | object | See the individual settings below. | These operators ship ServiceMonitors written for platform monitoring, so the platform Prometheus must be allowed to read this namespace or the metrics are collected nowhere (MOC-issues #834). |
| namespaceLabels."openshift.io/cluster-monitoring" | string | `"true"` | Allow the platform Prometheus to read this namespace so ServiceMonitors are collected. |
| operatorgroup | object | See the individual settings below. | Settings for operatorgroup. |
| operatorgroup.targetNamespaces | bool | `true` | Whether the OperatorGroup targets its own namespace or all namespaces. |
| subscription | object | See the individual settings below. | Settings for subscription. |
| subscription.name | string | `"lvms-operator"` | Name of the operator Subscription. |
| subscription.installPlanApproval | string | `"Automatic"` | Whether OLM installs operator upgrades automatically or waits for approval. |
| subscription.source | string | `"redhat-operators"` | OLM catalog source that provides the operator. |
| subscription.sourceNamespace | string | `"openshift-marketplace"` | Namespace containing the OLM catalog source. |
| subscription.channel | string | `"stable-4.21"` | OLM update channel for the operator subscription. |

### Volumegroup

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| volumegroup | object | See the individual settings below. | Settings for volumegroup. |
| volumegroup.name | string | `"vg0"` | Name of the LVM volume group. |
| volumegroup.fstype | string | `"ext4"` | Filesystem type for the volume group. |
| volumegroup.is_default | bool | `false` | When true, the generated StorageClass is marked as the cluster default (storageclass.kubernetes.io/is-default-class). Leave false to avoid conflicting with another default StorageClass. |
| volumegroup.forceWipe | bool | `false` | Whether to wipe existing signatures on the selected devices. |
| volumegroup.pool | object | See the individual settings below. | Settings for pool. |
| volumegroup.pool.name | string | `"pool0"` | Name of pool. |
| volumegroup.pool.sizePercent | int | `90` | Size percent setting for pool. |
| volumegroup.pool.overprovisionRatio | int | `10` | Overprovision ratio setting for pool. |
| volumegroup.pool.chunkSize | string | `"128Ki"` | Chunk size setting for pool. |
| volumegroup.pool.chunkSizeCalculationPolicy | string | `"Static"` | Chunk size calculation policy setting for pool. |
| volumegroup.nodeSelector | object | See the individual settings below. | Settings for node selector. |
| volumegroup.nodeSelector.nodeSelectorTerms | list | See the individual settings below. | Settings for node selector terms. |
