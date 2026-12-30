<p align="center">
  <img src="docs/shots/rio-demo.gif" alt="Rio Shell Demo" width="100%">
</p>

<h1 align="center">Rio Shell</h1>

<p align="center">
  <strong>A sleek, independently maintained Linux desktop shell — GPU-rendered in Quickshell &amp; Qt6 for Niri &amp; Umbriel.</strong>
</p>

<p align="center">
  <a href="https://github.com/zenyxsa/Rio-shell/releases"><img src="https://img.shields.io/badge/release-v1.1.3-b4a0ff?style=flat-square&labelColor=3d3d42" alt="Release v1.1.3"></a>
  <img src="https://img.shields.io/badge/Linux-Wayland-2f81f7?style=flat-square&labelColor=3d3d42" alt="Linux Wayland">
  <img src="https://img.shields.io/badge/compositors-Niri%20%7C%20Umbriel-7aa2f7?style=flat-square&labelColor=3d3d42" alt="Niri | Umbriel">
  <img src="https://img.shields.io/badge/built%20with-Quickshell%20%26%20Qt6-41cd52?style=flat-square&labelColor=3d3d42" alt="Built with Quickshell and Qt6">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-2ecc71?style=flat-square&labelColor=3d3d42" alt="License GPL-3.0"></a>
  <a href="https://github.com/zenyxsa"><img src="https://img.shields.io/badge/by-ZenyxSA-f472b6?style=flat-square&labelColor=3d3d42" alt="By ZenyxSA"></a>
</p>

<p align="center">
  Experimental support for <b>Hyprland</b> and <b>Jay</b> &nbsp;·&nbsp;
  <a href="https://github.com/zenyxsa/Rio-shell/issues">Issues</a>
</p>

<p align="center">
  <a href="#screenshots">Screenshots</a> ·
  <a href="#features">Features</a> ·
  <a href="#install">Install</a> ·
  <a href="#cli-commands">CLI</a> ·
  <a href="#license">License</a>
</p>

---

## Screenshots

<table>
  <tr>
    <td width="50%"><img src="docs/shots/rio-desktop.jpg" alt="Desktop" width="100%"><br><sub><b>Desktop</b> · Island, glass frame, media card & dock</sub></td>
    <td width="50%"><img src="docs/shots/rio-terminal.jpg" alt="Terminal & Cava" width="100%"><br><sub><b>Terminal</b> · Dynamic wallpaper colors, fastfetch & cava</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/shots/rio-wallpapers.jpg" alt="Online Wallpapers" width="100%"><br><sub><b>Online Wallpapers</b> · Live & static galleries with compact NSFW toggle</sub></td>
    <td width="50%"><img src="docs/shots/rio-settings-home.jpg" alt="Settings Home" width="100%"><br><sub><b>Settings</b> · Quick toggles, live previews & unified control</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/shots/rio-island-designs.jpg" alt="Island Designs" width="100%"><br><sub><b>Island Designs</b> · Halo, Ledger, Tiles, Dial, Aura, Status, World & more</sub></td>
    <td width="50%"><img src="docs/shots/rio-style-presets.jpg" alt="Style Presets" width="100%"><br><sub><b>Style Presets</b> · Rio, Liquid Glass, Frost, Obsidian, Aurora, Terminal, Y2K</sub></td>
  </tr>
</table>

## Features

- **Independent Rio Marketplace (ZenyxSA)** — Offline-safe, manifest-based catalog (`defaults/marketplace/catalog.json` + `scripts/lib/marketplace.py`) with 9 verified items, custom 16:9 dark-glass preview thumbnails, live compatibility/dependency checks, rollback backups, and audit logs.
- **Click-to-Minimize Dock + Genie Animation** — Tap the focused open app in the Dock to minimize it and tap again to restore, with a smooth GPU-composited genie animation (`ScreencopyView` + `BezierSpline` curves) and dimmed minimized icons.
- **Bottom Audio Equalizers** — Real **Bars** and 12-segment **LED Blocks** visualizers along the bottom edge that dynamically track the live Dock width (zero overlap when opening more apps), stay behind applications, and auto-pause whenever any window is open.
- **Native `rio.service` & Independent CLI** — Managed cleanly via `assets/systemd/rio.service` with auto-start compositor wiring, drop-in migration, and standalone `rio` commands.
- **Custom Rio Dragon-Girl Mascot** — Original transparent blue-haired dragon-girl mascot (`assets/images/mascot/rio-mascot.png`) wired across companion peeks, notifications, widgets, and idle events.
- **Live Wallpaper GPU Control** — Dedicated **GPU & Video Decoding** settings (Auto / Integrated Intel VA-API / Dedicated NVIDIA NVDEC / Vulkan / Software + live FPS cap) via `scripts/lib/apply-gpu-env.sh`.
- **Online Wallpapers** — Wallhaven, Konachan, yande.re, Danbooru, Safebooru, Sakugabooru, MotionBGs, MoeWalls, and more with a compact bottom **NSFW slider toggle**.
- **Per-Compositor Dynamic Theming** — Automatic Material You colors from your wallpaper for shell, GTK/Qt, terminals, editors, and browsers.
- **Customizable Launcher & Icons** — Switch Spotlight/app launcher between **Top**, **Middle**, and **Bottom**, plus a dedicated **Icons & Pointer** menu under App colours.
- **Safe Updates & Rollback** — Preserves your config and automatically migrates legacy service units and drop-ins.

