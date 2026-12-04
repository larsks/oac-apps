<!-- Chart values documentation: docs/contributing/chart-values-documentation.md -->

# platform-hardening

Registry allowlist and system use notice

Registry allowlist: closes ocp4 allowed-registries,
allowed-registries-for-import and reject-unsigned-images-by-default.
The last one only checks that policy.json defaults to reject; pulls are
restricted by REGISTRY, not verified by signature (outside the release
payload). Say so in the SSP.
There is no default list on purpose. A registry missing from it means
ImagePullBackOff on the next pull, so build the list from an inventory of
every image reference on the cluster. Running pods are not enough: also
check scaled-down workloads, CronJobs, CatalogSources, CSV relatedImages,
ImageStreams and BuildConfig bases.
Hosted clusters: leave this off. Their image config is
HostedCluster.spec.configuration.image on the hub (hosted-cluster chart).

## Values

### Image config

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| imageConfig | object | See the individual settings below. | Settings for image config. |
| imageConfig.enabled | bool | `false` | Whether image config is enabled. |
| imageConfig.allowedRegistries | list | `[]` | Allowed registries setting for image config. |
| imageConfig.allowedRegistriesForImport | list | `[]` | Allowed registries for import setting for image config. |
| imageConfig.samplesRegistry | string | `""` | With samplesRegistry empty, the samples operator creates imagestreams only if allowedRegistries holds both registry.redhat.io and a bare quay.io; otherwise openshift-samples goes Degraded (GlobalImageStreamConfigRegistryMismatch). Naming a listed registry here passes that check without allowing all of quay.io. The operator then rewrites every sample pull spec from docker.io, registry.redhat.io, registry.access.redhat.com and quay.io to it. |

### Api server audit

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| apiServerAudit | object | See the individual settings below. | API server audit profile (800-53 AU-2, AU-3, AU-12): closes audit-profile-set. WriteRequestBodies logs the request and response of every write, except for Secrets, service account tokens, token reviews, OAuth clients, routes and MachineConfigs, which stay at Metadata (OpenShift's policy, checked on nist-dev-infra 2026-10-26). Secret values stay out of the log; the bodies of other writes, ConfigMaps included, do not. Changing it rolls the kube-apiservers, one control-plane node at a time.  Hosted clusters: leave this off. Their audit profile is HostedCluster.spec.configuration.apiServer.audit on the hub. |
| apiServerAudit.enabled | bool | `false` | Whether api server audit is enabled. |
| apiServerAudit.profile | string | `"WriteRequestBodies"` | Profile setting for api server audit. |

### System use notice

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| systemUseNotice | object | See the individual settings below. | System use notification (800-53 AC-8): closes banner-or-login-template-set and openshift-motd-exists. The wording must come from the organisation's legal or compliance office and match every other login point; there is no default. The check looks for a ConsoleNotification with exactly this name, so do not rename it. |
| systemUseNotice.enabled | bool | `false` | Whether system use notice is enabled. |
| systemUseNotice.bannerName | string | `"classification-banner"` | Banner name setting for system use notice. |
| systemUseNotice.banner | string | `""` | One line, shown at the top of the console. |
| systemUseNotice.color | string | `"#ffffff"` | Color setting for system use notice. |
| systemUseNotice.backgroundColor | string | `"#8a1c1c"` | Background color setting for system use notice. |
| systemUseNotice.motd | string | `""` | Full text, shown by `oc login`. |

### Route annotations

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| routeAnnotations | object | See the individual settings below. | Route annotations (800-53 SC-5, SC-7): close ocp4 routes-rate-limit and, where set, route-ip-whitelist, on every route outside openshift-* and kube-*. Operators own most such routes (HyperShift, ACS, multicluster-engine), so instead of Route manifests these are ACM policies that merge the annotations in (musthave) and put them back if an operator drops them. Replaces route-rate-limits.sh. Hub only: enable it in the hub's values and list the managed clusters by name.  The rate limits are per source IP, TCP-level, so they also work on passthrough routes. An allowlist needs the source ranges people reach the cluster from; a wrong one locks everyone out, so it is per cluster. |
| routeAnnotations.enabled | bool | `false` | Routes generated from an Ingress are annotated through their Ingress, not directly: OpenShift's ingress-to-route-controller keeps such a route's annotations equal to the Ingress's, so a policy cannot hold anything else on the route itself. Ingresses outside openshift-* and kube-* are therefore covered too, whether or not they generate a route today. |
| routeAnnotations.policyNamespace | string | `"open-cluster-management-global-set"` | A namespace with a ManagedClusterSetBinding for clusterSet. ACM makes open-cluster-management-global-set with one for global. |
| routeAnnotations.clusterSet | string | `"global"` | ACM ManagedClusterSet the cluster belongs to. |
| routeAnnotations.rateLimit | object | See the individual settings below. | Settings for rate limit. |
| routeAnnotations.rateLimit.clusters | list | `[]` | List of clusters used by the chart. |
| routeAnnotations.rateLimit.concurrentTcp | int | `100` | Concurrent tcp setting for rate limit. |
| routeAnnotations.rateLimit.rateTcp | int | `100` | Rate tcp setting for rate limit. |
| routeAnnotations.ipAllowlists | object | `{}` | Named groups, each a policy route-allowlist-<group>. ACM limits the policy namespace plus name to 62 characters, so keep the group short.   ipAllowlists:     vpn:       clusters: [compliant-dev-workload0]       cidrs: 10.20.0.0/16        # space-separated |
