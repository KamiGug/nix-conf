#!/usr/bin/env bash
set -euo pipefail

config_file="${FORGEJO_RUNNER_CONFIG:-/etc/forgejo-runner/config.yml}"
runner_file="${FORGEJO_RUNNER_FILE:-/data/.runner}"
token_file="${FORGEJO_RUNNER_TOKEN_FILE:-/data/registration-token}"

if [ ! -s "$runner_file" ]; then
  if [ ! -s "$token_file" ]; then
    printf '%s\n' "forgejo-runner: no registration at $runner_file and no token at $token_file" >&2
    printf '%s\n' "forgejo-runner: create a runner in Forgejo and write its token to $token_file" >&2
    exit 1
  fi

  /bin/forgejo-runner register \
    --no-interactive \
    --config "$config_file" \
    --instance "${FORGEJO_RUNNER_URL}" \
    --token "$(cat "$token_file")" \
    --name "${FORGEJO_RUNNER_NAME}"

  rm -f "$token_file"
fi

exec "$@"
