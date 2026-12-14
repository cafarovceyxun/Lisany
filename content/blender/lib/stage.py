"""Səhnə: təmizləmə, render ayarları, işıq, kölgə döşəməsi, kamera, render + kompozit.

Render şəffaf fonla (film_transparent) gedir; fon (#16181B) və arxadakı zəif parıltı sonra numpy ilə
qoyulur — beləcə kənarlar kartın fonu ilə piksel-piksel eyni olur (SVG şəkilləri kimi).
"""

import math
import os

import bpy
import numpy as np
from mathutils import Vector

from . import materials
from .palette import BG, GLOW, srgb

SIZE = 1024
LENS = 70.0  # mm, 36 mm sensor — dar bucaq, «oyuncaq» görünüşü
SUN_STRENGTH = 3.2
WORLD_STRENGTH = 0.45
# Tam işıqlı ağ döşəmənin parlaqlığı (render.py --calibrate ilə ölçülür) və kölgənin ən tünd alfası.
LIT_LEVEL = 1.40
SHADOW_STRENGTH = 0.42


def _try(obj, attr, value):
    if hasattr(obj, attr):
        try:
            setattr(obj, attr, value)
        except Exception:
            pass


def reset() -> bpy.types.Scene:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    materials._cache.clear()
    scene = bpy.context.scene
    r = scene.render
    r.engine = "BLENDER_EEVEE"
    r.resolution_x = r.resolution_y = SIZE
    r.resolution_percentage = 100
    r.film_transparent = True
    r.image_settings.file_format = "PNG"
    r.image_settings.color_mode = "RGBA"
    r.image_settings.color_depth = "8"
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    ee = scene.eevee
    _try(ee, "taa_render_samples", 64)
    _try(ee, "use_raytracing", True)
    _try(ee, "use_shadows", True)
    _try(ee, "shadow_ray_count", 3)
    _try(ee, "shadow_step_count", 12)
    _try(ee, "use_gtao", True)
    _try(ee, "fast_gi_method", "GLOBAL_ILLUMINATION")

    world = bpy.data.worlds.new("world")
    scene.world = world
    _try(world, "use_nodes", True)
    bg = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs["Color"].default_value = (0.85, 0.9, 1.0, 1)
    bg.inputs["Strength"].default_value = WORLD_STRENGTH
    return scene


def lights(rim_hex: str = "#D6B46A") -> None:
    """Əsas günəş (yumşaq kölgə, sol-öndən), sağdan zəif doldurma, arxadan rəngli kontur işığı."""
    sun = bpy.data.lights.new("key", "SUN")
    sun.energy = SUN_STRENGTH
    sun.angle = math.radians(24)
    _try(sun, "shadow_soft_size", 0.4)
    o = bpy.data.objects.new("key", sun)
    o.rotation_euler = (math.radians(38), 0, math.radians(-38))
    bpy.context.collection.objects.link(o)

    fill = bpy.data.lights.new("fill", "AREA")
    fill.energy = 120
    fill.size = 4
    o = bpy.data.objects.new("fill", fill)
    o.location = (4.5, -2.5, 2.5)
    _aim(o, Vector((0, 0, 0.8)))
    bpy.context.collection.objects.link(o)

    rim = bpy.data.lights.new("rim", "AREA")
    rim.energy = 260
    rim.size = 3
    rim.color = srgb(rim_hex)
    o = bpy.data.objects.new("rim", rim)
    o.location = (-1.5, 4.5, 3.2)
    _aim(o, Vector((0, 0, 0.8)))
    bpy.context.collection.objects.link(o)


def floor() -> None:
    bpy.ops.mesh.primitive_plane_add(size=60, location=(0, 0, 0))
    obj = bpy.context.object
    obj.name = "floor"
    obj.data.materials.append(materials.shadow_catcher(LIT_LEVEL, SHADOW_STRENGTH))


def _aim(obj, target: Vector) -> None:
    d = target - Vector(obj.location)
    obj.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()


def camera(target, azimuth: float, elevation: float, distance: float) -> None:
    """azimuth — dərəcə, 0 = düz öndən (−Y), müsbət = sağdan; elevation — yuxarıdan baxış bucağı."""
    cam = bpy.data.cameras.new("cam")
    cam.lens = LENS
    cam.sensor_width = 36
    o = bpy.data.objects.new("cam", cam)
    bpy.context.collection.objects.link(o)
    az, el = math.radians(azimuth), math.radians(elevation)
    t = Vector(target)
    o.location = t + Vector((math.sin(az) * math.cos(el), -math.cos(az) * math.cos(el), math.sin(el))) * distance
    _aim(o, t)
    bpy.context.scene.camera = o


def fit_camera(azimuth: float = 28, elevation: float = 18, fill: float = 0.72) -> None:
    """Kameranı bütün obyektlərin sərhəd kürəsinə görə qoy: obyekt kadrın ~fill hissəsini tutur."""
    dg = bpy.context.evaluated_depsgraph_get()
    pts = []
    for o in bpy.context.scene.objects:
        if o.type != "MESH" or o.name == "floor":
            continue
        ev = o.evaluated_get(dg)
        pts += [ev.matrix_world @ Vector(c) for c in ev.bound_box]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    center = (lo + hi) / 2
    radius = (hi - lo).length / 2
    half_fov = math.atan(18 / LENS)
    dist = radius / math.sin(half_fov) / (fill / 0.82)
    camera(center, azimuth, elevation, dist)


def render(path: str, glow: str = "gold") -> None:
    """Render et, fonu və parıltını qoy, `path`-a RGB PNG yaz."""
    tmp = path + ".rgba.png"
    scene = bpy.context.scene
    scene.render.filepath = tmp
    bpy.ops.render.render(write_still=True)
    img = bpy.data.images.load(tmp, check_existing=False)
    px = np.empty(SIZE * SIZE * 4, dtype=np.float32)
    img.pixels.foreach_get(px)
    bpy.data.images.remove(img)
    os.remove(tmp)
    rgba = px.reshape(SIZE, SIZE, 4)
    out = composite(rgba, glow)
    save_rgb(out, path)


def background(glow: str, size: int = SIZE) -> np.ndarray:
    """#16181B + mərkəzdə zəif radial parıltı (SVG-lərdəki bgGlow: 0.18 → 0.04 → 0)."""
    bg = np.array(srgb(BG), dtype=np.float32)
    gc = np.array(srgb(GLOW.get(glow, glow if glow.startswith("#") else GLOW["gold"])), dtype=np.float32)
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    r = np.hypot(xx - size / 2, yy - size / 2) / (size * 0.48)
    a = np.interp(r, [0.0, 0.58, 1.0], [0.18, 0.04, 0.0]).astype(np.float32)
    return bg * (1 - a[..., None]) + gc * a[..., None]


def composite(rgba: np.ndarray, glow: str) -> np.ndarray:
    base = background(glow, rgba.shape[0])
    a = rgba[..., 3:4]
    return rgba[..., :3] * a + base * (1 - a)


def save_rgb(rgb: np.ndarray, path: str) -> None:
    h, w = rgb.shape[:2]
    img = bpy.data.images.new("out", w, h, alpha=False)
    px = np.concatenate([rgb, np.ones((h, w, 1), np.float32)], axis=2)
    img.pixels.foreach_set(px.ravel())
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)
