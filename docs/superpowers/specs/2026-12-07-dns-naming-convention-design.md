# Cluster DNS naming convention — design

**Date:** 2026-12-07
**Status:** Approved for planning

## Problem

Domain naming for hubs and hosted clusters grew organically and is now
inconsistent in shape across environments. Compare the live hub values files:

| Hub                   | `baseDomain`                         | `hcpInternalDomain`                      | `hcpExternalDomain`                  |
| --------------------- | ------------------------------------ | ---------------------------------------- | ------------------------------------ |
| `oac-dev-infra`       | `hcp.oac.int.massopen.cloud`         | `hcp-int.oac.int.massopen.cloud`         | `hcp.oac.int.massopen.cloud`         |
| `oac-prod-infra`      | `hcp.oac.massopen.cloud`             | `hcp-int.oac.massopen.cloud`             | `hcp.oac.massopen.cloud`             |
| `bu-ist-demo-infra`   | `hcp.bu-ist-demo.int.massopen.cloud` | `hcp-int.bu-ist-demo.int.massopen.cloud` | `hcp.bu-ist-demo.int.massopen.cloud` |
| `compliant-dev-infra` | `hcp.nist.int.massopen.cloud`        | `hcp-int.nist.int.massopen.cloud`        | _(unset)_                            |
| `se-prod-hub`         | `hcp.hub.se.massopen.cloud`          | `hcp-int.hub.se.massopen.cloud`          | _(unset)_                            |

No two hubs use the same label order, and the "environment" each hub belongs
to is spelled a different way each time (`oac`, `bu-ist-demo`, `nist`,
`hub.se`). There is no standard a new hub or hosted cluster follows; each one
copies whichever existing file looks closest.

This is a naming-convention problem, not a template-correctness problem — the
`charts/hosted-cluster` templates (`_helpers.tpl`,
`hosted-cluster.facingDomain`/`hosted-cluster.serviceHostname`) already treat
`baseDomain`, `hcpInternalDomain`, and `hcpExternalDomain` as plain inputs and
don't care what strings they contain. Fixing this is mostly a values
convention, with one deliberate, narrow change to what `_helpers.tpl` routes
the API hostnames through (below).

## Constraints (verified)

Carried forward from
`docs/superpowers/specs/2026-08-28-hosted-cluster-address-dns-design.md`,
plus two added here after reviewing project history:

- **No split-horizon DNS.** Internal vs. external reachability is distinguished
  by using different names, never by resolving one name differently per
  client. (Unchanged.)
- **A DNS wildcard matches exactly one label.** Any hostname meant to be
  covered by a hub-wide wildcard (`*.<domain>`) must be a single label
  immediately under that domain — `oauth-<cluster>.<domain>`, never
  `oauth.<cluster>.<domain>`. The latter needs a second-level wildcard
  (`*.*.<domain>`), which Route 53 — the DNS backend in use here — does not
  support. This constrains OAuth/Konnectivity/Ignition naming specifically,
  since those three are the only hostnames covered by a wildcard rather than
  an explicit record.
