#!/usr/bin/env python3
"""把自定义 AppImage 包（Tolaria / Winc）的固定版本更新到最新 release。

默认跟踪最新 stable release；设置 TOLARIA_CHANNEL=alpha 或 WINC_CHANNEL=alpha
则跟踪对应项目最新的 alpha 预发布。GitHub API 不可达时只打印警告并保留当前
固定版本，不阻塞 nh 重建。

这个脚本由 fish 的 nh 包装函数在 `nh os switch/boot` 前自动调用；也可以手动
运行：nixos/scripts/update-appimages.py
"""

from __future__ import annotations

import base64
import json
import os
import re
import sys
import urllib.request
from pathlib import Path

PKG_DIR = Path(__file__).resolve().parent.parent / "pkgs"
USER_AGENT = "kopf-dotfile-update-appimages"

APPS = [
    {
        "name": "Tolaria",
        "repo": "refactoringhq/tolaria",
        "file": PKG_DIR / "tolaria.nix",
        "asset_pattern": re.compile(r"Tolaria_(.+)_amd64\.AppImage"),
        "channel_env": "TOLARIA_CHANNEL",
    },
    {
        "name": "Winc",
        "repo": "DEEIX-AI/Winc",
        "file": PKG_DIR / "winc.nix",
        "asset_pattern": re.compile(r"Winc-(.+)-linux-x64\.AppImage"),
        "channel_env": "WINC_CHANNEL",
    },
]


def fetch_json(url: str):
    req = urllib.request.Request(
        url,
        headers={"User-Agent": USER_AGENT, "Accept": "application/vnd.github+json"},
    )
    with urllib.request.urlopen(req, timeout=20) as resp:
        return json.load(resp)


def fetch_latest_release(app: dict) -> dict:
    channel = os.environ.get(app["channel_env"], "stable").strip().lower()
    api = f"https://api.github.com/repos/{app['repo']}/releases"
    if channel == "stable":
        return fetch_json(f"{api}/latest")
    if channel == "alpha":
        releases = fetch_json(f"{api}?per_page=30")
        for release in releases:
            if release.get("prerelease") and release["tag_name"].startswith("alpha-"):
                return release
        raise RuntimeError("没有找到 alpha release")
    raise RuntimeError(
        f"未知的 {app['channel_env']}={channel!r}（支持 stable / alpha）"
    )


def sri_from_release_asset(asset: dict) -> str:
    digest = asset.get("digest") or ""
    if not digest.startswith("sha256:"):
        raise RuntimeError(f"release asset {asset['name']} 没有 sha256 digest")
    raw = bytes.fromhex(digest.split(":", 1)[1])
    return "sha256-" + base64.b64encode(raw).decode()


def update_app(app: dict) -> None:
    release = fetch_latest_release(app)
    asset = next(
        (
            a
            for a in release.get("assets", [])
            if app["asset_pattern"].fullmatch(a["name"])
        ),
        None,
    )
    if asset is None:
        raise RuntimeError(f"release {release['tag_name']} 中没有匹配的 AppImage")
    match = app["asset_pattern"].fullmatch(asset["name"])
    version = match.group(1)
    tag = release["tag_name"]
    sri = sri_from_release_asset(asset)

    pkg_file = app["file"]
    old_text = pkg_file.read_text()
    new_text = old_text
    new_text = re.sub(r'version = "[^"]+";', f'version = "{version}";', new_text, count=1)
    new_text = re.sub(r'tag = "[^"]+";', f'tag = "{tag}";', new_text, count=1)
    new_text = re.sub(r'hash = "sha256-[^"]+";', f'hash = "{sri}";', new_text, count=1)

    if new_text == old_text:
        return

    old_version = re.search(r'version = "([^"]+)";', old_text)
    old_version = old_version.group(1) if old_version else "?"
    tmp = pkg_file.with_name(pkg_file.name + ".tmp")
    tmp.write_text(new_text)
    tmp.chmod(pkg_file.stat().st_mode)
    os.replace(tmp, pkg_file)
    print(f"{app['name']} 已更新：{old_version} -> {version}（写入 {pkg_file}）")


def main() -> int:
    for app in APPS:
        try:
            update_app(app)
        except Exception as exc:  # noqa: BLE001 - 网络失败不应阻塞系统重建
            print(
                f"警告：检查 {app['name']} 更新失败，继续使用当前固定版本：{exc}",
                file=sys.stderr,
            )
    return 0


if __name__ == "__main__":
    sys.exit(main())
