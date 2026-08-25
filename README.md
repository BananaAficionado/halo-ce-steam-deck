# Halo Custom Edition for Steam Deck

An easy installer for Halo Custom Edition on Steam Deck. It uses Steam's copy
of Proton and installs:

- Halo Custom Edition
- Official patch 1.10
- Halo Refined 5.01
- Chimera 1.0.0r1224
- LAN hosting and joining shortcuts

## Install

1. Switch the Steam Deck to **Desktop Mode**.
2. In Steam, make sure a recent version of Proton is installed.
3. Download this repository with **Code > Download ZIP**, then extract it.
4. Open a terminal inside the extracted folder and run:

```bash
bash halo-ce-deck install
```

5. Follow the original Halo setup windows. Enter your own legitimate original
   Halo PC/Custom Edition key and keep the default installation folder.
6. Let the 1.10 patch finish. Refined and Chimera install automatically.

The installer normally adds **Halo Custom Edition** to Steam. If it does not,
right-click its launcher in Desktop Mode and select **Add to Steam**.

> Master Chief Collection ownership does not include an original Halo PC key.
> This project does not contain shared keys, modified executables, or a key
> check bypass.

## LAN play

To host, open **Halo CE - Host LAN**, then choose:

**Multiplayer > Create Game > LAN**

To join, open Halo CE on another computer connected to the same network, then
choose:

**Multiplayer > Join Game > LAN**

If the game is not visible, allow UDP ports **2302-2303**, disable VPN LAN
blocking, and make sure Wi-Fi client/AP isolation is disabled.

## Other commands

```bash
bash halo-ce-deck run       # Start the game
bash halo-ce-deck host      # Start in LAN-host mode
bash halo-ce-deck verify    # Check the installation
bash halo-ce-deck uninstall # Remove the game and its Proton prefix
```

Everything is installed under `~/.local/share/halo-ce`. Downloads are verified
with SHA-256 hashes and cached under `~/.cache/halo-ce-installer`.

## Credits

Inspired by [nix-haloce](https://github.com/conroy-cheers/nix-haloce).
Halo Refined and Chimera belong to their respective authors. Halo and related
names belong to Microsoft and their respective owners.
