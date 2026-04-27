#!/usr/bin/env bash
# Blocks Write/Edit tool use on protected files (.env, package-lock.json, .git/).
# Receives Claude hook JSON on stdin; outputs JSON to allow or block.

export PATH="/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
set -euo pipefail

INPUT=$(cat)

FILE=$(printf '%s' "$INPUT" | jq -r '
  .tool_input.file_path //
  .tool_input.path //
  ""
')

# 파일 경로가 없으면 통과
if [ -z "$FILE" ]; then
  printf '{"continue":true}\n'
  exit 0
fi

# 절대경로로 정규화 (심볼릭 링크 우회 방지)
NORMALIZED=$(realpath -m "$FILE" 2>/dev/null || printf '%s' "$FILE")
BASENAME=$(basename "$NORMALIZED")

block() {
  local desc="$1"
  jq -n --arg reason "[보호된 파일] ${desc} | 이 파일은 Claude가 수정할 수 없습니다." \
    '{"continue":false,"stopReason":$reason}'
  exit 0
}

# .env 및 변형 (.env.local, .env.production 등)
if printf '%s' "$BASENAME" | grep -qE '^\.env(\..+)?$'; then
  block ".env 파일 보호: ${FILE}"
fi

# package-lock.json
if [ "$BASENAME" = "package-lock.json" ]; then
  block "package-lock.json 보호: ${FILE}"
fi

# .git/ 디렉토리 하위 모든 경로
if printf '%s' "$NORMALIZED" | grep -qE '(^|/)\.git(/|$)'; then
  block ".git/ 디렉토리 보호: ${FILE}"
fi

printf '{"continue":true}\n'
