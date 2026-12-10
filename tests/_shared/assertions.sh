assert_equal() {
  local output_dir="$1"
  local manifest_name="$2"
  local path="$3"
  local expected="$4"
  local manifest
  local actual
  local yq_expr

  manifest="$(find "$output_dir" -type f -name "$manifest_name" -print -quit)"
  if [[ -z "$manifest" ]]; then
    echo "Manifest '$manifest_name' not found in '$output_dir'" >&2
    return 1
  fi

  yq_expr=".${path//\//.}"
  if ! actual="$(yq -r "$yq_expr // \"\"" "$manifest")"; then
    echo "Failed to read '$path' from '$manifest'" >&2
    return 1
  fi

  if [[ "$actual" != "$expected" ]]; then
    echo "Expected '$path' in '$manifest' to be '$expected', got '$actual'" >&2
    return 1
  fi
}

assert_equal_all() {
  local output_dir="$1"
  local manifest_name="$2"
  local assertion
  local path
  local expected
  shift 2

  for assertion in "$@"; do
    IFS='|' read -r path expected <<< "$assertion"
    assert_equal "$output_dir" "$manifest_name" "$path" "$expected" || return $?
  done
}
