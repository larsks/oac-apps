#!/usr/bin/env bash
set -euo pipefail

PROG=${0##*/}
REPO_ROOT=$(git rev-parse --show-toplevel)
HELM_DOCS=${HELM_DOCS:-helm-docs}
HELM_DOCS_ARGS=(-c charts -s file -r file -l warning --skip-version-footer)

usage() {
  cat <<'EOF'
Usage: $0 [--check] [CHART_DIR]...

Generate each chart's README.md from its Chart.yaml, values.yaml and
README.md.gotmpl.

  CHART_DIR   Chart directory, such as charts/quay. Default: every chart.
  --check     After generating, list the README.md files that differ from
              what is committed and exit 1 if there are any.

Set HELM_DOCS to the helm-docs binary if it is not on PATH.
EOF
}

die() {
  echo "$PROG: $*" >&2
  exit 2
}

check=0
while [[ $# -gt 0 ]]; do
  case "$1" in
  --check)
    check=1
    ;;
  -h | --help)
    usage
    exit 0
    ;;
  -*)
    usage >&2
    die "unknown option: $1"
    ;;
  *)
    break
    ;;
  esac
  shift
done

command -v "$HELM_DOCS" >/dev/null 2>&1 || die "helm-docs not found; set HELM_DOCS"
cd "$REPO_ROOT" || die "failed to change directory to $REPO_ROOT"

charts=()
if (($#)); then
  for chart; do
    # strip a trailing / which otherwise wold make html-docs not find the chart.
    chart=${chart%/}

    [[ -d "$chart" ]] || die "not a directory: $chart"
    [[ -f "$chart/Chart.yaml" ]] || die "no Chart.yaml in: $chart"

    # LKS: Is this an error condition? Or should we generate README.md
    # even if values.yaml doesn't exist?
    [[ -f "$chart/values.yaml" ]] || die "chart has no values.yaml: $chart"
    charts+=("$chart")
  done
else
  mapfile -t charts < <(find charts/ -type d -exec test -f '{}/Chart.yaml' -a -f '{}/values.yaml' \; -print)
fi

((${#charts[@]})) || die "no charts with a values.yaml found"

# Without a template helm-docs falls back to its built-in layout, which is
# not the one the other charts use.
#
# LKS: should we copy in a default rather than failing?
for chart in "${charts[@]}"; do
  [[ -f "$chart/README.md.gotmpl" ]] ||
    die "no README.md.gotmpl in $chart; copy one from another chart"
done

join() {
  local IFS=,
  echo "$*"
}

# helm-docs exits 0 and only logs a warning when a template or values.yaml
# is broken, so treat any warning as a failure. It also scans every chart
# under the search root even when -g names the ones to generate, and warns
# about charts with no values.yaml; those were filtered out above, so that
# one warning is dropped.
run_helm_docs() {
  local log
  log=$("$HELM_DOCS" "${HELM_DOCS_ARGS[@]}" "$@" 2>&1 |
    grep -v -E 'values\.yaml(: no such file or directory| missing)' || true)
  if [[ -n "$log" ]]; then
    printf '%s\n' "$log" >&2
    echo "$PROG: helm-docs reported a problem" >&2
    exit 1
  fi
}

run_helm_docs -g "$(join "${charts[@]}")"

if ((check)); then
  readmes=(find "${charts[@]}" -maxdepth 1 -name README.md)
  drift=$(git status --porcelain -- "${readmes[@]}")
  if [[ -n "$drift" ]]; then
    echo "$PROG: generated README files are out of date" >&2
    printf '%s\n' "$drift" >&2
    git --no-pager diff -- "${readmes[@]}" >&2
    exit 1
  fi
  echo "$PROG: README files are up to date"
fi
