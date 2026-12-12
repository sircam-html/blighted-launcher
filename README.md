# BlightedLauncher on NixOS

Ephemeral flake that runs the official **BlightedLauncher 0.1.0** AppImage from
[BlightedEmu/blighted-emu](https://github.com/BlightedEmu/blighted-emu).
Nothing is installed system-wide: the launcher, its GTK/WebKit runtime and its
desktop entry live in the Nix store.

```bash
# local
nix run --refresh .

# after publishing to GitHub
nix run github:sircam-html/blighted-launcher
# use --refresh only after a push, otherwise Nix reuses the cached revision
```

The AppImage bundles WebKitGTK/GTK. The flake only adds the small host tools
the launcher calls by name (`bash`, `bubblewrap`, `dbus`, `glib`, etc.) and
installs the `.desktop` file plus the app icon. `GDK_BACKEND=x11` is the default
because upstream warns the AppImage can crash on Wayland; override it with
`GDK_BACKEND=wayland nix run ...` if it works on your session.

## What it does *not* do

Unlike the [UT4 launcher flake](https://github.com/sircam-html/utx-launcher), this one does **not** install Wine or DXVK and
does **not** touch `~/.local/share/ut4-wine-*`. BlightedLauncher finds your
Steam install and Proton build itself, then starts the patched game under
Proton inside its own `bwrap` sandbox. Proton supplies DXVK; the UT4
prefix/DXVK workaround does not apply here.

## First-time setup

1. Make the patched client with the project's `scripts/patch-client.py`; the
   launcher refuses the retail `NewWorld.exe`.
2. Start Steam and stay logged in (it may be offline).
3. In the launcher's **Options**, set:
   - **Game**: `<Steam>/steamapps/common/New World/Bin64/BlightedNewWorld.exe`
   - **Proton**: a Proton build from `compatibilitytools.d` or `steamapps/common`
   - **Prefix**: a folder of its own, never `compatdata/1063730` (retail)
   - **Steam**: the Steam install folder

Settings are saved in `~/.config/blighted-launcher/settings.json` alongside
saved servers and logins, so they survive launcher/flake updates.

## Version bumps

Change `version` and the `fetchurl` hash in `flake.nix`, commit and push. The
launcher itself also checks `latest.json` from GitHub and offers a signed
self-update.
