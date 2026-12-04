<!-- Chart values documentation: docs/contributing/chart-values-documentation.md -->

# portworx

Install Portworx CSI driver on OpenShift

## Values

### Installation

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| namespace | string | `"portworx"` | Namespace where the portworx resources are created. |
| operatorgroup | object | See the individual settings below. | Settings for operatorgroup. |
| operatorgroup.targetNamespaces | bool | `true` | Whether the OperatorGroup targets its own namespace or all namespaces. |
| subscription | object | See the individual settings below. | Settings for subscription. |
| subscription.channel | string | `"stable"` | OLM update channel for the operator subscription. |
| subscription.name | string | `"portworx-certified"` | Name of the operator Subscription. |
| subscription.source | string | `"certified-operators"` | OLM catalog source that provides the operator. |
| subscription.sourceNamespace | string | `"openshift-marketplace"` | Namespace containing the OLM catalog source. |
| subscription.installPlanApproval | string | `"Automatic"` | Whether OLM installs operator upgrades automatically or waits for approval. |

### External secret

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| externalSecret | object | See the individual settings below. | Settings for external secret. |
| externalSecret.secretStore | string | `"aws-secrets-manager"` | ClusterSecretStore that holds the external secret. |
| externalSecret.remoteKey | string | `""` | Secrets Manager key holding the external secret value. |

### Portworx

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| portworx | object | See the individual settings below. | Settings for portworx. |
| portworx.is_default_storage_class | bool | `true` | Whether is default storage class is enabled for portworx. |
| portworx.nfs_server | string | `"nfs-server"` | Nfs server setting for portworx. |
| portworx.nfs_policy | string | `"export-policy"` | Nfs policy setting for portworx. |
| portworx.tls | bool | `false` | NFS over TLS (RFC 9289): adds xprtsec=tls to the mount options and uses nfs_tls_policy, the realm's TLS export policy, in place of nfs_policy. For compliant clusters. Run tlshd on every node that mounts storage, or every mount fails. Do not mix TLS and cleartext volumes on one cluster: a node with a cleartext mount to the FlashBlade reuses that session for later TLS mounts, and they fail. |
| portworx.nfs_tls_policy | string | `"export-policy-tls"` | Nfs tls policy setting for portworx. |
| portworx.snapshot_directory | string | `"true"` | as today. quoted, a bare bool renders empty |
| portworx.dashboard | object | See the individual settings below. | What the RHOAI dashboard shows for this storage class. |
| portworx.dashboard.display_name | string | `"pure-fb-nfsv4"` | Display name setting for dashboard. |
| portworx.dashboard.last_modified | string | `"2026-09-17T00:00:00Z"` | Last modified setting for dashboard. |
| portworx.dashboard.access_modes | object | See the individual settings below. | Settings for access modes. |
| portworx.dashboard.access_modes.ReadWriteOnce | bool | `true` | Whether read write once is enabled for access modes. |
| portworx.dashboard.access_modes.ReadWriteMany | bool | `true` | Whether read write many is enabled for access modes. |
| portworx.dashboard.access_modes.ReadOnlyMany | bool | `false` | Whether read only many is enabled for access modes. |
| portworx.dashboard.access_modes.ReadWriteOncePod | bool | `false` | Whether read write once pod is enabled for access modes. |
| portworx.tolerations | list | See the individual settings below. | Settings for tolerations. |

### Network

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| network | object | See the individual settings below. | Settings for network. |
| network.cidr | string | `""` | CIDR assigned to network. |
| network.range | object | See the individual settings below. | Settings for range. |
| network.range.start | string | `""` | First address in the range allocation range. |
| network.range.end | string | `""` | Last address in the range allocation range. |
| network.routes | list | `[]` | Routes setting for network. |

### Configuration

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| nodes | list | `[]` | Nodes setting for portworx. |
