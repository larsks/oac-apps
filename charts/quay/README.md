<!-- Chart values documentation: docs/contributing/chart-values-documentation.md -->

# quay

Install Red Hat Quay as a registry for the compliant clusters

Red Hat Quay runs on compliant hubs as a registry the clusters can pull from
without reaching the Internet (MOC-issues #812). It is off by default: the
ApplicationSet is gated on a compliant hub, and `enabled` gates it again. Quay
is a large install -- an operator, a registry, two PostgreSQL instances and
Clair -- and should not arrive on a hub by accident.

## Values

### Installation

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| enabled | bool | `false` | Whether to deploy Quay on this hub. Off by default because Quay is a large install and the ApplicationSet is gated separately. |
| namespace | string | `"quay"` | Namespace where the Quay operator and registry are installed. |
| namespaceLabels | object | See the individual settings below. | Quay ships ServiceMonitors written for platform monitoring, so the platform Prometheus must be allowed to read this namespace or the metrics are collected nowhere (MOC-issues #834). |
| namespaceLabels."openshift.io/cluster-monitoring" | string | `"true"` | Allow the platform Prometheus to read this namespace so Quay's ServiceMonitors are scraped. |
| operatorgroup.targetNamespaces | bool | `true` | Whether the OperatorGroup targets only its own namespace, matching Quay's namespace-scoped install. |
| subscription | object | See the individual settings below. | quay-operator 5.0.0 on the stable-5.0 channel declares features.operators.openshift.io/fips-compliant=true, which is what MOC-issues #812 asks for. It also declares disconnected and proxy-aware. |
| subscription.channel | string | `"stable-5.0"` | OLM channel for the Quay operator; stable-5.0 is the FIPS-compliant 5.0 line. |
| subscription.name | string | `"quay-operator"` | Name of the Quay operator Subscription. |
| subscription.source | string | `"redhat-operators"` | OLM catalog source that provides the Quay operator. |
| subscription.sourceNamespace | string | `"openshift-marketplace"` | Namespace containing the catalog source. |
| subscription.installPlanApproval | string | `"Automatic"` | Whether OLM installs operator upgrades automatically or waits for approval. |

### Registry

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| registry | object | See the individual settings below. | The Quay registry instance, its storage, identity provider, and operator-managed components. |
| registry.name | string | `"moc-quay"` | Name of the Quay registry and prefix for the resources the operator creates. |
| registry.storage | object | See the individual settings below. | Object storage is deliberately unmanaged. The operator's managed objectstorage component wants ODF/NooBaa, which this cluster does not run; instead Quay is pointed at the FlashBlade through the in-cluster object-storage-proxy, the same S3 endpoint LokiStack and ACM observability already use. |
| registry.storage.bucketClassName | string | `"fb-bucket"` | COSI BucketClass used to provision the registry's object-storage bucket. |
| registry.storage.bucketAccessClassName | string | `"fb-access-rw"` | COSI BucketAccessClass used to request access to that bucket. |
| registry.storage.configBundleSecret | string | `"quay-config-bundle"` | The config bundle the operator reads. Built by External Secrets from the credentials COSI writes, so no key is ever committed. |
| registry.storage.port | int | `443` | Quay's RadosGWStorage driver speaks plain S3 against a named host, which is what the proxy serves. The endpoint's certificate comes from letsencrypt-prod-dns01, so it is publicly trusted and Quay needs no extra CA. |
| registry.storage.isSecure | bool | `true` | Whether Quay connects to object storage over TLS. |
| registry.storage.storagePath | string | `"/quay"` | Object-storage path prefix where Quay stores registry blobs. |
| registry.hostname | string | `""` | The hostname Quay serves on, and the host the operator gives its Route. Empty means the operator derives one, which is how you end up with moc-quay-quay-quay.apps...: the registry name, the component suffix the operator appends, and the namespace, all of which happen to contain "quay". Setting this is cosmetic but it is a name people type for years. Anything under the cluster's .apps domain resolves on the wildcard and is covered by the wildcard certificate, so a short name needs no DNS or TLS work. |
| registry.createPrivateRepoOnPush | bool | `true` | Whether a repository created by a push starts private. Quay's default is true; left unset this chart keeps it, so nothing changes for a registry that has not asked.  Setting it false suits a registry whose whole job is letting clusters pull without reaching the Internet: no pull secret has to be wired into every consuming chart, and repinning an image at this registry becomes a one-line change rather than a credential to distribute and rotate. What it gives up is that anything pushed is readable by anyone who can reach the registry, so the network boundary is doing the access control -- here that is the management VPN and an internal address. A registry on a different footing should leave this alone and wire up read-only robots. |
| registry.featureProxyStorage | bool | `true` | Serve blob downloads through Quay instead of redirecting clients to a pre-signed object-storage URL. On by default here because the redirect cannot work in this topology: the S3 endpoint is the object-storage-proxy Service's pinned ClusterIP, which only resolves and routes inside a cluster. A client outside one follows the redirect and times out against 172.30.0.53. Pushes are unaffected -- those go through Quay already -- so the symptom is a registry that accepts images and cannot serve them. The cost is that blob traffic crosses quay-app rather than going straight to storage, so it is CPU and bandwidth on those pods. |
| registry.oidc | object | See the individual settings below. | Log in through MOC SSO instead of local accounts (MOC-issues #846).  Off by default: it needs a Keycloak client to exist first, and a cluster that has not got one would render a config Quay refuses to start with.  No SUPER_USERS is declared, on purpose. Everyone who logs in gets their own namespace and can push to it, and nobody is an administrator. Who should be -- a list of usernames, a Keycloak group if Quay will take one, or nobody with access managed per-organization -- is a question for whoever owns the production registry, and leaving it open costs nothing here. Adding superusers later changes this file and nothing else. |
| registry.oidc.enabled | bool | `false` | Whether Quay authenticates through MOC SSO (Keycloak) instead of local accounts. |
| registry.oidc.issuer | string | `""` | The realm's issuer URL, with the trailing slash Quay expects. |
| registry.oidc.clientSecretRemoteKey | string | `""` | Secrets Manager key holding {client_id, client_secret}, written by the client in CCI-MOC/moc-keycloak. |
| registry.oidc.clientSecretStore | string | `"aws-secrets-manager"` | The ClusterSecretStore that reads Secrets Manager. |
| registry.featureUserInitialize | bool | `false` | Bootstrap only, and off. With no users in the database Quay's /api/v1/user/initialize creates the first account and hands back a token, which is the only way in without a browser. It refuses as soon as any user exists, so it cannot be used twice, but it has no business being on in a steady state. Turn it on to make the first account, then turn it off in the same values file. The end state for a registry these clusters depend on is Keycloak, not local accounts. |
| registry.components | object | See the individual settings below. | Every component is listed, including the ones left managed. The operator does not fill in what the list omits -- an absent component is reported "not managed by the operator" and nothing is deployed for it -- so a short list silently produces a registry with no database and no route. |
| registry.components.quay | bool | `true` | The registry, its database, its cache and its route. Managed means the operator sizes and upgrades them; taking any over means owning a Postgres major-version upgrade by hand. |
| registry.components.postgres | bool | `true` | Whether the operator manages the registry's PostgreSQL database. |
| registry.components.redis | bool | `true` | Whether the operator manages the registry's Redis cache. |
| registry.components.route | bool | `true` | Whether the operator creates and manages the registry's OpenShift Route. |
| registry.components.cache | bool | `true` | The operator adds this one itself if the list omits it, which shows up as permanent Argo drift on a resource nobody has touched. Declared so git and the cluster agree. |
| registry.components.tls | bool | `true` | Managed TLS gives the Route the operator's own generated certificate. This cluster has cert-manager and a Let's Encrypt issuer, so a publicly trusted certificate through the config bundle is a sensible follow-up, but it is not what blocks a working registry. |
| registry.components.clair | bool | `true` | Clair is the container scanner MOC-issues #812 calls out. It duplicates some of what ACS Scanner V4 already does centrally, so this is a deliberate choice rather than a default worth keeping unexamined. |
| registry.components.clairpostgres | bool | `true` | Whether the operator manages Clair's PostgreSQL database. |
| registry.components.objectstorage | bool | `false` | Object storage is the FlashBlade's, reached through the in-cluster proxy. Managed would make the operator install ODF/NooBaa. |
| registry.components.mirror | bool | `false` | Nothing mirrors into this registry yet. |
| registry.components.horizontalpodautoscaler | bool | `false` | Load is a handful of pulls, not a reason to autoscale. |
| registry.components.monitoring | bool | `false` | Off, and not by preference. Quay's monitoring component requires the operator to be installed in AllNamespaces mode; this chart gives the operator its own namespace, as every other operator chart here does. With both set the operator refuses the whole rollout with RolloutBlocked, "monitoring is only supported in AllNamespaces mode", and no registry is ever created. Quay's metrics can be scraped later with a ServiceMonitor of our own. |
