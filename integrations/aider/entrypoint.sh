#!/bin/sh

set -eu

SERVER_URL="${LLAMA_SERVER_URL:-http://127.0.0.1:8080}"
WAIT_SECONDS="${LLAMA_SERVER_WAIT_SECONDS:-120}"
MODEL_ID="${AIDER_MODEL_ID:-qwen2.5-7b-instruct}"
AIDER_EDIT_FORMAT="${AIDER_EDIT_FORMAT:-diff}"
OPENAI_API_BASE="${OPENAI_API_BASE:-http://127.0.0.1:8080/v1}"
OPENAI_API_KEY="${OPENAI_API_KEY:-local}"

case "$WAIT_SECONDS" in
'' | *[!0-9]*)
  printf 'error: LLAMA_SERVER_WAIT_SECONDS must be a non-negative integer\n' >&2
  exit 2
  ;;
esac

i=0
while ! curl --fail --silent --show-error "$SERVER_URL/health" >/dev/null 2>&1; do
  if [ "$i" -ge "$WAIT_SECONDS" ]; then
    printf 'error: llama-server did not become ready at %s within %s seconds\n' \
      "$SERVER_URL" "$WAIT_SECONDS" >&2
    exit 1
  fi

  i=$((i + 1))
  sleep 1
done

mkdir -p "$HOME"
git config --global --add safe.directory /workspace

exec aider \
  --model "openai/$MODEL_ID" \
  --openai-api-base "$OPENAI_API_BASE" \
  --openai-api-key "$OPENAI_API_KEY" \
  --edit-format "$AIDER_EDIT_FORMAT" \
  --map-tokens 1024 \
  --no-auto-commits \
  --no-dirty-commits \
  --no-gitignore \
  --no-add-gitignore-files \
  --no-analytics \
  --no-check-update \
  --no-show-release-notes \
  --no-suggest-shell-commands \
  "$@"
