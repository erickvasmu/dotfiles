#!/bin/bash
# Checks that must pass before a PR. Runs on Ubuntu (cloud sessions, CI) and locally.
# Detects the package manager and runs whatever scripts the project defines.
# Keep it fast: slow checks belong in CI only.
cd "$(dirname "$0")/.." || exit 2
failed=()

run() {
  echo "==> $*"
  "$@" || failed+=("$*")
}

if [ -f package.json ]; then
  if [ -f pnpm-lock.yaml ]; then pm=pnpm; elif [ -f yarn.lock ]; then pm=yarn; elif [ -f bun.lockb ] || [ -f bun.lock ]; then pm=bun; else pm=npm; fi
  [ -d node_modules ] || run $pm install
  for s in lint typecheck test build; do
    jq -e --arg s "$s" '.scripts[$s]' package.json >/dev/null 2>&1 && run $pm run "$s"
  done
elif [ -f pom.xml ]; then
  run mvn -q -B verify
elif [ -f build.gradle ] || [ -f build.gradle.kts ]; then
  run ./gradlew check
elif [ -f Cargo.toml ]; then
  run cargo test
elif [ -f go.mod ]; then
  run go test ./...
elif [ -f pyproject.toml ] || [ -f requirements.txt ]; then
  run python3 -m pytest -q
fi

if [ "${#failed[@]}" -gt 0 ]; then
  echo "FAILED:"
  printf ' - %s\n' "${failed[@]}"
  exit 1
fi
echo "All checks passed"
