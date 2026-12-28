# Optional extras helpers for setup/install flows
# shellcheck shell=bash

inir_get_user_wallpapers_dir() {
  local _xdg_pictures
  _xdg_pictures="$(xdg-user-dir PICTURES 2>/dev/null || true)"
  if [[ -z "$_xdg_pictures" || "$_xdg_pictures" != /* || "$_xdg_pictures" == "$HOME" ]]; then
    _xdg_pictures="$HOME/Pictures"
  fi
  printf '%s' "${_xdg_pictures}/Wallpapers"
}

extras_hybrid_nvidia() {
  local dev vendor devices="" nvidia=false
  for dev in "${INIR_DRM_SYSFS:-/sys/class/drm}"/card[0-9]*/device; do
    [[ -r "$dev/vendor" ]] || continue
    vendor="$(cat "$dev/vendor" 2>/dev/null)"
    devices+="$(readlink -f "$dev")"$'\n'
    [[ "$vendor" == "0x10de" ]] && nvidia=true
  done
  $nvidia && [[ "$(printf '%s' "$devices" | sort -u | grep -c .)" -ge 2 ]]
}

# Which display server the login screen should run on: niri|x11|keep.
#   $1 auto apply mode (ask asks when there is a terminal; otherwise hybrid NVIDIA laptops get niri)
extras_sddm_greeter_mode() {
  local auto_apply_mode="${1:-ask}"
  local hybrid=false
  extras_hybrid_nvidia && hybrid=true
  if [[ "$auto_apply_mode" == "ask" && -t 0 && -t 1 ]]; then
    local niri_label="Wayland with Niri" x11_label="X11 (the distribution's default)" keep_label="Leave it as it is"
    $hybrid && niri_label+=" (recommended: this machine has an NVIDIA GPU next to another one)"
    local choice
    if $hybrid; then
      choice=$(tui_choose "Login screen runs on:" "$niri_label" "$x11_label" "$keep_label")
    else
      choice=$(tui_choose "Login screen runs on:" "$keep_label" "$niri_label" "$x11_label")
    fi >&2
    case "$choice" in
      "$niri_label") echo niri ;;
      "$x11_label") echo x11 ;;
      *) echo keep ;;
    esac
    return 0
  fi
  if $hybrid; then echo niri; else echo keep; fi
}

# Install ii-pixel-sddm via the canonical installer script.
# Args:
#   $1 auto apply mode: ask|yes|no (default: ask)
#   $2 make SDDM the login screen if it is not: yes|no (default: yes; updates pass no)
#   $3 login screen display server: niri|x11|keep (default: ask or detect, extras_sddm_greeter_mode)
extras_install_sddm_theme() {
  local auto_apply_mode="${1:-ask}"
  local enable_service="${2:-yes}"
  local greeter_mode="${3:-}"

  if ! command -v sddm &>/dev/null; then
    log_warning "SDDM not detected. Skipping ii-pixel-sddm setup."
    return 0
  fi

  tui_info "Setting up ii-pixel-sddm login theme..."
  [[ -n "$greeter_mode" ]] || greeter_mode="$(extras_sddm_greeter_mode "$auto_apply_mode")"
  inir_native_cli sddm-theme "$REPO_ROOT" "$auto_apply_mode" "$enable_service" "$greeter_mode" && return 0
  local rc=$?
  log_warning "ii-pixel-sddm setup failed — SDDM config may need manual update"
  log_warning "Try: inir cli sddm-theme \"${REPO_ROOT}\" $auto_apply_mode $enable_service $greeter_mode"
  return "$rc"
}

# Install Rio-Walls image assets into user's wallpapers directory.
# Behavior:
# - clones repo to temp dir (not persisted)
# - copies only image files into destination
# - does not overwrite existing non-empty files
# Output contract:
# - sets global EXTRAS_INIR_WALLS_FIRST_IMAGE to first copied/available image path (or empty)
extras_install_inir_walls() {
  tui_info "Skipping upstream wallpaper pack fetch — Rio Shell is independent."
  EXTRAS_INIR_WALLS_FIRST_IMAGE=""
  return 0
}

# Install / update the "yet-another-monochrome-icon-set" (YAMIS) icon theme by
# dirn-typo. GPL-3, ~23 MiB. Lives in user-scope ($HOME/.local/share/icons) so
# it's available to GTK / Qt without root. Non-intrusive: only installs the
# theme files. The user's current icon theme is NOT touched — they can switch
# via Rio Settings if they want.
#
# Idempotent: clones on first run, fast-forwards on subsequent runs.
extras_install_yamis_icons() {
  local repo_url="https://bitbucket.org/dirn-typo/yet-another-monochrome-icon-set.git"
  local theme_name="yet-another-monochrome-icon-set"
  local dest="${HOME}/.local/share/icons/${theme_name}"

  inir_native_cli setup-assets yamis "$repo_url" "$dest" "${1:-install}" || log_warning "YAMIS installation failed, continuing"
  return 0
}

# Refresh YAMIS icons during `./setup update` — only acts if the user already
# has YAMIS installed. Never installs fresh on update; that's the install
# flow's or extras menu's responsibility.
extras_refresh_yamis_icons_on_update() {
  local dest="${HOME}/.local/share/icons/yet-another-monochrome-icon-set"
  if [[ -d "${dest}/.git" ]]; then
    extras_install_yamis_icons refresh
  fi
}

