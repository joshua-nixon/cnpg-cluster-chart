#!/usr/bin/env bash

tests_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)" || exit 1
export CNPG_CHART_PATH="${CNPG_CHART_PATH:-$tests_dir/../charts/cnpg-cluster}"

status=0
for directory in "$tests_dir"/*/; do
  [[ -f "${directory}test.sh" ]] || continue

  echo "Running ${directory%/}"
  
  if ! (cd -- "$directory" && bash test.sh); then
    echo "FAILED: ${directory%/}" >&2
    status=1
  fi
done

exit "$status"