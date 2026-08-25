# Halo Custom Edition for Steam Deck

Install Halo Custom Edition, the official 1.10 patch, Halo Refined, and Chimera
with one command. The game gets its own Proton prefix and shortcuts for playing
and hosting LAN games.

## Installation

### 1. Switch to Desktop Mode

1. Press the **STEAM** button.
2. Select **Power**.
3. Select **Switch to Desktop** and wait for the KDE desktop to appear.

In Desktop Mode:

- Move the pointer with the right trackpad and click with **R2**.
- Press **STEAM + X** to show the on-screen keyboard.
- No keyboard interaction is required after starting the command.

### 2. Open a terminal

Select the application launcher in the bottom-left corner, search for
**Konsole**, and open it.

### 3. Run one command

Paste this command into Konsole and press Enter:

```bash
curl -fsSL https://raw.githubusercontent.com/BananaAficionado/halo-ce-steam-deck/main/install.sh | bash
```

The original licence, public legacy key, remaining setup screens, official
1.10 patch, Refined, Chimera, and Steam shortcuts are handled automatically.
The public key is one listed by the archival
[Halo Custom Edition installer guide](https://github.com/HaloCustomEdition/Halo-Custom-Edition-Ultimate-Deluxe-Extreme-Pro-Enhanced-Installer-Guide#installation).

### 4. Return to Gaming Mode

Double-click **Return to Gaming Mode** on the desktop. Halo Custom Edition
should appear in Steam under **Library > Non-Steam**.

If it is missing, return to Desktop Mode, open Steam, select **Add a Game > Add
a Non-Steam Game**, and add **Halo Custom Edition**.

To use the original setup manually instead of automatic screen handling,
download the repository and run `bash halo-ce-deck install --manual-setup`.

## Does SteamOS have a package manager?

Yes. SteamOS includes the **Discover** software centre, which installs Flatpak
apps to the writable part of the Deck. It also has Arch Linux's `pacman`, but
the SteamOS system image is read-only and packages installed with `pacman` may
be removed by a SteamOS update.

This installer deliberately needs neither Discover, `pacman`, `sudo`, nor a
disabled read-only system partition. It uses utilities already included with
SteamOS and Steam's existing Proton installation. If Master Chief Collection
runs on the Deck, the necessary Proton installation will normally already be
available.

Proton is launched inside the matching Valve container: **Steam Linux Runtime
4.0** for Proton 11 or newer, **3.0 (sniper)** for Proton 8-10, or **2.0
(soldier)** for Proton 5.13-7. This avoids host-library errors such as
`GLIBC_2.38 not found` and `wine could not load ntdll.so`. If the required
runtime is missing, the installer names it and gives its Steam app ID. Open
Steam in Desktop Mode, select **Library > Tools**, install that runtime, and
rerun the one-command installer.

See Valve's [Steam Deck Desktop FAQ](https://help.steampowered.com/en/faqs/view/671A-4453-E8D2-323C)
for its current Desktop Mode and software-installation guidance.

## LAN play

To host, open **Halo CE - Host LAN**, then choose:

**Multiplayer > Create Game > LAN**

To join, open Halo CE on another computer on the same network, then choose:

**Multiplayer > Join Game > LAN**

If the game is not visible, allow UDP ports **2302-2303**, disable VPN LAN
blocking, and make sure Wi-Fi client/AP isolation is disabled.

## Other commands

After installation, these commands are available in Desktop Mode:

```bash
~/.local/share/halo-ce/halo-ce-deck run       # Start the game
~/.local/share/halo-ce/halo-ce-deck host      # Start in LAN-host mode
~/.local/share/halo-ce/halo-ce-deck verify    # Check the installation
~/.local/share/halo-ce/halo-ce-deck uninstall # Remove the game and prefix
```

Everything is installed under `~/.local/share/halo-ce`. Downloads are verified
with SHA-256 hashes and cached under `~/.cache/halo-ce-installer`.

## Manual/offline-friendly installation

Instead of the one-line bootstrap, download this repository with **Code >
Download ZIP**, extract it, open Konsole in the extracted folder, and run:

```bash
bash halo-ce-deck install
```

The game files still need to be downloaded once unless they are already in the
installer cache.

### `GLIBC_2.38 not found` or `wine could not load ntdll.so`

Update and rerun the installer using the one-command installation above. Older
versions invoked Proton directly, and version 1.0.1 always selected Runtime 3.
Version 1.0.2 and newer inspect the installed Proton and select its matching
runtime. Do not disable SteamOS's read-only mode or replace its glibc.

To print the selected Proton and runtime versions for troubleshooting:

```bash
~/.local/share/halo-ce/halo-ce-deck diagnose
```

### `Cannot load PidGen.dll`

Close the failed Halo installer and rerun the one-command installation above.
Halo's product-key component requires the legacy Microsoft Visual C++ 6
`mfc42.dll`. Version 1.0.3 and newer installs the official Microsoft runtime
inside Halo's isolated prefix before opening Halo setup. The installer extracts
the official Microsoft cabinets directly because their legacy self-extractors
hang under current Proton Experimental. It does not install anything into
SteamOS itself.

### Installer or repair hangs under Proton Experimental

Version 1.2.0 and newer uses Proton's `run` action for individual helper
commands and disables its Xalia accessibility bridge for this dedicated prefix.
This prevents persistent Wine services and a display-less Xalia process from
blocking registry checks, patching, or repair runs.

## Credits

Inspired by [nix-haloce](https://github.com/conroy-cheers/nix-haloce).
Halo Refined and Chimera belong to their respective authors. Halo and related
names belong to Microsoft and their respective owners.
