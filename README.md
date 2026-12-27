<p align="center">
  <img src="docs/shots/rio-desktop.jpg" alt="Rio Shell Desktop" width="100%">
</p>

<h1 align="center">Rio Shell</h1>

<p align="center">
  A sleek, independently maintained Linux desktop shell for <b>Niri</b> and <b>Umbriel</b>.<br>
  Experimental support for <b>Hyprland</b> and <b>Jay</b>.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Maintainer-zenyxsa-0d1117?style=flat-square" alt="Maintainer: zenyxsa">
  <img src="https://img.shields.io/badge/License-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0">
  <img src="https://img.shields.io/badge/Compositor-Niri%20%7C%20Umbriel-6c5ce7?style=flat-square" alt="Compositor: Niri | Umbriel">
  <a href="https://github.com/zenyxsa/Rio-shell/issues"><img src="https://img.shields.io/github/issues/zenyxsa/Rio-shell?style=flat-square" alt="Issues"></a>
</p>

<p align="center">
  <a href="docs/shots/rio-demo.mp4">Watch Demo</a> ·
  <a href="#screenshots">Screenshots</a> ·
  <a href="#features">Features</a> ·
  <a href="#install">Install</a> ·
  <a href="#cli-commands">CLI</a> ·
  <a href="#license">License</a>
</p>

---

## Demo Video

<p align="center">
  <a href="docs/shots/rio-demo.mp4">
    <img src="docs/shots/rio-desktop.jpg" alt="Watch Rio Shell Demo Video" width="88%">
  </a>
  <br>
  <sub>Click to open the full demo video (<code>docs/shots/rio-demo.mp4</code>)</sub>
</p>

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

- **Focused single-shell experience** — Clean, unified desktop with extra unused families excluded from default selection and auto-fetch.
- **Custom Rio Dragon-Girl Mascot** — Original transparent blue-haired dragon-girl mascot (`assets/images/mascot/rio-mascot.png`) wired across companion peeks, notifications, widgets, and idle events.
- **Bottom Audio Equalizers** — Real **Bars** and 12-segment **LED Blocks** visualizers along the bottom edge that mirror around the Dock, stay behind applications, and auto-pause whenever any window is open.
- **Live Wallpaper GPU Control** — Dedicated **GPU & Video Decoding** settings (Auto / Integrated Intel VA-API / Dedicated NVIDIA NVDEC / Vulkan / Software + live FPS cap) via `scripts/lib/apply-gpu-env.sh`.
- **Online Wallpapers** — Wallhaven, Konachan, yande.re, Danbooru, Safebooru, Sakugabooru, MotionBGs, MoeWalls, and more with a compact bottom **NSFW slider toggle**.
- **Per-Compositor Dynamic Theming** — Automatic Material You colors from your wallpaper for shell, GTK/Qt, terminals, editors, and browsers.
- **Customizable Launcher & Icons** — Switch Spotlight/app launcher between **Top**, **Middle**, and **Bottom**, plus a dedicated **Icons & Pointer** menu under App colours.
- **Safe Updates & Rollback** — Preserves your config and automatically rolls back if an update fails to start.

## Install

```bash
git clone https://github.com/zenyxsa/Rio-shell.git
cd Rio-shell
./setup install
```

Already manage your own system packages?

```bash
./setup install --skip-deps
```

Supported distributions: **Arch Linux**, **Fedora**, **Debian**, **Ubuntu**, **Void**, **AerynOS**, and **NixOS**. See [docs/INSTALL.md](docs/INSTALL.md).

## CLI Commands

```bash
rio run          # Start Rio Shell
rio restart      # Restart the shell service
rio update       # Update Rio Shell
rio doctor       # Diagnose and repair common issues
rio logs         # View shell logs
rio rollback     # Restore the previous snapshot
rio settings     # Open Rio Shell Settings
rio mascot poke  # Summon the Rio mascot on screen
```

## Runtime Dependencies

Rio Shell builds on the following upstream prebuilt runtime components (SHA-256 verified in [`sdata/prebuilt.json`](sdata/prebuilt.json)):

| Component | Repository | Purpose |
|---|---|---|
| `inir-cli` | [snowarch/inir-cli](https://github.com/snowarch/inir-cli) | Native CLI, IPC, doctor, update, and plugin host |
| `qs-rs` | [snowarch/qs-rs](https://github.com/snowarch/qs-rs) | Quickshell runtime (Rust + Qt) |
| `inir-accel` | [snowarch/inir-accel](https://github.com/snowarch/inir-accel) | Background helper (colors, thumbnails, sensors, search) |
| `inir-files` | [snowarch/inir-files](https://github.com/snowarch/inir-files) | Companion file manager |
| Desktop plugin | [snowarch/inir-hub](https://github.com/snowarch/inir-hub) | Underlying desktop surface plugin |

## License

- **Rio Shell additions & modifications:** Copyright © 2026 **zenyxsa** — licensed under **GPL-3.0-or-later** ([LICENSE-RIO](LICENSE-RIO)).
- **Full license & inherited base:** **GPL-3.0** ([LICENSE](LICENSE)) with additional terms in [NOTICE](NOTICE).

Based on iNiR by snowarch (https://github.com/snowarch/inir).
