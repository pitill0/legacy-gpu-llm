#!/bin/sh

set -eu

SERVER_URL=${LLAMA_SERVER_URL:-http://127.0.0.1:8080}
WAIT_SECONDS=${LLAMA_SERVER_WAIT_SECONDS:-120}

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

if [ "$#" -eq 0 ]; then
  exec opencode /workspace
fi

exec opencode "$@"