# Void has no Cloudflare XBPS package; official APT metadata supplies the version,
# artifact path and SHA-256 without executing Debian maintainer scripts.
INIR_WARP_PACKAGES_URL="${INIR_WARP_PACKAGES_URL:-https://pkg.cloudflareclient.com/dists/bookworm/main/binary-amd64/Packages}"
INIR_WARP_REPO_BASE_URL="${INIR_WARP_REPO_BASE_URL:-https://pkg.cloudflareclient.com/}"
INIR_WARP_FALLBACK_VERSION="${INIR_WARP_FALLBACK_VERSION:-2026.7.1377.0}"
INIR_WARP_FALLBACK_FILENAME="${INIR_WARP_FALLBACK_FILENAME:-pool/bookworm/main/c/cloudflare-warp/cloudflare-warp_2026.7.1377.0_amd64.deb}"
INIR_WARP_FALLBACK_SHA256="${INIR_WARP_FALLBACK_SHA256:-95d33c2b4fc42f21c204981c51470a6a679d618fb0b78ee64bdd0db142230c55}"

extras_void_warp_state_file() {
  printf '%s\n' "${XDG_STATE_HOME:-$HOME/.local/state}/inir/warp-provider.json"
}

extras_void_warp_owned() {
  local state_file
  state_file="$(extras_void_warp_state_file)"
  [[ -f "$state_file" ]] && return 0
  [[ -x /usr/local/bin/warp-cli && -f /etc/sv/warp-svc/run ]] \
    && grep -Fq '# Managed by Rio.' /etc/sv/warp-svc/run 2>/dev/null
}

extras_install_void_warp() {
  if [[ -z "${OS_GROUP_ID:-}" ]] && declare -F detect_distro >/dev/null 2>&1; then
    detect_distro
  fi
  if [[ "${OS_GROUP_ID:-}" != void ]]; then
    log_warning "Cloudflare WARP extra is only provided by Rio on Void Linux"
    return 1
  fi
  local rc=0
  inir_native_cli void-warp "${1:-install}" "${ask:-true}" "$(extras_void_warp_state_file)" "${INIR_WARP_PACKAGES_FILE:-}" "$INIR_WARP_PACKAGES_URL" "$INIR_WARP_REPO_BASE_URL" "$INIR_WARP_FALLBACK_VERSION" "$INIR_WARP_FALLBACK_FILENAME" "$INIR_WARP_FALLBACK_SHA256" || rc=$?
  if [[ $rc == 10 ]]; then
    configure_void_warp_service
    return $?
  fi
  return "$rc"
}

extras_refresh_void_warp_on_update() {
  [[ "${INIR_SKIP_WARP_REFRESH:-false}" == true ]] && return 0
  if [[ -z "${OS_GROUP_ID:-}" ]] && declare -F detect_distro >/dev/null 2>&1; then
    detect_distro
  fi
  [[ "${OS_GROUP_ID:-}" == void ]] || return 0
  extras_void_warp_owned || return 0
  extras_install_void_warp refresh
}

# Resolve the latest inir-mascot release tag from the GitHub redirect
# (no API quota involved). Tests and local mirrors can provide an explicit tag.
extras_mascot_latest_tag() {
  return 0
}

extras_mascot_release_base_url() {
  return 0
}

# Rio Shell ships its own bundled mascot (assets/images/mascot/rio-mascot.png) and never fetches upstream art.
EXTRAS_MASCOT_ASSET_RE='^inir-mascot-[a-z0-9]+(-[a-z0-9]+)*\.(png|gif)$'

extras_refresh_mascot_pack_on_update() {
  return 0
}

extras_install_mascot_pack() {
  tui_info "Skipping upstream mascot pack fetch — Rio Shell bundles its own Rio mascot."
  return 0
}

# Install or update Rio Files via the pinned prebuilt tarball, and optionally set it as the default file manager.
extras_install_inir_files() {
  tui_info "Rio Files: native QML + Rust file manager (~2.5 MiB prebuilt, auto-updated by 'inir update')."
  if [[ "$(uname -m)" != "x86_64" ]]; then
    log_warning "Prebuilt Rio Files requires qs-rs (currently x86_64 only)."
    return 0
  fi
  if ! prebuilt_fetch; then
    log_warning "Could not download Rio Files."
    return 1
  fi
  prebuilt_activate
  log_success "Rio Files installed ($(readlink "$(_prebuilt_home)/files/current" 2>/dev/null || echo ready))"

  local set_default="no"
  if [[ -t 0 && -t 1 ]]; then
    local choice
    choice=$(tui_choose "Set Rio Files as your default file manager?" \
      "Yes (folders and browser 'Show in folder' open in Rio Files)" \
      "No (keep my current file manager; you can toggle this anytime in Rio Files Settings)")
    [[ "$choice" == Yes* ]] && set_default="yes"
  fi
  if [[ "$set_default" == "yes" ]]; then
    local data_home="${XDG_DATA_HOME:-$HOME/.local/share}"
    local bin="${HOME}/.local/bin/inir-files"
    [[ -x "$bin" ]] || bin="$(_prebuilt_home)/files/current/bin/inir-files"
    mkdir -p "${data_home}/dbus-1/services"
    printf '[D-BUS Service]\nName=org.freedesktop.FileManager1\nExec=%s --service\n' "$bin" \
      > "${data_home}/dbus-1/services/org.freedesktop.FileManager1.service"
    chmod 644 "${data_home}/dbus-1/services/org.freedesktop.FileManager1.service"
    prebuilt_files_legacy_service
    if command -v xdg-mime >/dev/null 2>&1; then
      mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}"
      xdg-mime default inir-files.desktop inode/directory || true
    fi
    log_success "Rio Files set as default file manager"
  fi
  return 0
}
