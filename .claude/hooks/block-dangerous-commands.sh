#!/usr/bin/env bash
# Blocks dangerous shell commands before Bash tool execution.
# Receives Claude hook JSON on stdin; outputs JSON to allow or block.

set -euo pipefail

INPUT=$(cat)
COMMAND=$(printf '%s' "$INPUT" | jq -r '.tool_input.command // ""')

check_pattern() {
  local desc="$1"
  local pattern="$2"
  if printf '%s' "$COMMAND" | grep -qiE "$pattern"; then
    jq -n \
      --arg reason "[위험한 명령 차단] ${desc} 패턴 감지. 명령: ${COMMAND} | 직접 터미널에서 실행하세요." \
      '{"continue":false,"stopReason":$reason}'
    exit 0
  fi
}

# rm -rf (재귀 강제 삭제)
check_pattern "rm -rf" 'rm\s+(-[^\s]*f[^\s]*r[^\s]*|-[^\s]*r[^\s]*f[^\s]*)\s'
check_pattern "rm -rf" 'rm\s+--force\b.*--recursive\b|rm\s+--recursive\b.*--force\b'

# git push --force / -f (강제 푸시)
check_pattern "git push --force" 'git\s+push\b.*(--force|-f)\b'

# DROP TABLE / DROP DATABASE (SQL 파괴 명령)
check_pattern "DROP TABLE/DATABASE" '(DROP\s+(TABLE|DATABASE|SCHEMA)\b)'

# dd if= (디스크 직접 쓰기)
check_pattern "dd if=" '\bdd\b.*\bif='

# 추가 고위험 패턴
check_pattern "> /dev/sda (디스크 덮어쓰기)" '>\s*/dev/(sd[a-z]|hd[a-z]|nvme[0-9])'
check_pattern "chmod 777 -R (전체 권한 해제)" 'chmod\s+(-R\s+)?777\b'
check_pattern ":(){ :|:& };: (fork bomb)" ':\(\)\{.*:\|:.*\}'

# 차단 패턴 없음 — 실행 허용
printf '{"continue":true}\n'
