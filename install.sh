#!/usr/bin/env bash
# Rio Shell — independent one-line installer
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/zenyxsa/Rio-shell/main/install.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/zenyxsa/Rio-shell/main/install.sh | bash -s -- --skip-deps
set -euo pipefail

REPO_URL="${RIO_REPO_URL:-https://github.com/zenyxsa/Rio-shell.git}"
BRANCH="${RIO_BRANCH:-main}"
INSTALL_DIR="${RIO_INSTALL_DIR:-$HOME/.local/src/Rio-shell}"
BIN_DIR="${XDG_BIN_HOME:-$HOME/.local/bin}"

say() { printf '\033[1;35m[Rio Shell]\033[0m %s\n' "$*"; }
ok()  { printf '\033[1;32m[Rio Shell]\033[0m %s\n' "$*"; }
err() { printf '\033[1;31m[Rio Shell]\033[0m %s\n' "$*" >&2; }

printf '\n'
printf '\033[1;35m  ╭─────────────────────────────────────────────╮\033[0m\n'
printf '\033[1;35m  │   Rio Shell · github.com/zenyxsa/Rio-shell  │\033[0m\n'
printf '\033[1;35m  ╰─────────────────────────────────────────────╯\033[0m\n'
printf '\n'

if ! command -v git >/dev/null 2>&1; then
    err "git is required. Install git and re-run this command."
    exit 1
fi

mkdir -p "$(dirname "$INSTALL_DIR")" "$BIN_DIR"

if [[ -d "$INSTALL_DIR/.git" ]]; then
    say "Updating existing Rio Shell checkout at $INSTALL_DIR..."
    git -C "$INSTALL_DIR" remote set-url origin "$REPO_URL" 2>/dev/null || git -C "$INSTALL_DIR" remote add origin "$REPO_URL"
    git -C "$INSTALL_DIR" fetch --depth 1 origin "$BRANCH"
    git -C "$INSTALL_DIR" reset --hard "origin/$BRANCH"
else
    say "Cloning Rio Shell from $REPO_URL ($BRANCH)..."
    git clone --depth 1 --branch "$BRANCH" "$REPO_URL" "$INSTALL_DIR"
fi

chmod +x "$INSTALL_DIR/setup" "$INSTALL_DIR/scripts/rio" 2>/dev/null || true

if [[ -f "$INSTALL_DIR/assets/rio-plugins.tar.gz" ]]; then
    DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/inir"
    say "Installing bundled Rio Shell plugins..."
    mkdir -p "$DATA_DIR/plugins"
    tar -xzf "$INSTALL_DIR/assets/rio-plugins.tar.gz" -C "$DATA_DIR/plugins"
    printf 'iris\nprism\n' > "$DATA_DIR/plugins.list"
fi

say "Installing rio command to $BIN_DIR/rio..."
install -Dm755 "$INSTALL_DIR/scripts/rio" "$BIN_DIR/rio"

say "Running Rio Shell setup..."
cd "$INSTALL_DIR"
export RIO_REPO_ROOT="$INSTALL_DIR"
export INIR_REPO_ROOT="$INSTALL_DIR"
export INIR_CLI_DELEGATED=1
bash ./setup install "$@"

# Ensure ~/.local/bin/rio always points to the independent Rio Shell updater/CLI.
install -Dm755 "$INSTALL_DIR/scripts/rio" "$BIN_DIR/rio"

# Guarantee bundled iris + prism plugins are linked into the live runtime even
# if setup exited early or ran with --skip-deps on a fresh device.
RUNTIME_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/inir"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/inir"
CONFIG_FILE="$CONFIG_DIR/config.json"
if [[ -f "$INSTALL_DIR/assets/rio-plugins.tar.gz" ]]; then
    DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/inir"
    mkdir -p "$DATA_DIR/plugins" "$RUNTIME_DIR/modules"
    if [[ ! -d "$DATA_DIR/plugins/iris" || ! -d "$DATA_DIR/plugins/prism" ]]; then
        tar -xzf "$INSTALL_DIR/assets/rio-plugins.tar.gz" -C "$DATA_DIR/plugins"
    fi
    for _p in iris prism; do
        [[ -d "$DATA_DIR/plugins/$_p" ]] && ln -sfn "$DATA_DIR/plugins/$_p" "$RUNTIME_DIR/modules/$_p"
    done
    printf 'iris\nprism\n' > "$DATA_DIR/plugins.list"
    printf 'iris\nprism\n' > "$RUNTIME_DIR/plugins.list"
fi

