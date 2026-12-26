#!/usr/bin/env python3
"""Normalize imgkit_scuti fs_config / file_contexts output into UN1CA/e2fsdroid/mkfs.erofs format.

Usage: normalize_scuti_metadata.py <partition> <partition_dir> <fs_config_path> <file_context_path>
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

REGEX_SPECIAL = re.compile(r"([.+\[\]*])")


def escape_fc_path(path: str) -> str:
    # Avoid double-escaping already-escaped characters from imgkit_scuti
    unescaped = re.sub(r"\\([.+\[\]*])", r"\1", path)
    return REGEX_SPECIAL.sub(r"\\\1", unescaped)


def normalize_fs_config(part: str, is_sar: bool, path: Path) -> None:
    if not path.is_file():
        return

    out: dict[str, str] = {}
    root_uid, root_gid, root_mode = ("0", "0", "0755")
    if part == "vendor":
        root_gid = "2000"

    for raw in path.read_text(encoding="utf-8", errors="replace").splitlines():
        line = raw.strip()
        if not line:
            continue
        fields = line.split()
        if len(fields) < 4:
            continue
        entry, uid, gid, mode = fields[0], fields[1], fields[2], fields[3]
        # Strip leading slash & trailing slash
        entry = entry.lstrip("/")
        if entry == "" or entry == f"{part}/" or entry == part:
            root_uid, root_gid, root_mode = uid, gid, mode
            continue

        if is_sar:
            if entry.startswith(f"{part}/"):
                entry = entry[len(part) + 1 :]
            if not entry or entry == "lost+found":
                continue
        else:
            if not entry.startswith(f"{part}/"):
                entry = f"{part}/{entry}"
            if entry == f"{part}/lost+found":
                continue

        # Normalize octal mode to 3 or 4 digits without extraneous prefix issues
        mode_clean = mode.lstrip("0") or "0"
        if len(mode_clean) < 3:
            mode_clean = mode_clean.zfill(3)

        caps = "capabilities=0x0"
        if entry.endswith("/bin/run-as") or entry.endswith("/bin/simpleperf_app_runner"):
            caps = "capabilities=0xc0"

        out[entry] = f"{entry} {uid} {gid} {mode_clean} {caps}"

    root_mode_clean = (root_mode.lstrip("0") or "0").zfill(3)
    lines = [f" {root_uid} {root_gid} {root_mode_clean} capabilities=0x0"]
    if not is_sar:
        lines.append(f"{part} {root_uid} {root_gid} {root_mode_clean} capabilities=0x0")
    for k in sorted(out.keys()):
        lines.append(out[k])

    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def normalize_file_contexts(part: str, is_sar: bool, path: Path) -> None:
    if not path.is_file():
        return

    out: dict[str, str] = {}
    root_ctx = "u:object_r:rootfs:s0" if is_sar else f"u:object_r:{part}_file:s0"
    if part in ("optics", "prism", "product", "system_ext"):
        root_ctx = "u:object_r:system_file:s0"

    for raw in path.read_text(encoding="utf-8", errors="replace").splitlines():
        line = raw.strip()
        if not line:
            continue
        fields = line.split()
        if len(fields) < 2:
            continue
        entry, ctx = fields[0], fields[1]
        if entry.endswith("(/.*)?"):
            continue
        if entry == "/":
            root_ctx = ctx
            continue

        if is_sar:
            if entry == f"/{part}":
                root_ctx = ctx
                continue
            if entry.startswith(f"/{part}/"):
                entry = entry[len(part) + 1 :]
            if entry in ("/lost+found", "/lost\\+found"):
                continue
        else:
            if not entry.startswith(f"/{part}/") and entry != f"/{part}":
                entry = f"/{part}{entry if entry.startswith('/') else '/' + entry}"
            if entry == f"/{part}":
                root_ctx = ctx
                continue
            if entry in (f"/{part}/lost+found", f"/{part}/lost\\+found"):
                continue

        escaped = escape_fc_path(entry)
        out[escaped] = f"{escaped} {ctx}"

    lines = [f"/ {root_ctx}"]
    if not is_sar:
        lines.append(f"/{part} {root_ctx}")
    for k in sorted(out.keys()):
        lines.append(out[k])

    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def main() -> None:
    if len(sys.argv) != 5:
        raise SystemExit(
            "usage: normalize_scuti_metadata.py <partition> <part_dir> <fs_config> <file_context>"
        )
    part, part_dir, fs_cfg, fc_cfg = sys.argv[1:5]
    is_sar = part == "system" and (Path(part_dir) / "system").is_dir()
    normalize_fs_config(part, is_sar, Path(fs_cfg))
    normalize_file_contexts(part, is_sar, Path(fc_cfg))


if __name__ == "__main__":
    main()
