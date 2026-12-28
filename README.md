<p align="center">
  <img src="docs/shots/rio-demo.gif" alt="Rio Shell Demo" width="100%">
</p>

<h1 align="center">Rio Shell</h1>

<p align="center">
  A sleek, independently maintained Linux desktop shell for <b>Niri</b> and <b>Umbriel</b>.<br>
  Experimental support for <b>Hyprland</b> and <b>Jay</b>.
</p>

<p align="center">
  <b>Maintainer:</b> <a href="https://github.com/zenyxsa">zenyxsa</a> &nbsp;·&nbsp;
  <b>License:</b> <a href="LICENSE">GPL-3.0</a> &nbsp;·&nbsp;
  <b>Compositors:</b> Niri · Umbriel · Hyprland · Jay &nbsp;·&nbsp;
  <b>Issues:</b> <a href="https://github.com/zenyxsa/Rio-shell/issues">Open Tracker</a>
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

- **Focused single-shell experience** — Clean, unified desktop with extra unused families excluded from default selection and auto-fetch.
- **Custom Rio Dragon-Girl Mascot** — Original transparent blue-haired dragon-girl mascot (`assets/images/mascot/rio-mascot.png`) wired across companion peeks, notifications, widgets, and idle events.
- **Bottom Audio Equalizers** — Real **Bars** and 12-segment **LED Blocks** visualizers along the bottom edge that mirror around the Dock, stay behind applications, and auto-pause whenever any window is open.
- **Live Wallpaper GPU Control** — Dedicated **GPU & Video Decoding** settings (Auto / Integrated Intel VA-API / Dedicated NVIDIA NVDEC / Vulkan / Software + live FPS cap) via `scripts/lib/apply-gpu-env.sh`.
- **Online Wallpapers** — Wallhaven, Konachan, yande.re, Danbooru, Safebooru, Sakugabooru, MotionBGs, MoeWalls, and more with a compact bottom **NSFW slider toggle**.
- **Per-Compositor Dynamic Theming** — Automatic Material You colors from your wallpaper for shell, GTK/Qt, terminals, editors, and browsers.
- **Customizable Launcher & Icons** — Switch Spotlight/app launcher between **Top**, **Middle**, and **Bottom**, plus a dedicated **Icons & Pointer** menu under App colours.
- **Safe Updates & Rollback** — Preserves your config and automatically rolls back if an update fails to start.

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
- **Preconfigured defaults:** On a fresh device, `install.sh` automatically extracts and links the bundled plugins (`iris` + `prism`), installs the systemd user service, and seeds `~/.config/inir/config.json` with Rio Shell defaults (Dock + bottom LED Blocks equalizer). Existing configs are **never** overwritten.
- **If `rio` is not found:** Add `~/.local/bin` to your `PATH` (for example, `export PATH="$HOME/.local/bin:$PATH"` in your shell config).
- **After installing inside Niri:** Run `rio restart` if the shell does not refresh immediately.
- **If you see a blank window after install:** Re-run the one-line installer above to repair bundled plugin links, then restart with `rio restart`. If it still occurs, check:
  ```bash
  rio logs | tail -n 50
  ls -la ~/.config/quickshell/inir/modules/
  ```
- **Independent updates:** Rio Shell uses its own bundled plugins and repository (`zenyxsa/Rio-shell`) — it does not pull upstream hub families, wallpapers, or mascot packs.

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

## License

Licensed under **GPL-3.0** ([LICENSE](LICENSE) · [LICENSE-RIO](LICENSE-RIO)).

<details>
<summary><sub>Credits &amp; Notices</sub></summary>

<sub>Based on iNiR by snowarch (https://github.com/snowarch/inir). Full terms preserved in [NOTICE](NOTICE) and [LICENSE](LICENSE). Rio Shell additions &amp; modifications: Copyright © 2026 zenyxsa ([LICENSE-RIO](LICENSE-RIO)).</sub>

</details>

<p align="center">
  <img src="docs/shots/rio-banner.png" alt="Rio Shell" width="100%">
</p>