- **The API's internal/external split is required independent of network
  topology.** `docs/hypershift-issues.md` ("namedCertificates with NodePort
  publishing breaks kubelet TLS trust") documents a real outage: when a
  publicly-issued cert ended up on the path kubelets use to reach the API, every
  node rejected it and went `NotReady` simultaneously. Kubelets must reach the
  API via a name whose cert chains to the internal CA; external clients need a
  name whose cert chains to a publicly-trusted CA (Let's Encrypt). This is a
  cert-trust requirement, not a reachability one — it holds even where nothing
  else forces an internal/external split.
- **Internal vs. external naming follows from whether a service has a
  legitimate external consumer, not from network topology.** OAuth needs an
  external name because browsers outside the private network log in through
  it. Konnectivity and Ignition don't — their only consumers are nodes and
  hub-side control-plane pods, both already internal — so they stay
  internal-only. This is a service-by-service decision this naming convention
  encodes; it says nothing about firewalls. Whenever a service *is* made
  externally reachable, the matching firewall configuration (passing the right
  addresses/ports to the right destination) is a separate, necessary piece of
  work that has to happen alongside the DNS name — not a DNS design concern,
  and not something this convention can substitute for.
- **The internal/external split is already conditional in practice, not
  universal.** `compliant-dev-infra` and `se-prod-hub` set only
  `hcpInternalDomain` today, with no `hcpExternalDomain` — these hubs have
  nothing exposed externally, so the split collapses to one domain, exactly as
  `hosted-cluster.hcpExternalDomain`'s existing default-to-internal behavior
  allows. The convention below preserves this as a per-hub choice, not a fixed
  rule.

## Goals / non-goals

**Goals**

- One naming shape, usable by every hub and hosted cluster, that a new
  environment can follow without copying and adapting an existing file.
- No chart-template rewrite for OAuth/Konnectivity/Ignition — their naming
  (hub-wide wildcard, single-label, internal/external domain pair) is already
  correct; this just standardizes the *values* assigned to the existing
  `hcpInternalDomain`/`hcpExternalDomain` fields.
- One narrow, deliberate template change: move the API's two hostnames off the
  hub-shared `hcpInternalDomain`/`hcpExternalDomain` and onto the per-cluster
  `baseDomain`, which both simplifies the naming (API no longer needs the hub's
  HCP domains at all) and incidentally fixes the DNS-publishing gap behind
  `workload0-api-internal-dns-wildcard-break` (see below).

**Non-goals**

- Renaming existing hub clusters' own `api.<hub>`/`*.apps.<hub>` names. Those
  are set by `openshift-install` at cluster creation and are not
  reinstall-free to change. This convention governs what *new* hubs use; live
  hubs keep their install-time domain.
- Migrating `compliant-dev-infra` or `se-prod-hub` off a single collapsed
  domain, or forcing any hub to adopt a two-domain split it doesn't need.
- Any change to the `dns.records` arbitrary-record escape hatch.

## Naming convention

**Environment domain** — one apex per environment, registered once:
`<environment>.massopen.cloud`, e.g. `oac.massopen.cloud`,
`oac-dev.massopen.cloud`.

**Hub cluster** (new hubs only) — named `hub.<environment>.massopen.cloud` at
install time:

| Name | Purpose |
|---|---|
| `api.hub.<environment>.massopen.cloud` | hub's own API |
| `*.apps.hub.<environment>.massopen.cloud` | hub's default ingress |
| `*.hcp-int.hub.<environment>.massopen.cloud` | dedicated `hosted-clusters` router, internal-only names (Konnectivity, Ignition) |
| `*.hcp-ext.hub.<environment>.massopen.cloud` | dedicated `hosted-clusters` router, externally-NAT'd names (OAuth); **optional**, defaults to `hcp-int` when the hub has no externally-exposed hosted cluster |

**Hosted cluster** — named `<cluster>.<environment>.massopen.cloud`:

| Name | Resolves to | Mechanism |
|---|---|---|
| `api-internal.<cluster>.<environment>.massopen.cloud` | pinned API LoadBalancer IP | explicit record; KAS serving-cert SAN; internal CA |
| `api.<cluster>.<environment>.massopen.cloud` | API external firewall IP | explicit record; `kubeAPIServerDNSName`; Let's Encrypt cert |
| `*.apps.<cluster>.<environment>.massopen.cloud` | guest ingress wildcard target | explicit record |
| `oauth-<cluster>.hcp-ext.hub.<environment>.massopen.cloud` | hub router's external IP | hub wildcard, **zero per-cluster DNS** |
| `konnectivity-<cluster>.hcp-int.hub.<environment>.massopen.cloud` | hub router's internal IP | hub wildcard, **zero per-cluster DNS** |
| `ignition-<cluster>.hcp-int.hub.<environment>.massopen.cloud` | hub router's internal IP | hub wildcard, **zero per-cluster DNS** |

Rules that follow directly from the constraints above:

- `api`/`api-internal` are a single dotted label pair (`api.<cluster>...`,
  `api-internal.<cluster>...`) because they are always explicit records, never
  wildcard-covered — the hierarchical dotted form is safe for them specifically.
- `oauth-`/`konnectivity-`/`ignition-` stay hyphen-joined single labels because
  they're covered by the hub's wildcards, which match one label only.
- `api` carries no `-external` marker. Under the old convention the "external"
  word was load-bearing because both names lived in the same hub-shared
  domain and needed distinguishing by word; here `api` lives under the
  cluster's own `baseDomain` and is the plain/default name, with `api-internal`
  as the marked exception — matching how OAuth/Konnectivity/Ignition are
  already named (plain name, no qualifying word).

## Chart change: route API hostnames through `baseDomain`, not the hub HCP domains

Today (`charts/hosted-cluster/templates/_helpers.tpl`), `APIServer`'s
`serviceDefaults` entry has `facing: internal` (→ `hcpInternalDomain`), and
`hosted-cluster.kubeAPIServerDNSName` independently defaults to
`api-external-<cluster>.<hcpExternalDomain>`. Both live in the hub-shared HCP
domains, alongside OAuth/Konnectivity/Ignition.

Change:

- `APIServer`'s `facing` becomes `base` (the existing facing case that
  resolves to `hosted-cluster.baseDomain`; already used by `OIDC`). Its
  `prefix` becomes `api-internal` (unchanged).
- `hosted-cluster.kubeAPIServerDNSName` defaults to
  `printf "api-%s.%s" $clusterName (include "hosted-cluster.baseDomain" .)`
  — dropping the `hcpExternalDomain` dependency entirely.

Everything downstream (`loadBalancer.hostname`, the `certificate-api.yaml`
Let's Encrypt cert, the `dns-records.yaml` autoGenerate records, the MetalLB
pinning) already consumes these two helpers, so the rename and domain switch
propagate with no further template edits.

**Why this is worth doing, not just renaming:** `workload0-api-internal-dns-wildcard-break`
(project memory) was caused by `api-internal-<cluster>.hcp-int.oac.massopen.cloud`
living in a zone (`hcp-int.oac.massopen.cloud`) that the hub's `external-dns`
instance has no `--domain-filter` coverage for — it's served by static internal
DNS instead, so the chart's intended per-cluster record never got published and
a stale wildcard answered instead. `baseDomain` is, in every existing hub, the
same zone `external-dns` already manages via Route 53 (it equals
`hcpExternalDomain` today in three of five hubs). Moving `api-internal` onto
`baseDomain` puts it in a zone that's actually automated, closing the exact gap
that caused that incident — not just cosmetic renaming.

This does mean the internal API hostname becomes visible in public (Route 53)
DNS, where it wasn't before. That's judged acceptable: the hostname's IP is a
private address unreachable from outside the network regardless, and the same
name already appears in the KAS certificate's public SAN list today, so this
doesn't newly disclose anything an external observer couldn't already see in
the TLS handshake.

## Values mapping (no other template changes)

The remaining pieces are pure values, assigned per the table above — no code
changes:

```yaml
# hosted-clusters/<hub>/values.yaml  (hub-level)
baseDomain: ""                      # now ALSO set per-cluster, see below — hub-level
                                     # default here is fine for hubs with one shared zone
managementCluster: "<hub>"
hcpInternalDomain: "hcp-int.hub.<environment>.massopen.cloud"
hcpExternalDomain: "hcp-ext.hub.<environment>.massopen.cloud"   # omit when hub has nothing external

# hosted-clusters/<hub>/<cluster>/values.yaml  (per-cluster)
baseDomain: "<cluster>.<environment>.massopen.cloud"            # overrides the hub-level default
clusterName: "<cluster>"
```

`baseDomain` was already overridable per-cluster before this change (it's a
plain Helm value with no hub/cluster distinction baked in); this convention is
the first time every cluster is expected to actually set its own.

## Per-cluster interface: before and after

**Before** (`oac-prod-workload0`, current convention):

```yaml
baseDomain: hcp.oac.massopen.cloud          # hub-shared
# api-internal-oac-prod-workload0.hcp-int.oac.massopen.cloud
# api-external-oac-prod-workload0.hcp.oac.massopen.cloud
# oauth-oac-prod-workload0.hcp.oac.massopen.cloud
# *.apps.oac-prod-workload0.hcp.oac.massopen.cloud
```

**After** (same cluster, new convention):

```yaml
baseDomain: oac-prod-workload0.oac.massopen.cloud   # per-cluster
# api-internal.oac-prod-workload0.oac.massopen.cloud
# api.oac-prod-workload0.oac.massopen.cloud
# oauth-oac-prod-workload0.hcp-ext.hub.oac.massopen.cloud
# *.apps.oac-prod-workload0.oac.massopen.cloud
```

## Migration

**New hubs/clusters:** adopt this convention from day one; no migration.

**Existing hubs' own `api`/`apps` domains:** out of scope (non-goal above);
unchanged until/unless that hub is reinstalled.

**Existing hosted clusters (hcp domains and `baseDomain`):** this is a live
DNS cutover for each cluster, done one at a time, in a maintenance window per
cluster, in this order:

1. Register the new `<cluster>.<environment>.massopen.cloud` zone (or
   delegation) and confirm `external-dns`'s `--domain-filter` covers it.
2. Update the cluster's `baseDomain` to the new value. This changes
   `kubeAPIServerDNSName` and the internal API hostname, which **reissues the
   KAS serving cert's external SAN and the Let's Encrypt cert** — expect a
   brief control-plane disruption as in the original address/DNS migration.
3. Confirm the guest ingress wildcard (`*.apps.<cluster>...`) record follows,
   and that external-dns created `api`/`api-internal` under the new zone
   before cutting DNS over (verify before relying on it — this is exactly the
   kind of gap that caused `workload0-api-internal-dns-wildcard-break`).
4. OAuth/Konnectivity/Ignition hostnames move to `hcp-ext.hub`/`hcp-int.hub`
   automatically once the hub's own `hcpInternalDomain`/`hcpExternalDomain`
   values are updated to the new shape — this is a hub-level, not per-cluster,
   change, and affects every hosted cluster on that hub at once. If OAuth's
   hostname changes, **update the GitHub OAuth app's callback URL** (same
   caveat as the original DNS design migration).