# Seed a preconfigured Rio Shell config on fresh devices (never overwrites an existing config).
if [[ ! -f "$CONFIG_FILE" && -f "$INSTALL_DIR/defaults/config.json" ]]; then
    say "Applying preconfigured Rio Shell defaults..."
    mkdir -p "$CONFIG_DIR"
    if command -v jq >/dev/null 2>&1; then
        jq '
            .panelFamily = "iris"
            | .familyCycle = ["iris"]
            | .iris.bar.design = "status"
            | .iris.surround.music = "widget"
            | .iris.surround.musicEdges = "all"
            | .iris.surround.radius = 34
            | .iris.surround.thickness = 12
            | .iris.dock.launcher = true
            | .iris.dock.notch = true
            | .iris.dock.autoHide = false
            | .iris.dock.reserveSpace = true
            | .background.edgeWidgets.organic.enable = true
            | .background.edgeWidgets.organic.shape = "flow"
            | .background.edgeWidgets.organic.opacity = 100
            | .background.edgeWidgets.organic.edges = ["bottom"]
        ' "$INSTALL_DIR/defaults/config.json" > "$CONFIG_FILE"
    else
        cp -a "$INSTALL_DIR/defaults/config.json" "$CONFIG_FILE"
    fi
fi

# Ensure bundled systemd user service is installed, wired to compositor autostart,
# and started immediately on fresh devices so no manual start is needed.
SERVICE_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
if [[ -f "$INSTALL_DIR/assets/systemd/rio.service" ]] && command -v systemctl >/dev/null 2>&1; then
    mkdir -p "$SERVICE_DIR"
    cp -a "$INSTALL_DIR/assets/systemd/rio.service" "$SERVICE_DIR/rio.service"
    # Migrate ExecStart path to the installed launcher if /usr/bin/inir is absent.
    if [[ ! -x /usr/bin/inir ]]; then
        _inir_bin="${XDG_BIN_HOME:-$HOME/.local/bin}/inir"
        [[ -x "$_inir_bin" ]] || _inir_bin="$(command -v inir 2>/dev/null || true)"
        [[ -n "$_inir_bin" && -x "$_inir_bin" ]] && sed -i "s|/usr/bin/inir|${_inir_bin}|g" "$SERVICE_DIR/rio.service"
    fi
    # Migrate any existing GPU drop-in config from legacy inir.service.d.
    if [[ -d "$SERVICE_DIR/inir.service.d" ]]; then
        mkdir -p "$SERVICE_DIR/rio.service.d"
        cp -rn "$SERVICE_DIR/inir.service.d/." "$SERVICE_DIR/rio.service.d/" 2>/dev/null || true
    fi
    # Migrate away from legacy inir.service (avoid duplicate BusName conflict and double-start).
    rm -f "$SERVICE_DIR/niri.service.wants/inir.service" \
          "$SERVICE_DIR/umbriel.service.wants/inir.service" \
          "$SERVICE_DIR/hyprland-session.target.wants/inir.service"
    [[ -f "$SERVICE_DIR/inir.service" ]] && mv -f "$SERVICE_DIR/inir.service" "$SERVICE_DIR/inir.service.bak"
    mkdir -p "$SERVICE_DIR/niri.service.wants"
    ln -sfn "$SERVICE_DIR/rio.service" "$SERVICE_DIR/niri.service.wants/rio.service"
    command -v umbriel >/dev/null 2>&1 && {
        mkdir -p "$SERVICE_DIR/umbriel.service.wants"
        ln -sfn "$SERVICE_DIR/rio.service" "$SERVICE_DIR/umbriel.service.wants/rio.service"
    }
    command -v Hyprland >/dev/null 2>&1 && {
        mkdir -p "$SERVICE_DIR/hyprland-session.target.wants"
        ln -sfn "$SERVICE_DIR/rio.service" "$SERVICE_DIR/hyprland-session.target.wants/rio.service"
    }
    systemctl --user daemon-reload >/dev/null 2>&1 || true
    if [[ -n "${NIRI_SOCKET:-}${WAYLAND_DISPLAY:-}" ]]; then
        say "Starting Rio Shell service..."
        systemctl --user stop inir.service >/dev/null 2>&1 || true
        systemctl --user restart rio.service >/dev/null 2>&1 || true
    fi
fi

if ! command -v cava >/dev/null 2>&1; then
    say "Note: 'cava' is not installed — audio visualizers need cava (e.g. sudo pacman -S cava)."
fi

case ":${PATH}:" in
    *":${BIN_DIR}:"*) ;;
    *) say "Note: add $BIN_DIR to your PATH to run 'rio' from any terminal." ;;
esac

printf '\n'
ok "Rio Shell is installed!"
say "Start:  rio run"
say "Update: rio update"
say "Check:  rio doctor"
say "Repo:   https://github.com/zenyxsa/Rio-shell"
printf '\n'