## Install

### One-line install

```bash
curl -fsSL https://raw.githubusercontent.com/zenyxsa/Rio-shell/main/install.sh | bash
```

Skip system packages if you manage them yourself:

```bash
curl -fsSL https://raw.githubusercontent.com/zenyxsa/Rio-shell/main/install.sh | bash -s -- --skip-deps
```

### Manual install

```bash
git clone https://github.com/zenyxsa/Rio-shell.git
cd Rio-shell
./setup install
```

Supported distributions: **Arch Linux**, **Fedora**, **Debian**, **Ubuntu**, **Void**, **AerynOS**, and **NixOS**. See [docs/INSTALL.md](docs/INSTALL.md).

### Precautions & Troubleshooting

- **Requirements:** Make sure `git` and `curl` are installed before running the one-line installer.
- **Preconfigured defaults:** On a fresh device, `install.sh` automatically extracts and links bundled plugins (`iris` + `prism`), installs & enables `rio.service` for compositor autostart (and migrates any legacy `inir.service` / `inir.service.d/` drop-ins), and seeds `~/.config/inir/config.json` with Rio Shell defaults (`status` Island, Dock, `surround`, and bottom LED Blocks equalizer). Existing configs are **never** overwritten.
- **If `rio` is not found:** Add `~/.local/bin` to your `PATH` (for example, `export PATH="$HOME/.local/bin:$PATH"` in your shell config).
- **No manual start needed:** When run inside a live Wayland/Niri session, `install.sh` starts `rio.service` automatically. If you want to refresh it manually, run `rio restart`.
- **If `git clone` says `Rio-shell` already exists:** Use the one-line installer above (it updates existing checkouts safely), or run `cd ~/Rio-shell && git pull && ./setup install`.
- **If you see a blank window after install:** Re-run the one-line installer above to repair bundled plugin links, then run `rio restart`. If it still occurs, check:
  ```bash
  niri msg windows
  rio logs -n 50
  ls -la ~/.config/quickshell/inir/modules/
  ```
- **Independent updates:** Rio Shell uses its own bundled plugins, local marketplace, and repository (`zenyxsa/Rio-shell`) — it does not pull upstream hub families, wallpapers, or mascot packs.

## CLI Commands

```bash
rio run               # Start or restart Rio Shell (rio.service)
rio restart           # Restart rio.service
rio stop              # Stop rio.service
rio status            # Show rio.service status
rio logs              # View shell logs (journalctl -u rio.service)
rio update            # Update Rio Shell from zenyxsa/Rio-shell (--check / --sync)
rio doctor            # Check runtime files, plugin links, config, and service
rio marketplace check # Validate the Rio Marketplace catalog (status|install|remove|update|logs)
rio settings          # Toggle Rio Shell Settings
rio welcome           # Open the Welcome to Rio-Shell screen
rio mascot poke       # Summon the Rio mascot on screen
rio rollback          # Restore the previous snapshot
rio help              # Show all commands
```

## License

Licensed under **GPL-3.0** ([LICENSE](LICENSE) · [LICENSE-RIO](LICENSE-RIO)).

<details>
<summary><sub>Credits &amp; Notices</sub></summary>

<sub>Based on iNiR by snowarch (https://github.com/snowarch/inir). Full terms preserved in [NOTICE](NOTICE) and [LICENSE](LICENSE). Rio Shell additions &amp; modifications: Copyright © 2026 zenyxsa ([LICENSE-RIO](LICENSE-RIO)).</sub>

</details>

<p align="center">
  <img src="docs/shots/rio-banner.png" alt="Rio Shell" width="100%">
</p>
