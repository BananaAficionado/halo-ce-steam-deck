#!/usr/bin/env bash
set -Eeuo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
manager="$repo_root/halo-ce-deck"
bootstrap="$repo_root/install.sh"
test_home="$(mktemp -d)"
trap 'rm -rf "$test_home"' EXIT

bash -n "$manager"
bash -n "$bootstrap"
help_output="$(HOME="$test_home" bash "$manager" help)"
grep -Fq 'install       Install or repair' <<< "$help_output"

path_output="$(HOME="$test_home" bash "$manager" paths --root "$test_home/Custom Halo")"
grep -Fq "root=$test_home/Custom Halo" <<< "$path_output"
grep -Fq "prefix=$test_home/Custom Halo/compatdata/pfx" <<< "$path_output"
grep -Fq 'halo-ce-steam-deck/main/halo-ce-deck' "$bootstrap"

if grep -Eiq 'Send,[[:space:]]*[A-Z0-9]{25}|product.?key=[A-Z0-9]{25}' "$manager"; then
  printf 'The manager appears to contain a product key.\n' >&2
  exit 1
fi

printf 'Smoke tests passed.\n'
