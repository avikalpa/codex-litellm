#!/usr/bin/env bash

set -euo pipefail

fixture="${1:-mini-web}"
profile="${2:-/home/user/.codex-litellm-debug}"

models=(
  "vercel/hub-edge/deepseek-v3.2-thinking"
  "vercel/hub-edge/minimax-m2.5"
  "vercel/hub-edge/kimi-k2.5"
)

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
failures=()

for model in "${models[@]}"; do
  echo
  echo "=== Running $model on $fixture ==="
  if "$repo_root/scripts/run-agentic-model-smoke.sh" \
    --fixture "$fixture" \
    --model "$model" \
    --profile "$profile"; then
    echo "PASS $model"
  else
    echo "FAIL $model" >&2
    failures+=("$model")
  fi
done

if [[ "${#failures[@]}" -gt 0 ]]; then
  echo
  echo "Failed models:" >&2
  printf ' - %s\n' "${failures[@]}" >&2
  exit 1
fi
