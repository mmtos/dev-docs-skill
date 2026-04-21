#!/bin/bash
# Stop hook: session-review auto 실행을 강제
# stop_hook_active=true 이면 pass-through (무한 루프 방지)

LOG_FILE="$CLAUDE_PROJECT_DIR/logs/hooks.log"
HOOK_NAME="auto-document-review"
mkdir -p "$(dirname "$LOG_FILE")"

INPUT=$(cat)
STOP_ACTIVE=$(echo "$INPUT" | jq -r '.stop_hook_active // false')

echo "[$(date '+%Y-%m-%d %H:%M:%S')] [$HOOK_NAME] STARTED (PID: $$, stop_hook_active: $STOP_ACTIVE)" >> "$LOG_FILE"

# 이미 한번 block 되어 스킬 실행 후 다시 stop 시도 → 통과 (무한 루프 방지)
if [ "$STOP_ACTIVE" = "true" ]; then
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] [$HOOK_NAME] PASS (already blocked once)" >> "$LOG_FILE"
  exit 0
fi

jq -n '{"decision": "block", "reason": "/session-review auto 를 실행하라. 사용자에게 묻지 말고 즉시 실행할 것."}'

echo "[$(date '+%Y-%m-%d %H:%M:%S')] [$HOOK_NAME] BLOCKED (forcing session-review)" >> "$LOG_FILE"
exit 0
