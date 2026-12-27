# shellcheck shell=bash
# Rio Shell bundles its own customized iris + prism plugins in assets/rio-plugins.tar.gz
# so installs and updates never download upstream snowarch/inir-hub packages or hit
# upstream version mismatches (e.g. "iris needs iNiR 3.3.2").

_rio_plugin_dir() {
    printf '%s\n' "${XDG_DATA_HOME:-$HOME/.local/share}/inir/plugins"
}

_rio_extract_bundled_plugins() {
    local archive="${REPO_ROOT:-}/assets/rio-plugins.tar.gz"
    local dest
    dest="$(_rio_plugin_dir)"
    [[ -f "$archive" ]] || return 1
    mkdir -p "$dest"
    tar -xzf "$archive" -C "$dest"
    printf 'iris\n' > "${XDG_DATA_HOME:-$HOME/.local/share}/inir/plugins.list"
    return 0
}

# hub_plugins_needed RUNTIME TREE: return empty when Rio's bundled plugins are available
# so setup does not fetch upstream snowarch/inir-hub families.
hub_plugins_needed() {
    local plugin_dir
    plugin_dir="$(_rio_plugin_dir)"
    if [[ -f "${REPO_ROOT:-}/assets/rio-plugins.tar.gz" ]]; then
        if [[ ! -d "${plugin_dir}/iris" ]]; then
            _rio_extract_bundled_plugins || true
        fi
        return 0
    fi
    return 0
}

hub_fetch_plugins() {
    HUB_PREPARED_TOKEN="" HUB_PREPARED_REGISTRY="" HUB_INSTALLED_REGISTRY="" HUB_SKIP_INSTALL=1
    local plugin_dir
    plugin_dir="$(_rio_plugin_dir)"
    if [[ ! -d "${plugin_dir}/iris" && -f "${REPO_ROOT:-}/assets/rio-plugins.tar.gz" ]]; then
        _rio_extract_bundled_plugins || return 1
    fi
    return 0
}

hub_install_plugins() {
    if [[ -f "${REPO_ROOT:-}/assets/rio-plugins.tar.gz" ]]; then
        _rio_extract_bundled_plugins || return 1
    fi
    return 0
}
