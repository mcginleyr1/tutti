#!/bin/bash
cd "$(dirname "$0")/.."

log=$(mktemp)
failed=()
run() { echo "== $*"; "$@" 2>&1 | tee -a "$log"; [ "${PIPESTATUS[0]}" -eq 0 ] || failed+=("$*"); }

run cargo check --workspace --all-targets
run cargo clippy --workspace --all-targets -- -D warnings
run cargo fmt --check
run cargo test --workspace --no-fail-fast

if [ "${#failed[@]}" -gt 0 ]; then
  echo "FAILED:"
  printf '  %s\n' "${failed[@]}"
  grep -E '^test .* FAILED$' "$log"
  exit 1
fi
echo "all checks passed"
