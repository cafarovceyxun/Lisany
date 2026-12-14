#!/usr/bin/env python3
"""Lüğət şəkillərini app-a qoşur.

Mənbə: content/vocab_images/manifest.json (əvvəlcə Gemini hazırlayıb, 2026-12-14-də yoxlanıb və genişlənib).
Hər sözün şəkli manifestin `file` sahəsindədir:
  - `<slug>.jpg` — AI şəkli (`source: ai`)
  - `<slug>.png` — `svg/<slug>.svg`-dən 1024 px-ə render (`source: svg`)
Bir neçə söz eyni `file`-ı göstərə bilər (ثَلَاثٌ → thalathah.png) — app-da bir JPEG olur.
SVG app-a birbaşa qoyulmur: hamısı `<filter>` (feGaussianBlur parıltı/kölgə) işlədir, flutter_svg
filtrləri dəstəkləmir — şəkil sönük çıxardı. SVG redaktə olunsa, PNG-ni yenidən render et.

Hamısı 512 px JPEG kimi app/assets/vocab/-a yazılır (fon qeyri-şəffafdır, #16181B; PNG-dən JPEG
~4 dəfə kiçikdir, ~25 KB) və app/lib/data/vocab_images.dart yaradılır (vocab id → asset).

Yeni şəkil əlavə olunanda skripti yenidən işlət:
    python3 content/tools/build_vocab_images.py
Yalnız macOS `sips` lazımdır (əlavə paket yoxdur).
"""

from __future__ import annotations

import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "content" / "vocab_images"
OUT = ROOT / "app" / "assets" / "vocab"
DART = ROOT / "app" / "lib" / "data" / "vocab_images.dart"
SIZE = 512


def source_for(item: dict) -> Path | None:
    p = SRC / item["file"]
    return p if p.exists() else None


def main() -> None:
    manifest = json.loads((SRC / "manifest.json").read_text(encoding="utf-8"))
    OUT.mkdir(parents=True, exist_ok=True)
    entries: list[tuple[str, str, str, bool]] = []  # (id, ar, asset, needs_audit)
    keep: set[str] = set()
    for item in manifest:
        src = source_for(item)
        if src is None:
            print(f"  şəkil yoxdur: {item['file']}")
            continue
        # Ad faylın adındandır, slug-dan yox: bir neçə söz eyni şəkli paylaşa bilər
        # (qadın cinsli say, rəngin cəmi) — JPEG bir dəfə yazılır.
        name = f"{Path(item['file']).stem}.jpg"
        dst = OUT / name
        if name in keep:
            entries.append((item["id"], item["ar"], f"assets/vocab/{name}", item.get("needs_audit", False)))
            continue
        keep.add(name)
        if not dst.exists() or dst.stat().st_mtime < src.stat().st_mtime:
            quality = "80" if src.suffix == ".jpg" else "85"
            subprocess.run(
                ["sips", "-s", "format", "jpeg", "-s", "formatOptions", quality,
                 "-Z", str(SIZE), str(src), "--out", str(dst)],
                check=True, capture_output=True,
            )
        entries.append(
            (item["id"], item["ar"], f"assets/vocab/{name}", item.get("needs_audit", False))
        )

    for old in OUT.iterdir():
        if old.name not in keep:
            old.unlink()

    lines = [
        "// AVTOMATİK YARADILIB — əl ilə dəyişmə.",
        "// Mənbə: content/vocab_images/manifest.json",
        "// Yenidən yarat: python3 content/tools/build_vocab_images.py",
        "",
        "/// Lüğət sözünün şəkli: vocab id → asset yolu.",
        "/// `// yoxla` — Gemini şəkli insan yoxlaması üçün işarələyib (needs_audit).",
        "const vocabImages = <String, String>{",
    ]
    for vid, ar, asset, audit in sorted(entries):
        lines.append(f"  '{vid}': '{asset}', // {ar}{' · yoxla' if audit else ''}")
    lines += ["};", ""]
    DART.write_text("\n".join(lines), encoding="utf-8")

    total = sum(p.stat().st_size for p in OUT.iterdir())
    print(f"{len(entries)}/{len(manifest)} şəkil → {OUT.relative_to(ROOT)} ({total / 1024:.0f} KB)")


if __name__ == "__main__":
    main()
