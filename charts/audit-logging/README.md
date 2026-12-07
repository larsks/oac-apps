<!-- Chart values documentation: docs/contributing/chart-values-documentation.md -->

# audit-logging

Keep API audit logs off the masters, in a LokiStack on S3 (NIST 800-53 AU-4, AU-9, AU-11)

## Values

### Logging

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| logging | object | See the individual settings below. | Settings for logging. |
| logging.namespace | string | `"openshift-logging"` | Namespace where the audit-logging resources are created. |
| logging.subscription | object | See the individual settings below. | Settings for subscription. |
| logging.subscription.channel | string | `"stable-6.6"` | OLM update channel for the operator subscription. |
| logging.subscription.name | string | `"cluster-logging"` | Name of the operator Subscription. |
| logging.subscription.source | string | `"redhat-operators"` | OLM catalog source that provides the operator. |
| logging.subscription.sourceNamespace | string | `"openshift-marketplace"` | Namespace containing the OLM catalog source. |
| logging.subscription.installPlanApproval | string | `"Automatic"` | Whether OLM installs operator upgrades automatically or waits for approval. |

### Loki

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| loki | object | See the individual settings below. | Settings for loki. |
| loki.enabled | bool | `true` | False on a managed cluster that forwards to its hub: no Loki operator, LokiStack or bucket, and forwarder.remote.url is required. |
| loki.namespace | string | `"openshift-operators-redhat"` | Namespace where the audit-logging resources are created. |
| loki.subscription | object | See the individual settings below. | Settings for subscription. |
| loki.subscription.channel | string | `"stable-6.6"` | OLM update channel for the operator subscription. |
| loki.subscription.name | string | `"loki-operator"` | Name of the operator Subscription. |
| loki.subscription.source | string | `"redhat-operators"` | OLM catalog source that provides the operator. |
| loki.subscription.sourceNamespace | string | `"openshift-marketplace"` | Namespace containing the OLM catalog source. |
| loki.subscription.installPlanApproval | string | `"Automatic"` | Whether OLM installs operator upgrades automatically or waits for approval. |
| loki.name | string | `"logging-loki"` | Name of loki. |
| loki.size | string | `"1x.extra-small"` | 1x.extra-small suits a test hub; 1x.small and up for production. |
| loki.storageClassName | string | `""` | Ingester WAL and index caches need PVCs. Required: the LokiStack API does not fall back to the default class. |
| loki.schemaEffectiveDate | string | `"2026-10-22"` | Schema start date. Set once, at install, and never change it. |
| loki.retentionDays | int | `90` | Number of days loki retains data. |
| loki.tenantLimits | object | `{}` | Per-tenant limits (LokiStack spec.limits.tenants), by tenant name: application, infrastructure, audit. Empty keeps the size's defaults (for 1x.extra-small: 4 MB/s, 6 MB burst, 256 kB lines). A batch bigger than the burst is refused every time it is retried. |
| loki.storage | object | See the individual settings below. | Settings for storage. |
| loki.storage.bucketClassName | string | `"fb-bucket"` | A bucket from the cluster's COSI driver. |
| loki.storage.bucketAccessClassName | string | `"fb-access-rw"` | COSI BucketAccessClass used by storage. |
| loki.storage.secretName | string | `"logging-loki-s3"` | Name of the Kubernetes Secret holding storage credentials. |
| loki.storage.caConfigMap | string | `""` | ConfigMap in the logging namespace with the S3 endpoint's CA under service-ca.crt, when the endpoint's certificate is not publicly trusted. Empty for none. |

### Forwarder

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| forwarder | object | See the individual settings below. | Settings for forwarder. |
| forwarder.clusterAudit | bool | `true` | The cluster's own API audit logs (kube, openshift, oauth API servers) and node auditd logs. |
| forwarder.hostedControlPlanes | bool | `false` | Hub only: the hosted API servers' audit-logs sidecars in clusters-*. |
| forwarder.applicationLogs | bool | `false` | Workload logs (application tenant) into this cluster's own LokiStack. Needs loki.enabled. Set the retention in loki.tenantLimits. |
| forwarder.infrastructureLogs | bool | `false` | Node and platform logs (infrastructure tenant) into this cluster's own LokiStack. Needs loki.enabled. Set the retention in loki.tenantLimits. |
| forwarder.deliveryMode | string | `"AtLeastOnce"` | AtLeastOnce: the collector buffers on the node's disk while Loki is unreachable, and resends. AtMostOnce drops what it cannot send. |
| forwarder.collectorTolerations | list | `[{"effect":"NoSchedule","key":"node-role.kubernetes.io/master","operator":"Exists"},{"effect":"NoSchedule","key":"node.kubernetes.io/disk-pressure","operator":"Exists"},{"effect":"NoSchedule","key":"nvidia.com/gpu.product","operator":"Exists"}]` | The collector DaemonSet's tolerations. Setting this replaces the operator's defaults, so master and disk-pressure are repeated; the third is NFD's per-card GPU taint (nvidia.com/gpu.product=<model>:NoSchedule, nfd-operator chart), matched on the key so any card model counts.  The collector is what ships /var/log/audit/audit.log. Without this it is repelled from tainted GPU nodes and audit collection stops there with no error anywhere, which is the worst way for an audit control to fail (MOC-issues #858, 800-171 3.3.1). A toleration for a taint no node carries does nothing, so this is safe on clusters without the taint. |
| forwarder.remote | object | See the individual settings below. | Settings for remote. |
| forwarder.remote.url | string | `""` | The hub LokiStack gateway's audit tenant, e.g. https://logging-loki-openshift-logging.apps.<hub domain>/api/logs/v1/audit |
| forwarder.remote.hubIngressCA | bool | `true` | Trust only the hub's ingress CA, as the audit-writers policy copies it. Right for a hub with the ingress operator's self-signed certificate. Turn it off once the hub's apps certificate is publicly trusted: the copy is then the chain without its root, which the collector cannot verify, and system trust already covers it. |

### Audit writers

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| auditWriters | object | See the individual settings below. | Hub side: the managed clusters that forward to this LokiStack. Each gets a service account here that may write only the audit tenant. An ACM policy copies its token, and the hub's ingress CA (the gateway route's issuer), into a Secret of this name in the cluster's logging namespace. |
| auditWriters.clusters | list | `[]` | Names of ACM managed clusters, in `clusterSet`, that forward audit logs to this hub's LokiStack. Each gets a service account with write access to the audit tenant, and an ACM policy copies its token and the hub ingress CA into the cluster's logging namespace. |
| auditWriters.clusterSet | string | `"default"` | ACM ManagedClusterSet the cluster belongs to. |
| auditWriters.secretName | string | `"hub-loki-audit-writer"` | Name of the Kubernetes Secret holding audit writers credentials. |
