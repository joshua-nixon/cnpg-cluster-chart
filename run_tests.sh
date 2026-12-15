#!/usr/bin/env bash
set -euo pipefail


KUBERNETES_VERSION="1.37.2"
CRD_SCHEMA_REVISION="c8d113b36f975e6aa942b34a80a2074d242dea08"  # 15/12/2026
SCHEMA_VALUES_DIR="chart/tests/kubeconform-values"
CRD_SCHEMA_LOCATION="https://raw.githubusercontent.com/datreeio/CRDs-catalog/${CRD_SCHEMA_REVISION}/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json"

validate_schemas() {
  local profile_values="$1"

  echo "[KUBECONFORM] Running $profile_values"

  helm template cnpg-schema-test chart \
    --namespace cnpg-test \
    --values "$profile_values" |
    kubeconform \
      -strict \
      -summary \
      -kubernetes-version "$KUBERNETES_VERSION" \
      -schema-location default \
      -schema-location "$CRD_SCHEMA_LOCATION" \
      - 2>&1 |
    sed 's/^/  /'
}

helm unittest "chart"

for profile_values in "$SCHEMA_VALUES_DIR"/*.yaml; do
  validate_schemas "$profile_values"
done