5. `oac-prod` is the highest-stakes case (live, externally exposed); migrate it
   last, after a lower-stakes dev cluster has proven the new domains end to
   end.

## Testing & guardrails

- `helm-unittest` for `charts/hosted-cluster`: update existing tests
  (`hostedcluster_test.yaml`, `certificate_test.yaml`,
  `certificate_oauth_test.yaml`, `dns_records_test.yaml`, and the others
  listed by `grep -rl hcpExternalDomain charts/hosted-cluster/tests`) for the
  new `api.<cluster>.<baseDomain>` / `api-internal.<cluster>.<baseDomain>`
  hostnames; add a case asserting the API hostnames do **not** depend on
  `hcpExternalDomain` any more (e.g. render with `hcpExternalDomain` unset and
  confirm the API hostnames are unaffected, while OAuth's still is).
- `helm template charts/hosted-cluster` with representative values renders
  the expected hostnames end to end, per the standing "verify templates after
  changes" rule.
- Add a guardrail (test or a `scripts/check_*` script, mirroring
  `scripts/check_empty_attrs.py`) that flags any `dns.records` entry whose
  `hostname` is of the form `<label>.<cluster-name>.<hub-hcp-domain>` — i.e.
  a dotted service-then-cluster form under a hub's `hcp-int`/`hcp-ext` domain —
  since that shape can never be covered by the hub's single-level wildcard and
  is almost certainly a naming mistake.
- Confirm the chart still builds and the full existing test suite / CI passes.

## Downstream opportunity: simplifying moc-aws Route53 management

This convention's regularity has a second payoff outside this repo, in
`moc-aws` (the Terraform that owns the actual Route 53 zones and the IAM
policies `external-dns`/`cert-manager` use to write to them). Today
`hosted-zones.tf`, `external-dns-policies.tf`, and `cert-manager-policies.tf`
each hand-roll one entry per hub/cluster, directly reflecting the irregular
shapes this spec replaces — e.g. `compliant-dev-infra` alone needs three
separate delegated zones (`nist.int.massopen.cloud`, `hcp.nist.int.massopen.cloud`,
`hcp-int.nist.int.massopen.cloud`) plus a matching `external_dns_policy_*`
module per zone and a `cert_manager_policy_*` map entry per cluster, each
spelling out the full domain string by hand.

Under this convention, the zone structure per environment collapses to at
most two zones, both fully derivable from the environment name alone:

- `<environment>.massopen.cloud` — covers the hub's own names *and* every
  hosted cluster's `api`/`api-internal`/`*.apps` records (no delegation
  needed; `<cluster>` is just a label under this one apex). A hub like
  `compliant-dev-infra`, which has no externally-exposed hosted cluster, would
  need no additional zone beyond this one and `hcp-int.hub.<environment>` —
  eliminating `hcp.nist.int.massopen.cloud` entirely, not just renaming it.
