"""Lüğət şəkillərini Blender-də render edir (content/blender/PLAN.md).

    blender -b -P content/blender/render.py -- --only kitab,fi
    blender -b -P content/blender/render.py -- --all
    blender -b -P content/blender/render.py -- --only kitab,fi --compare /yol/muqayise.png
    blender -b -P content/blender/render.py -- --calibrate

Çıxış: content/vocab_images/3d/<slug>.png (1024 px, fon #16181B). Manifestə `file: "3d/<slug>.png"`,
`source: "blender"` yazılandan sonra `python3 content/tools/build_vocab_images.py` app-a 512 px JPEG qoyur.
Səhnələr content/blender/scenes.json-dadır; modellər yalnız kodla qurulur, .blend saxlanmır.
"""

import argparse
import json
import os
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import bpy  # noqa: E402
import numpy as np  # noqa: E402

from lib import stage, templates  # noqa: E402

ROOT = HERE.parents[1]
OUT = ROOT / "content" / "vocab_images" / "3d"
MANIFEST = ROOT / "content" / "vocab_images" / "manifest.json"
BLENDER_MIN = (4, 2)


def build(scene: dict) -> None:
    stage.reset()
    tpl = scene["template"]
    stage.lights(templates.RIM.get(tpl, "#D6B46A"))
    stage.floor()
    cam = templates.BUILD[tpl](**scene.get("params", {}))
    if cam is None:
        stage.fit_camera(**scene.get("camera", {}))
    else:
        stage.camera(cam["target"], cam["azimuth"], cam["elevation"], cam["distance"])


def calibrate() -> None:
    """Tam işıqlı ağ döşəmənin parlaqlığını ölç → stage.LIT_LEVEL."""
    stage.reset()
    stage.lights()
    bpy.ops.mesh.primitive_plane_add(size=60)
    mat = bpy.data.materials.new("white")
    bpy.context.object.data.materials.append(mat)
    stage.camera((0, 0, 0), 28, 20, 7.2)
    sc = bpy.context.scene
    sc.render.film_transparent = False
    sc.render.image_settings.file_format = "OPEN_EXR"
    sc.render.image_settings.color_mode = "RGB"
    sc.render.image_settings.color_depth = "32"
    tmp = str(OUT / "_calibrate.exr")
    sc.render.filepath = tmp
    bpy.ops.render.render(write_still=True)
    img = bpy.data.images.load(tmp)
    px = np.empty(img.size[0] * img.size[1] * 4, np.float32)
    img.pixels.foreach_get(px)
    px = px.reshape(img.size[1], img.size[0], 4)
    c = px[img.size[1] // 2 - 20 : img.size[1] // 2 + 20, img.size[0] // 2 - 20 : img.size[0] // 2 + 20, :3]
    lum = (0.2126 * c[..., 0] + 0.7152 * c[..., 1] + 0.0722 * c[..., 2]).mean()
    os.remove(tmp)
    print(f"LIT_LEVEL ≈ {lum:.3f}  (stage.py-da indi {stage.LIT_LEVEL})")


def compare(scenes: list[dict], out: str, cell: int = 384) -> None:
    """Hər sətir: köhnə şəkil (manifestdəki fayl) | yeni Blender render."""
    manifest = {m["id"]: m for m in json.loads(MANIFEST.read_text(encoding="utf-8"))}
    rows = []
    for sc in scenes:
        old = manifest.get(sc["id"], {}).get("file")
        cells = []
        for p in (
            ROOT / "content" / "vocab_images" / old if old else None,
            OUT / f"{sc['slug']}.png",
        ):
            cells.append(_load_scaled(p, cell))
        rows.append(np.concatenate(cells, axis=1))
    gap = np.full((8, rows[0].shape[1], 3), 0.05, np.float32)
    sheet = np.concatenate(sum(([r, gap] for r in reversed(rows)), [])[:-1], axis=0)
    stage.save_rgb(sheet, out)
    print(f"müqayisə → {out}")


def _load_scaled(path, cell):
    if path is None or not Path(path).exists():
        return stage.background("gold", cell)
    img = bpy.data.images.load(str(path), check_existing=False)
    img.scale(cell, cell)
    px = np.empty(cell * cell * 4, np.float32)
    img.pixels.foreach_get(px)
    bpy.data.images.remove(img)
    return px.reshape(cell, cell, 4)[..., :3]


def main() -> None:
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    ap = argparse.ArgumentParser(prog="render.py")
    ap.add_argument("--only", help="vergüllə slug-lar")
    ap.add_argument("--all", action="store_true")
    ap.add_argument("--compare", metavar="PNG", help="köhnə | yeni müqayisə vərəqi")
    ap.add_argument("--cell", type=int, default=384, help="müqayisə vərəqində xananın ölçüsü (px)")
    ap.add_argument("--no-render", action="store_true", help="yalnız --compare (mövcud renderlərdən)")
    ap.add_argument("--calibrate", action="store_true")
    args = ap.parse_args(argv)

    if bpy.app.version[:2] < BLENDER_MIN:
        sys.exit(f"Blender {BLENDER_MIN[0]}.{BLENDER_MIN[1]}+ lazımdır (Eevee Next), bu: {bpy.app.version_string}")
    OUT.mkdir(parents=True, exist_ok=True)
    if args.calibrate:
        calibrate()
        return

    scenes = json.loads((HERE / "scenes.json").read_text(encoding="utf-8"))
    if args.only:
        want = args.only.split(",")
        scenes = [s for s in scenes if s["slug"] in want]
        missing = set(want) - {s["slug"] for s in scenes}
        if missing:
            sys.exit(f"scenes.json-da yoxdur: {', '.join(sorted(missing))}")
    elif not args.all and not args.compare:
        sys.exit("--only, --all və ya --calibrate ver")

    if not args.no_render:
        for sc in scenes:
            build(sc)
            path = str(OUT / f"{sc['slug']}.png")
            stage.render(path, sc.get("glow", "gold"))
            print(f"  {sc['slug']} → {path}")
    if args.compare:
        compare(scenes, args.compare, args.cell)
    print(f"Blender {bpy.app.version_string}")


main()
