#!/usr/bin/env python3
"""Independent Rio Shell Marketplace Engine (ZenyxSA).

Manifest-based local catalog, compatibility checker, dependency validator,
atomic installer/uninstaller/updater with rollback backups, and JSON API
compatible with services/Hub.qml. Never fetches upstream snowarch/inir-hub
or executes arbitrary downloaded scripts.
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import os
import re
import shutil
import sys
import tarfile
from pathlib import Path
from typing import Any

SAFE_ID_RE = re.compile(r"^[a-z0-9][a-z0-9-]{0,62}[a-z0-9]$|^[a-z0-9]$")


def _xdg(env_key: str, default_rel: str) -> Path:
    val = os.environ.get(env_key, "").strip()
    return Path(val).expanduser() if val else Path.home() / default_rel


def _runtime_dir() -> Path:
    env_rt = os.environ.get("RIO_RUNTIME_DIR") or os.environ.get("INIR_RUNTIME_DIR")
    if env_rt:
        p = Path(env_rt).expanduser()
        if (p / "VERSION").is_file():
            return p
    script_root = Path(__file__).resolve().parents[2]
    if (script_root / "VERSION").is_file():
        return script_root
    return _xdg("XDG_CONFIG_HOME", ".config") / "quickshell" / "inir"


def _config_file() -> Path:
    return _xdg("XDG_CONFIG_HOME", ".config") / "inir" / "config.json"


def _data_dir() -> Path:
    return _xdg("XDG_DATA_HOME", ".local/share") / "inir"


def _market_dir() -> Path:
    d = _xdg("XDG_DATA_HOME", ".local/share") / "rio" / "marketplace"
    d.mkdir(parents=True, exist_ok=True)
    return d


def _state_file() -> Path:
    return _market_dir() / "state.json"


def _backup_dir() -> Path:
    d = _market_dir() / "backups"
    d.mkdir(parents=True, exist_ok=True)
    return d


def _log_file() -> Path:
    return _market_dir() / "install.log"


def _log(msg: str) -> None:
    ts = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    try:
        with _log_file().open("a", encoding="utf-8") as fh:
            fh.write(f"[{ts}] {msg}\n")
    except OSError:
        pass


def _parse_ver(v: str) -> tuple[int, ...]:
    nums = [int(x) for x in re.findall(r"\d+", str(v or "0"))[:3]]
    while len(nums) < 3:
        nums.append(0)
    return tuple(nums)


def _rio_version(rt: Path) -> str:
    vf = rt / "VERSION"
    if vf.is_file():
        return vf.read_text(encoding="utf-8", errors="ignore").strip()
    return "0.0.0"


def _load_json(path: Path, default: Any) -> Any:
    if not path.is_file():
        return default
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except Exception:
        return default


def _save_json_atomic(path: Path, data: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(path.suffix + ".tmp")
    tmp.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    tmp.replace(path)


def _load_catalog(rt: Path) -> dict[str, Any]:
    return _load_json(rt / "defaults" / "marketplace" / "catalog.json", {"schema": 1, "items": []})


def _load_state() -> dict[str, Any]:
    return _load_json(_state_file(), {"installed": {}})


def _get_nested(obj: dict[str, Any], dotted: str, default: Any = None) -> Any:
    cur: Any = obj
    for part in dotted.split("."):
        if isinstance(cur, dict) and part in cur:
            cur = cur[part]
        else:
            return default
    return cur


def _set_nested(obj: dict[str, Any], dotted: str, value: Any) -> None:
    parts = dotted.split(".")
    cur: dict[str, Any] = obj
    for part in parts[:-1]:
        if not isinstance(cur.get(part), dict):
            cur[part] = {}
        cur = cur[part]
    cur[parts[-1]] = value


def _check_path_safe(target: Path) -> bool:
    resolved = target.expanduser().resolve(strict=False)
    home = Path.home().resolve()
    try:
        resolved.relative_to(home)
        return True
    except ValueError:
        return False


def _resolve_source(rt: Path, rel: str) -> Path:
    p = (rt / rel).resolve(strict=False)
    p.relative_to(rt.resolve())
    return p


def _check_dependencies(rt: Path, item: dict[str, Any]) -> list[str]:
    deps = item.get("dependencies") or {}
    missing: list[str] = []
    for b in deps.get("bins") or []:
        if not shutil.which(str(b)):
            missing.append(f"binary:{b}")
    for rel in deps.get("files") or []:
        try:
            p = _resolve_source(rt, str(rel))
        except ValueError:
            missing.append(f"invalid-path:{rel}")
            continue
        if not p.exists():
            missing.append(f"file:{rel}")
    for pdir in deps.get("pluginDirs") or []:
        if not Path(str(pdir)).expanduser().exists():
            missing.append(f"plugin:{pdir}")
    for pid in deps.get("plugins") or []:
        if not (_data_dir() / "plugins" / str(pid)).is_dir():
            missing.append(f"plugin:{pid}")
    return missing


def _detect_installed(rt: Path, item: dict[str, Any], state: dict[str, Any], cfg: dict[str, Any]) -> tuple[bool, str]:
    iid = str(item.get("id", ""))
    inst_spec = item.get("install") or {}
    itype = inst_spec.get("type", "")
    rec = (state.get("installed") or {}).get(iid)

    if itype == "bundled-plugin":
        pid = str(inst_spec.get("pluginId", iid))
        if (_data_dir() / "plugins" / pid).is_dir() or (rt / "modules" / pid).exists():
            return True, str((rec or {}).get("version") or item.get("version", ""))
        return False, ""
    if itype == "link-existing-plugin":
        pid = str(inst_spec.get("pluginId", iid))
        live_link = rt / "modules" / pid
        if live_link.exists() or rec:
            return True, str((rec or {}).get("version") or item.get("version", ""))
        return False, ""
    if itype == "config-toggle":
        patch = inst_spec.get("enablePatch") or {}
        if patch and all(_get_nested(cfg, k) == v for k, v in patch.items()):
            return True, str((rec or {}).get("version") or item.get("version", ""))
        return False, ""
    if itype in ("copy-dir", "copy-file"):
        target = Path(str(inst_spec.get("target", ""))).expanduser()
        if target.exists():
            return True, str((rec or {}).get("version") or item.get("version", ""))
        return False, ""
    return bool(rec), str((rec or {}).get("version", "")) if rec else ""


def _build_item_status(rt: Path, rio_ver: str, item: dict[str, Any], state: dict[str, Any], cfg: dict[str, Any]) -> dict[str, Any]:
    missing_deps = _check_dependencies(rt, item)
    min_ver = str(item.get("minRioVersion") or "0.0.0")
    ver_ok = _parse_ver(rio_ver) >= _parse_ver(min_ver)
    installed, installed_ver = _detect_installed(rt, item, state, cfg)
    compatible = ver_ok and (len(missing_deps) == 0 or installed)
    reason = ""
    if not ver_ok:
        reason = f"Needs Rio {min_ver}"
    elif missing_deps and not installed:
        reason = "Missing: " + ", ".join(missing_deps)

    shot_rel = str(item.get("shot") or "")
    shot_url = ""
    if shot_rel:
        shot_path = rt / shot_rel
        if shot_path.is_file():
            shot_url = shot_path.resolve().as_uri()

    out = dict(item)
    out.update({
        "installed": installed_ver if installed else "",
        "update": bool(installed and _parse_ver(item.get("version", "0")) > _parse_ver(installed_ver or "0")),
        "compatible": compatible,
        "requires": min_ver,
        "missingDependencies": missing_deps,
        "compatibilityNote": reason,
        "conflict": False,
        "blocked": False,
        "installedBlocked": False,
        "sourceOffline": False,
        "orphan": False,
        "preview": shot_url,
        "previewUrl": shot_url,
    })
    return out


def cmd_status(rt: Path, cached: bool = False) -> int:
    rio_ver = _rio_version(rt)
    catalog = _load_catalog(rt)
    state = _load_state()
    cfg = _load_json(_config_file(), {})
    raw_items = catalog.get("items") or []
    items = [
        _build_item_status(rt, rio_ver, it, state, cfg)
        for it in raw_items
        if isinstance(it, dict) and SAFE_ID_RE.match(str(it.get("id", "")))
    ]
    updates = sum(1 for it in items if it.get("update") and it.get("compatible"))
    reply = {
        "ok": True,
        "brand": "ZenyxSA",
        "marketplace": "Rio Marketplace",
        "inir": rio_ver,
        "rio": rio_ver,
        "cached": cached,
        "updates": updates,
        "sources": [
            {
                "name": "Rio Marketplace (ZenyxSA)",
                "url": str(catalog.get("repository") or "https://github.com/zenyxsa/Rio-shell"),
                "count": len(items),
                "error": "",
            }
        ],
        "items": items,
    }
    print(json.dumps(reply, ensure_ascii=False))
    return 0


def _write_plugins_list(rt: Path, plugin_id: str, add: bool) -> None:
    for pfile in (_data_dir() / "plugins.list", rt / "plugins.list"):
        existing: list[str] = []
        if pfile.is_file():
            existing = [ln.strip() for ln in pfile.read_text(encoding="utf-8", errors="ignore").splitlines() if ln.strip()]
        if add and plugin_id not in existing:
            existing.append(plugin_id)
        elif not add:
            existing = [x for x in existing if x != plugin_id]
        pfile.parent.mkdir(parents=True, exist_ok=True)
        pfile.write_text("\n".join(existing) + ("\n" if existing else ""), encoding="utf-8")


def _extract_plugin_from_archive(rt: Path, archive_rel: str, plugin_id: str) -> None:
    archive = _resolve_source(rt, archive_rel)
    dest = _data_dir() / "plugins"
    dest.mkdir(parents=True, exist_ok=True)
    prefix = plugin_id + "/"
    with tarfile.open(archive, "r:gz") as tf:
        members = []
        for m in tf.getmembers():
            if not m.name.startswith(prefix):
                continue
            target_path = (dest / m.name).resolve(strict=False)
            target_path.relative_to(dest.resolve())
            members.append(m)
        if not members:
            raise RuntimeError(f"Plugin '{plugin_id}' not found in {archive_rel}")
        tf.extractall(dest, members=members)
    link_target = rt / "modules" / plugin_id
    link_target.parent.mkdir(parents=True, exist_ok=True)
    if link_target.is_symlink() or link_target.exists():
        if link_target.is_symlink() or link_target.is_file():
            link_target.unlink()
    if not link_target.exists():
        link_target.symlink_to(dest / plugin_id)
    _write_plugins_list(rt, plugin_id, add=True)


def _backup_target(iid: str, target: Path) -> str:
    if not target.exists():
        return ""
    stamp = dt.datetime.now(dt.timezone.utc).strftime("%Y%m%d%H%M%S")
    bpath = _backup_dir() / f"{iid}-{stamp}"
    if target.is_dir():
        shutil.copytree(target, bpath)
    else:
        shutil.copy2(target, bpath)
    return str(bpath)


def _find_item(rt: Path, iid: str) -> dict[str, Any] | None:
    if not SAFE_ID_RE.match(iid):
        return None
    for it in (_load_catalog(rt).get("items") or []):
        if isinstance(it, dict) and str(it.get("id", "")) == iid:
            return it
    return None


def cmd_install_or_update(rt: Path, iid: str, verb: str) -> int:
    item = _find_item(rt, iid)
    if not item:
        return _fail(f"Unknown marketplace item: {iid}")
    rio_ver = _rio_version(rt)
    min_ver = str(item.get("minRioVersion") or "0.0.0")
    if _parse_ver(rio_ver) < _parse_ver(min_ver):
        return _fail(f"{item['name']} requires Rio Shell {min_ver} (installed: {rio_ver})")
    missing = _check_dependencies(rt, item)
    if missing:
        return _fail(f"Missing dependencies for {item['name']}: " + ", ".join(missing))

    inst = item.get("install") or {}
    itype = str(inst.get("type", ""))
    state = _load_state()
    state.setdefault("installed", {})
    backup = ""

    try:
        if itype == "bundled-plugin":
            pid = str(inst.get("pluginId", iid))
            _extract_plugin_from_archive(rt, str(inst["archive"]), pid)
        elif itype == "link-existing-plugin":
            pid = str(inst.get("pluginId", iid))
            src = _data_dir() / "plugins" / pid
            if not src.is_dir():
                return _fail(f"Plugin directory missing: {src}")
            link_target = rt / "modules" / pid
            link_target.parent.mkdir(parents=True, exist_ok=True)
            if link_target.is_symlink():
                link_target.unlink()
            if not link_target.exists():
                link_target.symlink_to(src)
            _write_plugins_list(rt, pid, add=True)
        elif itype == "config-toggle":
            cfg_path = _config_file()
            cfg = _load_json(cfg_path, {})
            for k, v in (inst.get("enablePatch") or {}).items():
                _set_nested(cfg, k, v)
            _save_json_atomic(cfg_path, cfg)
        elif itype == "copy-dir":
            src = _resolve_source(rt, str(inst["source"]))
            target = Path(str(inst["target"])).expanduser()
            if not _check_path_safe(target):
                return _fail("Refusing to write outside home directory")
            backup = _backup_target(iid, target)
            if target.exists():
                shutil.rmtree(target)
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copytree(src, target)
        elif itype == "copy-file":
            src = _resolve_source(rt, str(inst["source"]))
            target = Path(str(inst["target"])).expanduser()
            if not _check_path_safe(target):
                return _fail("Refusing to write outside home directory")
            backup = _backup_target(iid, target)
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src, target)
        else:
            return _fail(f"Unsupported install type: {itype}")
    except Exception as exc:
        _log(f"ERROR {verb} {iid}: {exc}")
        return _fail(str(exc))

    state["installed"][iid] = {
        "version": str(item.get("version", "")),
        "kind": str(item.get("kind", "")),
        "updatedAt": dt.datetime.now(dt.timezone.utc).isoformat(),
        "backup": backup,
    }
    _save_json_atomic(_state_file(), state)
    _log(f"OK {verb} {iid} v{item.get('version', '')}")
    print(json.dumps({
        "ok": True,
        "verb": verb,
        "results": [{"kind": str(item.get("kind", "")), "id": iid, "version": str(item.get("version", ""))}],
    }))
    return 0


def cmd_remove(rt: Path, iid: str) -> int:
    item = _find_item(rt, iid)
    if not item:
        return _fail(f"Unknown marketplace item: {iid}")
    if item.get("core"):
        return _fail(f"{item['name']} is a core Rio Shell family and cannot be removed")

    inst = item.get("install") or {}
    itype = str(inst.get("type", ""))
    state = _load_state()
    try:
        if itype in ("bundled-plugin", "link-existing-plugin"):
            pid = str(inst.get("pluginId", iid))
            link_target = rt / "modules" / pid
            if link_target.is_symlink():
                link_target.unlink()
            _write_plugins_list(rt, pid, add=False)
        elif itype == "config-toggle":
            cfg_path = _config_file()
            cfg = _load_json(cfg_path, {})
            for k, v in (inst.get("disablePatch") or {}).items():
                _set_nested(cfg, k, v)
            _save_json_atomic(cfg_path, cfg)
        elif itype == "copy-dir":
            target = Path(str(inst["target"])).expanduser()
            if _check_path_safe(target) and target.is_dir():
                shutil.rmtree(target)
        elif itype == "copy-file":
            target = Path(str(inst["target"])).expanduser()
            if _check_path_safe(target) and target.is_file():
                target.unlink()
    except Exception as exc:
        _log(f"ERROR remove {iid}: {exc}")
        return _fail(str(exc))

    (state.get("installed") or {}).pop(iid, None)
    _save_json_atomic(_state_file(), state)
    _log(f"OK remove {iid}")
    print(json.dumps({
        "ok": True,
        "verb": "remove",
        "results": [{"kind": str(item.get("kind", "")), "id": iid}],
    }))
    return 0


def cmd_rollback(rt: Path, iid: str) -> int:
    item = _find_item(rt, iid)
    if not item:
        return _fail(f"Unknown marketplace item: {iid}")
    state = _load_state()
    rec = (state.get("installed") or {}).get(iid) or {}
    bpath_str = str(rec.get("backup") or "")
    if not bpath_str or not Path(bpath_str).exists():
        return _fail(f"No rollback backup available for {iid}")
    bpath = Path(bpath_str)
    target = Path(str((item.get("install") or {}).get("target", ""))).expanduser()
    if not _check_path_safe(target):
        return _fail("Refusing to restore outside home directory")
    if target.is_dir():
        shutil.rmtree(target)
    elif target.is_file():
        target.unlink()
    if bpath.is_dir():
        shutil.copytree(bpath, target)
    else:
        shutil.copy2(bpath, target)
    _log(f"OK rollback {iid} from {bpath}")
    print(json.dumps({"ok": True, "verb": "rollback", "id": iid, "restoredFrom": str(bpath)}))
    return 0


def cmd_check(rt: Path) -> int:
    catalog = _load_catalog(rt)
    items = catalog.get("items") or []
    errors: list[str] = []
    seen: set[str] = set()
    for it in items:
        iid = str(it.get("id", ""))
        if not SAFE_ID_RE.match(iid):
            errors.append(f"invalid id: {iid}")
        if iid in seen:
            errors.append(f"duplicate id: {iid}")
        seen.add(iid)
        for req in ("name", "kind", "version", "summary", "authors", "license", "install"):
            if not it.get(req):
                errors.append(f"{iid}: missing required field '{req}'")
        missing = _check_dependencies(rt, it)
        if missing:
            errors.append(f"{iid}: missing {missing}")
    print(json.dumps({"ok": len(errors) == 0, "count": len(items), "errors": errors}, indent=2))
    return 0 if not errors else 1


def _fail(msg: str) -> int:
    print(json.dumps({"ok": False, "error": msg}))
    return 1


def main() -> int:
    parser = argparse.ArgumentParser(prog="rio-marketplace")
    parser.add_argument("command", choices=["status", "sync", "install", "update", "remove", "rollback", "counts", "logs", "check"])
    parser.add_argument("target", nargs="?")
    parser.add_argument("--json", action="store_true")
    parser.add_argument("--cached", action="store_true")
    parser.add_argument("--accept-reach", default="")
    parser.add_argument("--tail", type=int, default=40)
    args = parser.parse_args()

    rt = _runtime_dir()
    if args.command in ("status", "sync"):
        return cmd_status(rt, cached=(args.command == "status" and args.cached))
    if args.command == "counts":
        print(json.dumps({"ok": True, "items": {}}))
        return 0
    if args.command == "logs":
        lf = _log_file()
        if lf.is_file():
            lines = lf.read_text(encoding="utf-8", errors="ignore").splitlines()
            print("\n".join(lines[-args.tail:]))
        return 0
    if args.command == "check":
        return cmd_check(rt)
    if not args.target:
        return _fail(f"Missing item id for '{args.command}'")
    if args.command in ("install", "update"):
        return cmd_install_or_update(rt, args.target, args.command)
    if args.command == "remove":
        return cmd_remove(rt, args.target)
    if args.command == "rollback":
        return cmd_rollback(rt, args.target)
    return 1


if __name__ == "__main__":
    sys.exit(main())
