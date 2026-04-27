#!/usr/bin/env bash
# Runs ESLint after Write/Edit tool use on JS/TS files.
# Outputs ESLint errors as additionalContext back to Claude; silent on success.

set -euo pipefail

INPUT=$(cat)

FILE=$(printf '%s' "$INPUT" | jq -r '
  .tool_input.file_path //
  .tool_input.path //
  .tool_response.filePath //
  ""
')

# JS/TS 파일이 아니면 조용히 종료
if ! printf '%s' "$FILE" | grep -qE '\.(js|jsx|ts|tsx|mjs|cjs)$'; then
  exit 0
fi

# 파일이 실제로 존재하는지 확인
if [ ! -f "$FILE" ]; then
  exit 0
fi

# ESLint 실행 경로 결정 (로컬 우선, 없으면 전역)
if [ -f "./node_modules/.bin/eslint" ]; then
  ESLINT="./node_modules/.bin/eslint"
elif command -v eslint &>/dev/null; then
  ESLINT="eslint"
else
  exit 0
fi

RESULT=$("$ESLINT" --format=stylish "$FILE" 2>&1) && EXIT_CODE=0 || EXIT_CODE=$?

# exit 0 = 에러 없음, exit 1 = lint 에러, exit 2 = 설정 에러
if [ "$EXIT_CODE" -eq 0 ]; then
  exit 0
fi

# 에러가 있으면 Claude에게 피드백으로 전달
jq -n \
  --arg context "ESLint 검사 결과 (${FILE}):\n${RESULT}" \
  '{
    "hookSpecificOutput": {
      "hookEventName": "PostToolUse",
      "additionalContext": $context
    }
  }'
