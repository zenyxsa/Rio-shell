# shellcheck shell=bash
# Rio Shell bundles its own customized iris + prism plugins in assets/rio-plugins.tar.gz
# so installs and updates never download upstream packages or hit version mismatches.

_rio_plugin_data_dir() {
    printf '%s\n' "${XDG_DATA_HOME:-$HOME/.local/share}/inir"
}

_rio_plugin_dir() {
    printf '%s/plugins\n' "$(_rio_plugin_data_dir)"
}

_rio_link_plugins() {
    local runtime="${1:-${II_TARGET:-${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/inir}}"
    local data_dir plugin_dir
    data_dir="$(_rio_plugin_data_dir)"
    plugin_dir="${data_dir}/plugins"
    mkdir -p "${runtime}/modules"
    local p
    for p in iris prism; do
        if [[ -d "${plugin_dir}/${p}" ]]; then
            ln -sfn "${plugin_dir}/${p}" "${runtime}/modules/${p}"
        fi
    done
    printf 'iris\nprism\n' > "${data_dir}/plugins.list"
    if [[ -d "$runtime" ]]; then
        printf 'iris\nprism\n' > "${runtime}/plugins.list"
    fi
}

_rio_extract_bundled_plugins() {
    local archive="${REPO_ROOT:-}/assets/rio-plugins.tar.gz"
    local runtime="${1:-${II_TARGET:-${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/inir}}"
    local dest
    dest="$(_rio_plugin_dir)"
    [[ -f "$archive" ]] || return 1
    mkdir -p "$dest"
    tar -xzf "$archive" -C "$dest" || return 1
    _rio_link_plugins "$runtime"
    return 0
}

# hub_plugins_needed RUNTIME TREE: install/link Rio's bundled plugins locally and
# return empty so setup never fetches upstream hub families.
hub_plugins_needed() {
    local runtime="${1:-${II_TARGET:-${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/inir}}"
    local plugin_dir
    plugin_dir="$(_rio_plugin_dir)"
    if [[ -f "${REPO_ROOT:-}/assets/rio-plugins.tar.gz" ]]; then
        if [[ ! -d "${plugin_dir}/iris" || ! -d "${plugin_dir}/prism" ]]; then
            _rio_extract_bundled_plugins "$runtime" || true
        else
            _rio_link_plugins "$runtime"
        fi
    fi
    return 0
}

hub_fetch_plugins() {
    HUB_PREPARED_TOKEN="" HUB_PREPARED_REGISTRY="" HUB_INSTALLED_REGISTRY="" HUB_SKIP_INSTALL=1
    local plugin_dir
    plugin_dir="$(_rio_plugin_dir)"
    if [[ (! -d "${plugin_dir}/iris" || ! -d "${plugin_dir}/prism") && -f "${REPO_ROOT:-}/assets/rio-plugins.tar.gz" ]]; then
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
