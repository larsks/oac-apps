#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cd "$REPO_ROOT"

HELM_DOCS=${HELM_DOCS:-helm-docs}
SORT_ARGS=(-s file -r file -l warning)
CHARTS=()

usage() {
  cat <<'EOF'
Usage: scripts/chart-docs.sh <generate|check> [--chart NAME]...

Generate chart README.md files from values.yaml and README.md.gotmpl.

  generate        Run helm-docs and write README.md files.
  check           Run helm-docs, then fail if any chart README changed.
  --chart NAME    Limit the run to one chart; repeatable.

Set HELM_DOCS to the helm-docs binary if it is not on PATH.
EOF
}

die() {
  echo "chart-docs: $*" >&2
  exit 2
}

mode=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    generate|check)
      [[ -z "$mode" ]] || die "specify one of generate or check"
      mode=$1
      shift
      ;;
    --chart)
      [[ $# -ge 2 ]] || die "--chart needs a chart name"
      CHARTS+=("$2")
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      die "unknown argument: $1"
      ;;
  esac
done

[[ -n "$mode" ]] || { usage >&2; exit 2; }
command -v "$HELM_DOCS" >/dev/null 2>&1 || die "helm-docs not found; set HELM_DOCS"

run_helm_docs() {
  if ((${#CHARTS[@]})); then
    for chart in "${CHARTS[@]}"; do
      [[ -f "charts/$chart/Chart.yaml" ]] || die "chart not found: $chart"
      [[ -f "charts/$chart/values.yaml" ]] || die "chart has no values.yaml: $chart"
      "$HELM_DOCS" -c "charts/$chart" "${SORT_ARGS[@]}" --skip-version-footer
    done
  else
    "$HELM_DOCS" -c charts "${SORT_ARGS[@]}" --skip-version-footer
  fi
}

run_helm_docs

if [[ "$mode" == "check" ]]; then
  paths=()
  if ((${#CHARTS[@]})); then
    for chart in "${CHARTS[@]}"; do
      paths+=(":(glob)charts/$chart/README.md")
    done
  else
    paths=(":(glob)charts/*/README.md")
  fi
  drift=$(git status --porcelain -- "${paths[@]}")
  if [[ -n "$drift" ]]; then
    echo "chart-docs: generated README files are out of date" >&2
    printf '%s\n' "$drift" >&2
    exit 1
  fi
  echo "chart-docs: README files are up to date"
else
  if ((${#CHARTS[@]})); then
    echo "chart-docs: updated ${CHARTS[*]}"
  else
    echo "chart-docs: updated all charts"
  fi
fi
