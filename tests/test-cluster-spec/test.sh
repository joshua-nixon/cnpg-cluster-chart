# !/bin/bash

set -eu

source "../_shared/assertions.sh"
source "../_shared/io.sh"

WORK_DIR=$(get_working_dir)

helm template cnpg-test-cluster "$CNPG_CHART_PATH" \
  -f values.yaml \
  --namespace "cnpg-test" \
  --output-dir "$WORK_DIR" > /dev/null

assertions=(
  "spec/imageCatalogRef/major|18"
  "spec/imageCatalogRef/name|cnpg-test-cluster"
  "spec/podSecurityContext/appArmorProfile/type|Unconfined"
  "spec/bootstrap/initdb/database|app"
  "spec/affinity/enablePodAntiAffinity|true"
  "spec/managed/services/disabledDefaultServices[0]|ro"
  "spec/storage/storageClass|hcloud-volumes"
  "spec/resources/limits/memory|100Mi"
  "spec/postgresql/parameters/huge_pages|try"
)

assert_equal_all "$WORK_DIR" "cluster.yaml" "${assertions[@]}"