#!/usr/bin/env python3
"""Lisany loqosundan app ikonlarını, açılış şəkillərini və app daxilindəki nişanı yaradır.

Mənbə: content/branding/lisany_icon.svg (tünd fon #0B0D10 + yaşıl لساني + qızılı qələm ucu).
Loqo dəyişsə, bu SVG-ni yenilə və skripti yenidən işlət:
    python3 content/tools/build_brand_icons.py

Lazımdır: Inkscape (/Applications/Inkscape.app) — SVG-ni şəffaf fonla düzgün render edir
(`qlmanage` şəffaf yerləri ağ rəngləyir). Əlavə Python paketi yoxdur.

Çıxış:
  - iOS:     ios/Runner/Assets.xcassets/AppIcon.appiconset/*  (alfasız RGB — App Store tələbi)
             ios/Runner/Assets.xcassets/LaunchImage.imageset/* (şəffaf nişan, 120 pt)
  - Android: mipmap-*/ic_launcher.png (köhnə launcher-lər üçün)
             mipmap-*/ic_launcher_foreground.png + ic_launcher_monochrome.png (adaptive, API 26+/33+)
             drawable-*/launch_image.png (açılış ekranı, 120 dp)
             drawable-*/ic_stat_lisany.png (bildiriş ikonu, 24 dp, ağ siluet)
  - App:     assets/branding/lisany_mark.png (şəffaf nişan, ekranlarda)
Adaptive ikonun XML-i, fon rəngi və açılış fonları əl ilə yazılıb (res/mipmap-anydpi-v26,
res/values/colors.xml, drawable*/launch_background.xml) — skript onlara toxunmur.
"""

from __future__ import annotations

import re
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "content" / "branding" / "lisany_icon.svg"
APP = ROOT / "app"
IOS = APP / "ios" / "Runner" / "Assets.xcassets"
RES = APP / "android" / "app" / "src" / "main" / "res"
INKSCAPE = "/Applications/Inkscape.app/Contents/MacOS/inkscape"

# Nişanın (fonsuz) sərhədləri SVG koordinatlarında (viewBox 0 0 1600 1600), Inkscape ilə ölçülüb:
# x 314–1287, y 299–1333 → mərkəz (800, 816), ən böyük ölçü 1034.
MARK_CX, MARK_CY = 800, 816
# Sıx kəsik (app nişanı, açılış şəkli): ölçü + kənarlarda ~2.5% boşluq.
TIGHT = 1060
# Adaptive foreground: 108 dp kətan, görünən təhlükəsiz dairə 66 dp. Nişanın mərkəzindən ən uzaq
# nöqtəsi (qələm ucu) ~517 vahiddir → kətan ≥ 517·108/33 ≈ 1692. 1760 ilə nişan ~63 dp olur.
ADAPTIVE = 1760
# Bildiriş (status bar) ikonu: 24 dp kətan, görünən sahə 22 dp → nişan ətrafında ~1 dp boşluq.
STATUS = round(TIGHT * 24 / 22)

DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


def svg_variant(svg: str, *, background: bool, box: int | None, mono: bool = False) -> str:
    """Fonu saxla/sil, viewBox-u nişanın mərkəzi ətrafında `box` ölçülü kvadrata çevir."""
    if not background:
        svg, n = re.subn(r'<rect width="1600" height="1600" fill="#0B0D10"/>', "", svg)
        assert n == 1, "fon <rect> tapılmadı — SVG dəyişib, skripti yenilə"
    if box is not None:
        x, y = MARK_CX - box / 2, MARK_CY - box / 2
        svg = re.sub(r'viewBox="[^"]*"', f'viewBox="{x:g} {y:g} {box} {box}"', svg, count=1)
    if mono:
        # Android 13 tematik ikon: yalnız forma (alfa) önəmlidir, rəngi sistem verir.
        svg = re.sub(r'fill="[^"]*"', 'fill="#FFFFFF"', svg)
    return svg


def render(svg: str, out: Path, size: int, *, rgb: bool = False) -> None:
    out.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile("w", suffix=".svg", delete=False) as f:
        f.write(svg)
        tmp = f.name
    args = [INKSCAPE, tmp, "--export-type=png", f"--export-filename={out}",
            f"--export-width={size}", f"--export-height={size}"]
    if rgb:
        args += ["--export-png-color-mode=RGB_8"]
    else:
        args += ["--export-background-opacity=0"]
    subprocess.run(args, check=True, capture_output=True)
    Path(tmp).unlink()


def main() -> None:
    svg = SRC.read_text(encoding="utf-8")
    full = svg_variant(svg, background=True, box=None)
    mark = svg_variant(svg, background=False, box=TIGHT)
    fg = svg_variant(svg, background=False, box=ADAPTIVE)
    mono = svg_variant(svg, background=False, box=ADAPTIVE, mono=True)
    status = svg_variant(svg, background=False, box=STATUS, mono=True)

    # iOS app ikonu — ölçü fayl adından: Icon-App-WxH@Sx.png → W·S px.
    icons = IOS / "AppIcon.appiconset"
    for p in sorted(icons.glob("Icon-App-*.png")):
        m = re.match(r"Icon-App-([\d.]+)x[\d.]+@(\d)x\.png", p.name)
        assert m, p.name
        render(full, p, round(float(m[1]) * int(m[2])), rgb=True)

    # iOS açılış şəkli (storyboard-da mərkəzdə, contentMode=center).
    launch = IOS / "LaunchImage.imageset"
    for scale, name in ((1, "LaunchImage.png"), (2, "LaunchImage@2x.png"), (3, "LaunchImage@3x.png")):
        render(mark, launch / name, 120 * scale)

    # Android.
    for d, k in DENSITIES.items():
        render(full, RES / f"mipmap-{d}" / "ic_launcher.png", round(48 * k), rgb=True)
        render(fg, RES / f"mipmap-{d}" / "ic_launcher_foreground.png", round(108 * k))
        render(mono, RES / f"mipmap-{d}" / "ic_launcher_monochrome.png", round(108 * k))
        render(mark, RES / f"drawable-{d}" / "launch_image.png", round(120 * k))
        # Gündəlik xatırlatma bildirişi (lib/data/reminders.dart → `ic_stat_lisany`).
        render(status, RES / f"drawable-{d}" / "ic_stat_lisany.png", round(24 * k))

    # App daxilində (ən çox ~64 dp göstərilir, 3x üçün 192 px, ehtiyatla 384).
    render(mark, APP / "assets" / "branding" / "lisany_mark.png", 384)
    print("hazırdır")


if __name__ == "__main__":
    main()
