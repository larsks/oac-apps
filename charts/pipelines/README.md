# pipelines

![Version: 0.1.0](https://img.shields.io/badge/Version-0.1.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square)

Install the OpenShift Pipelines operator (Tekton)

## Requirements

| Repository | Name | Version |
|------------|------|---------|
| file://../operator-library | operator-library | 0.1.0 |

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| enabled | bool | `false` |  |
| namespace | string | `"openshift-operators"` |  |
| subscription.channel | string | `"latest"` |  |
| subscription.name | string | `"openshift-pipelines-operator-rh"` |  |
| subscription.source | string | `"redhat-operators"` |  |
| subscription.sourceNamespace | string | `"openshift-marketplace"` |  |
| subscription.installPlanApproval | string | `"Automatic"` |  |
| chains.enabled | bool | `false` |  |
| chains.fulcioURL | string | `""` |  |
| chains.rekorURL | string | `""` |  |
| chains.tufURL | string | `""` |  |
| chains.oidcIssuer | string | `""` |  |
| chains.tokenFile | string | `"/var/run/sigstore/cosign/oidc-token"` |  |
| chains.targetNamespace | string | `"openshift-pipelines"` |  |
