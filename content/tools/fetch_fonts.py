#!/usr/bin/env python3
"""App şriftlərini assets-ə endirir ki, app internetsiz düzgün görünsün.

google_fonts paketinin özündəki fayl siyahısından (hash + ölçü) istifadə edir —
runtime-da endirəcəyi eyni faylları. SHA-256 yoxlanılır.

  python3 -I content/tools/fetch_fonts.py <google_fonts paket qovluğu>
"""

import hashlib
import re
import sys
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "app" / "assets" / "google_fonts"
FAMILIES = {"inter": "Inter", "notoNaskhArabic": "NotoNaskhArabic", "amiriQuran": "AmiriQuran"}
NAMES = {100: "Thin", 200: "ExtraLight", 300: "Light", 400: "Regular", 500: "Medium",
         600: "SemiBold", 700: "Bold", 800: "ExtraBold", 900: "Black"}
VARIANT = re.compile(
    r"fontWeight: FontWeight\.w(\d+),\s*fontStyle: FontStyle\.normal,\s*\):\s*"
    r"const GoogleFontsFile\(\s*'([0-9a-f]{64})',\s*(\d+),")


def main():
    pkg = Path(sys.argv[1]) / "lib" / "src" / "google_fonts_parts"
    OUT.mkdir(parents=True, exist_ok=True)
    src = "\n".join(p.read_text() for p in sorted(pkg.glob("part_*.dart")))
    for method, family in FAMILIES.items():
        m = re.search(r"static TextStyle " + method + r"\(\{.*?fonts = <GoogleFontsVariant, GoogleFontsFile>\{(.*?)\n    \};",
                      src, re.S)
        assert m, method
        variants = VARIANT.findall(m.group(1))
        assert variants, method
        for w, sha, size in variants:
            dest = OUT / f"{family}-{NAMES[int(w)]}.ttf"
            if dest.exists() and hashlib.sha256(dest.read_bytes()).hexdigest() == sha:
                continue
            req = urllib.request.Request(f"https://fonts.gstatic.com/s/a/{sha}.ttf",
                                         headers={"User-Agent": "Mozilla/5.0"})
            data = urllib.request.urlopen(req, timeout=60).read()
            assert len(data) == int(size) and hashlib.sha256(data).hexdigest() == sha, dest.name
            dest.write_bytes(data)
            print(f"{dest.name}: {len(data) // 1024} KB")
    total = sum(p.stat().st_size for p in OUT.glob("*.ttf"))
    print(f"cəmi {len(list(OUT.glob('*.ttf')))} fayl, {total / 1e6:.1f} MB")


if __name__ == "__main__":
    main()
