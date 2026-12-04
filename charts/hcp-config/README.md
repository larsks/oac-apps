<!-- Chart values documentation: docs/contributing/chart-values-documentation.md -->

# hcp-config

Install some support resources for hosted cluster deployment.

## Values

### Ingress controller

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| ingressController | object | See the individual settings below. | Settings for ingress controller. |
| ingressController.enabled | bool | `false` | Whether ingress controller is enabled. |
| ingressController.domain | string | `""` | Domain setting for ingress controller. |
| ingressController.replicas | int | `2` | Number of ingress controller replicas. |
| ingressController.addresses | list | `[]` | Addresses for the MetalLB pool that pins the dedicated router's LoadBalancer service (see templates/ingress-addresspool.yaml). Required when enabled. Accepts any MetalLB address form (CIDR or range), e.g. ["10.20.3.10/32"]. |
| ingressController.wildcardPolicy | string | `""` | Set to "WildcardsAllowed" to allow wildcard routes on the hosted-clusters IngressController. Omit or leave empty to use the default ("WildcardsDisallowed"). |

### Ssh key

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| sshKey | object | See the individual settings below. | Settings for ssh key. |
| sshKey.aws_secret_name | string | `""` | Secrets Manager key holding the SSH key. |

### Configuration

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| hypervisorClusters | list | `[]` | Hypervisor clusters setting for hcp config. |

### Metrics set

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| metricsSet | object | See the individual settings below. | Instructs hypershift operator to collect metrics of all control plane components of a hosted cluster |
| metricsSet.enabled | bool | `true` | Whether metrics set is enabled. |