- `hcp-int.hub.<environment>.massopen.cloud` (+ `hcp-ext.hub.<environment>.massopen.cloud`
  only if the hub has external exposure) — covers OAuth/Konnectivity/Ignition
  for every hosted cluster on that hub via the single wildcard, as today.

Because both zone names are mechanical functions of `<environment>` (and a
boolean "has external exposure"), a generic Terraform module — `hub-cluster`
or similar — could take just the environment name, the external-exposure
flag, and the list of hosted cluster names, and derive the zones, the
`external-dns` IAM policy (one zone each, not two), and the `cert-manager` IAM
policy (one entry per cluster, name computed rather than hand-typed) without
per-environment copy-paste. That would replace most of the hand-written
content in `hosted-zones.tf`, `external-dns-policies.tf`, and
`cert-manager-policies.tf`.

This is a real simplification but a separate piece of work, in a separate
repo with its own review process — noted here as a reason to value getting
this convention right, not committed to as part of this spec.

## Out of scope

- Firewall configuration for any service's external address. Whenever a
  service is made externally reachable (OAuth today; anything else in the
  future), passing the right addresses/ports to it through the firewall is a
  prerequisite this convention assumes gets done, not something it specifies.
- A shared wildcard certificate for `*.hcp-ext.hub.<environment>` (same
  out-of-scope note as the original DNS design doc).
- Reinstalling any existing hub to adopt the new `hub.<environment>` name.
- Building the `moc-aws` `hub-cluster`/`hosted-cluster` Terraform module
  described above. A candidate follow-up once this convention is adopted and
  proven on at least one hub, tracked separately in `moc-aws`.
