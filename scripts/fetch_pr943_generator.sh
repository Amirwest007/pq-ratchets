#!/usr/bin/env bash
# Fetch the credited PR #943 deferred-iota generator (20,622 gas baseline).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/scripts/generate_deferred_iota.py"
curl -fsSL \
  "https://raw.githubusercontent.com/MuncleUscles/pq-ratchets/6828ba5728475acd/research/artifacts/keccak-f1600-deferred-iota.json" \
  | python3 -c 'import sys,json; print(json.load(sys.stdin)["source"], end="")' \
  > "$OUT"
echo "wrote $OUT ($(wc -c < "$OUT") bytes)"
python3 -I -B "$OUT" | head -c 20
echo "..."
