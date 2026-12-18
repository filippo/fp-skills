#!/usr/bin/env bash
# Run Mistral Vibe headless on a brief, then print a summary of what changed.
# Usage: run-vibe.sh <brief.md> [max_turns=40] [max_price=1.0]
# Env:   VIBE_BIN (path to vibe), VIBE_OUT_DIR (default .vibe-runs)
set -euo pipefail

BRIEF="${1:?usage: run-vibe.sh <brief.md> [max_turns] [max_price]}"
MAX_TURNS="${2:-40}"
MAX_PRICE="${3:-1.0}"
VIBE_BIN="${VIBE_BIN:-$(command -v vibe || echo "$HOME/.local/bin/vibe")}"
OUT_DIR="${VIBE_OUT_DIR:-.vibe-runs}"

[[ -f "$BRIEF" ]] || { echo "brief not found: $BRIEF" >&2; exit 2; }
[[ -x "$VIBE_BIN" ]] || { echo "vibe not found (set VIBE_BIN)" >&2; exit 2; }
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "not a git repo" >&2; exit 2; }

BRANCH="$(git rev-parse --abbrev-ref HEAD)"
if [[ "$BRANCH" == "main" || "$BRANCH" == "master" ]]; then
  echo "refusing to run on $BRANCH: use a feature branch or worktree" >&2
  exit 2
fi

# Keep run logs out of git (works in worktrees too).
EXCLUDE="$(git rev-parse --git-path info/exclude)"
mkdir -p "$(dirname "$EXCLUDE")"
grep -qxF "${OUT_DIR}/" "$EXCLUDE" 2>/dev/null || echo "${OUT_DIR}/" >> "$EXCLUDE"

mkdir -p "$OUT_DIR"
TS="$(date +%Y%m%d-%H%M%S)"
LOG="$OUT_DIR/$TS.json"
ERR="$OUT_DIR/$TS.stderr"
BASE="$(git rev-parse HEAD)"

set +e
"$VIBE_BIN" \
  --prompt "$(cat "$BRIEF")" \
  --auto-approve \
  --max-turns "$MAX_TURNS" \
  --max-price "$MAX_PRICE" \
  --output json > "$LOG" 2> "$ERR"
STATUS=$?
set -e

echo "vibe_exit=$STATUS"
echo "branch=$BRANCH base=$BASE"
echo "log=$LOG stderr=$ERR"
if [[ $STATUS -ne 0 ]]; then
  echo "--- stderr (tail) ---"
  tail -n 20 "$ERR" || true
fi
echo "--- diff stat vs base ---"
git diff --stat "$BASE"
echo "--- status (incl. untracked) ---"
git status --porcelain
