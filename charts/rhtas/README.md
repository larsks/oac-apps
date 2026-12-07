# rhtas

![Version: 0.1.0](https://img.shields.io/badge/Version-0.1.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square)

Install Red Hat Trusted Artifact Signer (Sigstore)

## Requirements

| Repository | Name | Version |
|------------|------|---------|
| file://../operator-library | operator-library | 0.1.0 |

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| enabled | bool | `false` |  |
| namespace | string | `"openshift-operators"` |  |
| subscription.channel | string | `"stable"` |  |
| subscription.name | string | `"rhtas-operator"` |  |
| subscription.source | string | `"redhat-operators"` |  |
| subscription.sourceNamespace | string | `"openshift-marketplace"` |  |
| subscription.installPlanApproval | string | `"Automatic"` |  |
| securesign.namespace | string | `"trusted-artifact-signer"` |  |
| securesign.name | string | `"securesign"` |  |
| securesign.oidc | object | `{"clientID":"sigstore","issuer":"","type":"kubernetes"}` | audience to match. |
| securesign.storage.trillian.name | string | `"trillian-mysql"` |  |
| securesign.storage.trillian.size | string | `"5Gi"` |  |
| securesign.storage.trillian.accessModes[0] | string | `"ReadWriteOnce"` |  |
| securesign.storage.trillian.retain | bool | `true` |  |
| securesign.storage.trillian.storageClass | string | `""` |  |
| securesign.storage.rekor.name | string | `"rekor-securesign-pvc"` |  |
| securesign.storage.rekor.size | string | `"5Gi"` |  |
| securesign.storage.rekor.accessModes[0] | string | `"ReadWriteOnce"` |  |
| securesign.storage.rekor.retain | bool | `true` |  |
| securesign.storage.rekor.storageClass | string | `""` |  |
| securesign.storage.tuf.name | string | `"tuf"` |  |
| securesign.storage.tuf.size | string | `"100Mi"` |  |
| securesign.storage.tuf.accessModes[0] | string | `"ReadWriteOnce"` |  |
| securesign.storage.tuf.retain | bool | `true` |  |
| securesign.storage.tuf.storageClass | string | `""` |  |
| securesign.organizationName | string | `"Massachusetts Open Cloud"` |  |
