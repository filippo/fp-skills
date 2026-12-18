#!/usr/bin/env bash
# Run Mistral Vibe headless on a brief, then print a summary of what happened.
#
# Usage: run-vibe.sh <brief.md> [max_turns=40] [max_price=1.0] [time_limit_s=1800]
# Env:   VIBE_BIN (path to vibe), VIBE_OUT_DIR (default .vibe-runs)
#
# Every run gets its own directory, so earlier runs stay as history and
# parallel runs on different tasks never share files:
#
#   .vibe-runs/<slug>/<timestamp>/
#     prompt.md       brief + the output paths below, as sent to Vibe
#     questions.md    written by Vibe only if the spec is ambiguous
#     report.md       Vibe's 5-line summary
#     stdout.json     Vibe's headless output
#     stderr.txt
#     export.json     outcome, stop reason, cost, tokens, effective config
#     session/        Vibe's session journal
#
# <slug> comes from the brief file name: brief-<slug>.md -> <slug>.
set -euo pipefail

BRIEF="${1:?usage: run-vibe.sh <brief.md> [max_turns] [max_price] [time_limit_s]}"
MAX_TURNS="${2:-40}"
MAX_PRICE="${3:-1.0}"
TIME_LIMIT="${4:-1800}"
VIBE_BIN="${VIBE_BIN:-$(command -v vibe || echo "$HOME/.local/bin/vibe")}"
OUT_DIR="${VIBE_OUT_DIR:-.vibe-runs}"

[[ -f "$BRIEF" ]] || { echo "error: brief not found: $BRIEF" >&2; exit 2; }
[[ -x "$VIBE_BIN" ]] || { echo "error: vibe not found (set VIBE_BIN)" >&2; exit 2; }
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "error: not a git repo" >&2; exit 2; }

BRANCH="$(git rev-parse --abbrev-ref HEAD)"
if [[ "$BRANCH" == "main" || "$BRANCH" == "master" ]]; then
  echo "error: refusing to run on $BRANCH: use a feature branch or worktree" >&2
  exit 2
fi

SLUG="$(basename "$BRIEF" .md)"
SLUG="${SLUG#brief-}"
[[ "$SLUG" =~ ^[A-Za-z0-9._-]+$ ]] || { echo "error: brief name must be brief-<slug>.md with a plain slug, got: $SLUG" >&2; exit 2; }

# Keep run logs out of git (works in worktrees too).
EXCLUDE="$(git rev-parse --git-path info/exclude)"
mkdir -p "$(dirname "$EXCLUDE")"
grep -qxF "${OUT_DIR}/" "$EXCLUDE" 2>/dev/null || echo "${OUT_DIR}/" >> "$EXCLUDE"

TS="$(date +%Y%m%d-%H%M%S)"
RUN_DIR="$OUT_DIR/$SLUG/$TS"
mkdir -p "$RUN_DIR"
RUN_DIR_ABS="$(cd "$RUN_DIR" && pwd)"
QUESTIONS="$RUN_DIR_ABS/questions.md"
REPORT="$RUN_DIR_ABS/report.md"
BASE="$(git rev-parse HEAD)"

# The brief never hard-codes output paths: they are appended here, per run.
{
  cat "$BRIEF"
  printf '\n## Output files for this run\n'
  printf -- '- If the spec is ambiguous, write your questions to `%s` and stop.\n' "$QUESTIONS"
  printf -- '- When finished, write your 5-line summary to `%s`.\n' "$REPORT"
} > "$RUN_DIR/prompt.md"

echo "run: slug=$SLUG dir=$RUN_DIR branch=$BRANCH base=$BASE"
echo "limits: max_turns=$MAX_TURNS max_price=$MAX_PRICE time_limit_s=$TIME_LIMIT"

set +e
"$VIBE_BIN" \
  --prompt-file "$RUN_DIR/prompt.md" \
  --approval-policy auto-approve \
  --max-turns "$MAX_TURNS" \
  --max-price "$MAX_PRICE" \
  --time-limit "$TIME_LIMIT" \
  --output-dir "$RUN_DIR" \
  --output json > "$RUN_DIR/stdout.json" 2> "$RUN_DIR/stderr.txt"
STATUS=$?
set -e

echo "vibe_exit=$STATUS"
[[ $STATUS -eq 3 ]] && echo "warning: time limit of ${TIME_LIMIT}s reached, run interrupted"
if [[ $STATUS -ne 0 ]]; then
  echo "--- stderr (tail) ---"
  tail -n 20 "$RUN_DIR/stderr.txt" || true
fi

# Summarise export.json: outcome, stop reason, cost, and whether auto-approve
# was actually allowed (an admin config can disable it; then tool calls wait
# for an approval nobody gives until the time limit stops the run).
if [[ -f "$RUN_DIR/export.json" ]] && command -v python3 >/dev/null 2>&1; then
  python3 -I - "$RUN_DIR/export.json" <<'PY' || echo "warning: could not parse export.json"
import json, sys
e = json.load(open(sys.argv[1]))
u = e.get("usage") or {}
print(f"outcome={e.get('outcome')} stop_reason={e.get('stop_reason')} error={e.get('error')}")
print(f"cost_usd={e.get('cost_usd')} steps={e.get('steps')} tokens={u.get('total_tokens')}")
if (e.get("config") or {}).get("enable_auto_approve") is False:
    print("warning: enable_auto_approve is false in the Vibe config: auto-approve was ignored")
PY
else
  echo "warning: export.json missing or python3 unavailable, no run summary"
fi

echo "questions=$( [[ -s "$QUESTIONS" ]] && echo "$QUESTIONS" || echo none)"
echo "report=$( [[ -s "$REPORT" ]] && echo "$REPORT" || echo missing)"
echo "--- diff stat vs base ---"
git diff --stat "$BASE"
echo "--- status (incl. untracked) ---"
git status --porcelain
