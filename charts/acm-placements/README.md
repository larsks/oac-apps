<!-- Chart values documentation: docs/contributing/chart-values-documentation.md -->

# acm-placements

ACM Placement definitions for managed cluster targeting

## Values

### Installation

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| namespace | string | `"openshift-gitops"` | Namespace where the acm-placements resources are created. |

### Configuration

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| placements | list | `[]` | Placements setting for acm placements. |
