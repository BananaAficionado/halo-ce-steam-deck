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
grep -Fq 'SteamLinuxRuntime_sniper' "$manager"
grep -Fq 'SteamLinuxRuntime_4' "$manager"
grep -Fq -- '--verb=waitforexitandrun' "$manager"
grep -Fq 'VC6RedistSetup_deu.exe' "$manager"
grep -Fq 'mfc42.dll' "$manager"
grep -Fq 'AutoHotkey_2.0.26.zip' "$manager"
grep -Fq 'prompt_halo_key' "$manager"

fake_root="$test_home/Halo Root"
fake_steam="$test_home/.local/share/Steam"
fake_proton="$fake_steam/steamapps/common/Proton 9.0/proton"
fake_runtime="$fake_steam/steamapps/common/SteamLinuxRuntime_sniper/_v2-entry-point"
fake_game="$fake_root/compatdata/pfx/drive_c/Program Files (x86)/Microsoft Games/Halo Custom Edition"
mkdir -p "$(dirname "$fake_proton")" "$(dirname "$fake_runtime")" "$fake_game"
touch "$fake_game/haloce.exe"
cat > "$fake_proton" <<'EOF'
#!/usr/bin/env bash
exit 99
EOF
cat > "$fake_runtime" <<'EOF'
#!/usr/bin/env bash
printf 'runtime=%s\n' "$*"
printf 'tool_paths=%s\n' "$STEAM_COMPAT_TOOL_PATHS"
EOF
chmod +x "$fake_proton" "$fake_runtime"
mkdir -p "$fake_root"
cat > "$fake_root/config" <<EOF
proton=$fake_proton
game_dir=$fake_game
steam_root=$fake_steam
EOF
runtime_output="$(HOME="$test_home" bash "$manager" run --root "$fake_root")"
grep -Fq -- '--verb=waitforexitandrun --' <<< "$runtime_output"
grep -Fq 'Proton 9.0/proton waitforexitandrun' <<< "$runtime_output"
grep -Fq 'SteamLinuxRuntime_sniper' <<< "$runtime_output"

experimental_root="$test_home/Experimental Halo"
experimental_proton="$fake_steam/steamapps/common/Proton - Experimental/proton"
runtime4="$fake_steam/steamapps/common/SteamLinuxRuntime_4/_v2-entry-point"
experimental_game="$experimental_root/compatdata/pfx/drive_c/Program Files (x86)/Microsoft Games/Halo Custom Edition"
mkdir -p "$(dirname "$experimental_proton")" "$(dirname "$runtime4")" "$experimental_game"
touch "$experimental_game/haloce.exe"
cp "$fake_proton" "$experimental_proton"
cp "$fake_runtime" "$runtime4"
cat > "$(dirname "$experimental_proton")/toolmanifest.vdf" <<'EOF'
"manifest"
{
  "require_tool_appid" "4183110"
}
EOF
mkdir -p "$experimental_root"
cat > "$experimental_root/config" <<EOF
proton=$experimental_proton
game_dir=$experimental_game
steam_root=$fake_steam
EOF
experimental_output="$(HOME="$test_home" bash "$manager" run --root "$experimental_root")"
grep -Fq 'SteamLinuxRuntime_4' <<< "$experimental_output"
grep -Fq 'Proton - Experimental/proton waitforexitandrun' <<< "$experimental_output"

if grep -Eiq 'Send,[[:space:]]*[A-Z0-9]{25}|product.?key=[A-Z0-9]{25}' "$manager"; then
  printf 'The manager appears to contain a product key.\n' >&2
  exit 1
fi

printf 'Smoke tests passed.\n'
