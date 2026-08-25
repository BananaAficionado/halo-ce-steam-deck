#!/usr/bin/env bash
# One-command bootstrap for halo-ce-deck.
set -Eeuo pipefail

readonly MANAGER_URL="https://raw.githubusercontent.com/BananaAficionado/halo-ce-steam-deck/main/halo-ce-deck"

command -v curl >/dev/null 2>&1 || {
  printf 'Error: curl is required but was not found.\n' >&2
  exit 1
}

bootstrap_dir="$(mktemp -d)"
cleanup() { rm -rf "$bootstrap_dir"; }
trap cleanup EXIT

printf 'Downloading the Halo CE Steam Deck installer...\n'
curl --fail --silent --show-error --location --retry 3 \
  --output "$bootstrap_dir/halo-ce-deck" "$MANAGER_URL"

bash "$bootstrap_dir/halo-ce-deck" install "$@"
