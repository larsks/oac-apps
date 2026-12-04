<!-- Chart values documentation: docs/contributing/chart-values-documentation.md -->

# nfs-tls

tlshd, the handshake daemon for NFS over TLS to Pure FlashBlade

NFS over TLS (RFC 9289) for Portworx-provisioned FlashBlade volumes.
The kernel does the TLS record layer; tlshd answers its handshake upcall.
Without tlshd on a node, mounts with xprtsec=tls fail there with
"mount.nfs: No such process". Background:
https://github.com/EldritchJS/oac-eldritch-things/blob/main/compliance/NFS-TLS.md
Adapted from https://github.com/larsks/tlshd (branch rhel9.6).
This chart only runs tlshd. Volumes get TLS from the Portworx chart:
portworx.tls: true sets xprtsec=tls and the TLS export policy together
on its StorageClass, the one FlashBlade class a compliant cluster has.

## Values

### Installation

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| namespace | string | `"nfs-tls"` | Namespace where the nfs-tls resources are created. |

### Image

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| image | object | See the individual settings below. | Settings for image. |
| image.repository | string | `""` | Pin by digest. The image (UBI 9 plus RHEL's ktls-utils) is built outside this chart; pull one published, scanned image rather than building per cluster. |
| image.digest | string | `""` | Container image digest for image. |

### Configuration

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| imagePullSecrets | list | `[]` | Image pull secrets setting for nfs tls. |

### Ca

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| ca | object | See the individual settings below. | Trust anchor for the storage server's TLS certificate. Exactly one of:   inline:            PEM text; this chart creates the ConfigMap.   existingConfigMap: a ConfigMap already in the namespace (any *.crt keys).   externalSecret:    pull the PEM from the secret store into a Secret. The FlashBlade certificate names the data VIP, so it does not belong in a public repo: prefer externalSecret. |
| ca.inline | string | `""` | Inline setting for ca. |
| ca.existingConfigMap | string | `""` | Existing config map setting for ca. |
| ca.externalSecret | object | See the individual settings below. | Settings for external secret. |
| ca.externalSecret.secretStore | string | `"aws-secrets-manager"` | Secret store that holds external secret credentials. |
| ca.externalSecret.remoteKey | string | `""` | Secrets Manager key holding the external secret value. |
| ca.externalSecret.property | string | `""` | Property setting for external secret. |

### Resources

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| resources | object | See the individual settings below. | tlshd idles at about 2Mi, but it forks a process per handshake. When a node has several volumes waiting (at first sync, or after a reboot), the kernel asks for their handshakes at once, and 256Mi was not enough: tlshd was OOMKilled three times on a worker with four waiting volumes, and each kill fails every pending mount on that node. |
| resources.requests | object | See the individual settings below. | Resource requests for resources. |
| resources.requests.cpu | string | `"10m"` | CPU request for resources. |
| resources.requests.memory | string | `"32Mi"` | Memory request for resources. |
| resources.limits | object | See the individual settings below. | Resource limits for resources. |
| resources.limits.cpu | string | `"500m"` | CPU limit for resources. |
| resources.limits.memory | string | `"1Gi"` | Memory limit for resources. |
