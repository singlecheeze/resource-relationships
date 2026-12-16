#!/usr/bin/env bash
# Run from the directory containing the downloaded ZIP:
#   bash deploy-resource-relationships.sh
#   bash deploy-resource-relationships.sh resource-relationships-v0.5.13.zip
# Requires an existing oc login, unzip, python3, and the internal image registry.
set -euo pipefail

if [[ ${1:-} == --help || ${1:-} == -h ]]; then
  echo "Usage: bash $0 [resource-relationships-vVERSION.zip]"
  echo "Default archive: resource-relationships-v0.5.13.zip"
  exit 0
fi
if (( $# > 1 )); then
  echo "Expected at most one archive filename. Use --help." >&2
  exit 1
fi
archive=${1:-resource-relationships-v0.5.13.zip}
for tool in oc unzip python3 mktemp; do
  command -v "$tool" >/dev/null || { echo "Required command missing: $tool" >&2; exit 1; }
done
[[ -f "$archive" ]] || { echo "Archive not found: $archive" >&2; exit 1; }
archive=$(python3 -c 'import os,sys; print(os.path.abspath(sys.argv[1]))' "$archive")
oc whoami >/dev/null
cluster_version=$(oc get clusterversion version -o jsonpath='{.status.desired.version}')
[[ $cluster_version == 4.22.* || $cluster_version == 5.0.* ]] || { echo "This package targets OpenShift 4.22 and 5.0; found $cluster_version." >&2; exit 1; }

# Extract into a clean directory so old files cannot overwrite the new package.
work_dir=$(mktemp -d)
trap 'rm -rf -- "$work_dir"' EXIT
unzip -q "$archive" -d "$work_dir"
cd "$work_dir/resource-relationships"
for file in package.json dist/plugin-manifest.json Dockerfile.prebuilt nginx.conf deploy/build.yaml scripts/deploy.sh; do
  [[ -f "$file" ]] || { echo "Package is missing $file" >&2; exit 1; }
done
package_version=$(python3 - <<'PY'
import json, re
from pathlib import Path
package = json.loads(Path('package.json').read_text())
manifest = json.loads(Path('dist/plugin-manifest.json').read_text())
version = package['version']
if not re.fullmatch(r'[0-9]+\.[0-9]+\.[0-9]+(?:-[0-9A-Za-z.-]+)?', version):
    raise SystemExit('Invalid package version')
if manifest['version'] != version or package['consolePlugin']['version'] != version:
    raise SystemExit('Package and compiled plugin versions do not match')
print(version)
PY
)

export PLUGIN_NAMESPACE=resource-relationships
echo "Building and deploying Resource Relationships v$package_version"
oc create namespace "$PLUGIN_NAMESPACE" --dry-run=client -o yaml | oc apply -f -
oc apply -n "$PLUGIN_NAMESPACE" -f deploy/build.yaml
# Derive the output tag from package contents, not the downloaded filename.
oc patch buildconfig resource-relationships -n "$PLUGIN_NAMESPACE" --type=merge \
  -p "{\"spec\":{\"output\":{\"to\":{\"kind\":\"ImageStreamTag\",\"name\":\"resource-relationships:v$package_version\"}}}}"

build_context=$(mktemp -d "$work_dir/build-context.XXXXXX")
cp Dockerfile.prebuilt nginx.conf "$build_context/"
cp -R dist "$build_context/"
oc start-build resource-relationships -n "$PLUGIN_NAMESPACE" \
  --from-dir="$build_context" --follow --wait
rm -rf -- "$build_context"

export IMAGE="image-registry.openshift-image-registry.svc:5000/$PLUGIN_NAMESPACE/resource-relationships:v$package_version"
bash scripts/deploy.sh
echo "Deployed $IMAGE. Refresh the OpenShift console to load the plugin."
