#!/usr/bin/env python3
"""
将 Asset Catalog 中「仅 1x 槽有图、2x/3x 空」的 imageset 统一为项目规范：
单张位图挂在 3x 槽（与 onboarding_guide_* / paywall 单图一致），1x/2x 留空。

不移动、不重命名磁盘上的 PNG，只改 Contents.json。
跳过已具备 1x+2x+3x 三套或已在 3x 单图的资源。
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "RealtimeHeartNative/Resources/Assets.xcassets"

def load_json(path: Path) -> dict:
    with path.open(encoding="utf-8") as f:
        return json.load(f)


def universal_assigned(data: dict) -> dict[str, str]:
    out: dict[str, str] = {}
    for im in data.get("images", []):
        if im.get("idiom") != "universal":
            continue
        fn = im.get("filename")
        if fn:
            out[im.get("scale", "?")] = fn
    return out


def write_single_3x(contents_path: Path, filename: str, dry_run: bool) -> bool:
    payload = {
        "images": [
            {"idiom": "universal", "scale": "1x"},
            {"idiom": "universal", "scale": "2x"},
            {"filename": filename, "idiom": "universal", "scale": "3x"},
        ],
        "info": {"author": "xcode", "version": 1},
    }
    if dry_run:
        return True
    text = json.dumps(payload, indent=2, ensure_ascii=False) + "\n"
    contents_path.write_text(text, encoding="utf-8")
    return True


def main() -> int:
    dry_run = "--dry-run" in sys.argv
    if not ASSETS.is_dir():
        print(f"Assets not found: {ASSETS}", file=sys.stderr)
        return 1

    migrated = 0
    skipped = 0
    for contents in sorted(ASSETS.glob("**/*.imageset/Contents.json")):
        data = load_json(contents)
        assigned = universal_assigned(data)
        if not assigned:
            skipped += 1
            continue
        if assigned.keys() == {"3x"}:
            skipped += 1
            continue
        if assigned.keys() == {"1x", "2x", "3x"}:
            skipped += 1
            continue
        if assigned.keys() != {"1x"}:
            print(f"SKIP multi partial: {contents.parent.name} scales={sorted(assigned)}")
            skipped += 1
            continue

        filename = assigned["1x"]
        image_path = contents.parent / filename
        if not image_path.is_file():
            print(f"SKIP missing file: {contents.parent.name} {filename}")
            skipped += 1
            continue

        if write_single_3x(contents, filename, dry_run):
            migrated += 1
            if dry_run:
                print(f"WOULD migrate: {contents.parent.name}")

    mode = "dry-run" if dry_run else "applied"
    print(f"{mode}: migrated={migrated} skipped={skipped}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
