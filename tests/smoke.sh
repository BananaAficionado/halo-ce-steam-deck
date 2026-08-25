#!/usr/bin/env bash
set -Eeuo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
manager="$repo_root/halo-ce-deck"
bootstrap="$repo_root/install.sh"
test_home="$(mktemp -d)"
trap 'rm -rf "$test_home"' EXIT

bash -n "$manager"
bash -n "$bootstrap"
grep -Fq 'readonly TOOL_VERSION="1.2.0"' "$manager"
help_output="$(HOME="$test_home" bash "$manager" help)"
grep -Fq 'install       Install or repair' <<< "$help_output"

path_output="$(HOME="$test_home" bash "$manager" paths --root "$test_home/Custom Halo")"
grep -Fq "root=$test_home/Custom Halo" <<< "$path_output"
grep -Fq "prefix=$test_home/Custom Halo/compatdata/pfx" <<< "$path_output"
grep -Fq 'halo-ce-steam-deck/main/halo-ce-deck' "$bootstrap"
grep -Fq 'SteamLinuxRuntime_sniper' "$manager"
grep -Fq 'SteamLinuxRuntime_4' "$manager"
grep -Fq -- '--verb=waitforexitandrun' "$manager"
[[ "$(grep -Fc 'PROTON_USE_XALIA=0' "$manager")" -eq 2 ]]
if grep -Fq "proton_run 'C:\\windows\\system32\\wineboot.exe' -u" "$manager"; then
  printf 'The manager must not wait for Proton wineboot; it leaves persistent processes.\n' >&2
  exit 1
fi
grep -Fq 'extract_7z "$redist" "$outer_unpack"' "$manager"
grep -Fq 'extract_7z "$inner_redist" "$payload_unpack"' "$manager"
grep -Fq 'mfc42.dll mfc42u.dll msvcirt.dll msvcp60.dll' "$manager"
grep -Fq '(cd "$GAME_DIR" && proton_run "$patch_source")' "$manager"
grep -Fq 'if patch_is_110; then' "$manager"
[[ "$(grep -Fc '/reg:32' "$manager")" -ge 4 ]]
grep -Fq '"$PREFIX/system.reg" "$PREFIX/user.reg"' "$manager"
grep -Fq "grep -aFq 'halo pc 01.00.10.0621'" "$manager"
if grep -Fq 'proton_run "$GAME_DIR/haloupdate.exe"' "$manager"; then
  printf 'The manager must launch the official patch wrapper.\n' >&2
  exit 1
fi
if grep -Fq "proton_run \"\$redist\" '/T:C:" "$manager"; then
  printf 'The manager must extract the VC6 wrapper on the host.\n' >&2
  exit 1
fi
if grep -Fq 'proton_run "$inner_redist"' "$manager"; then
  printf 'The manager must not execute the hanging inner VC6 wrapper.\n' >&2
  exit 1
fi
grep -Fq 'VC6RedistSetup_deu.exe' "$manager"
grep -Fq 'mfc42.dll' "$manager"
grep -Fq 'AutoHotkey_2.0.26.zip' "$manager"
grep -Fq 'DEFAULT_HALO_KEY=' "$manager"
grep -Fq 'ClickButtonByText' "$manager"
grep -Fq 'controlText := Trim(StrReplace(controlText, "&"))' "$manager"
grep -Fq 'if StrLower(controlText) = StrLower(label)' "$manager"
grep -Fq '["I Agree", "Agree", "Accept"]' "$manager"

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
grep -Fq 'Proton 9.0/proton run' <<< "$runtime_output"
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
grep -Fq 'Proton - Experimental/proton run' <<< "$experimental_output"

printf 'Smoke tests passed.\n'
