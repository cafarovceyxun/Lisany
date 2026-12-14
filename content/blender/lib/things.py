"""Əşyalar və ayrıca bədən üzvləri (kitab, saat, mal, göz, qulaq).

Bədən üzvü yalnız öz sözünün kartında, bədəndən ayrı, tək hissə kimi göstərilir (CLAUDE.md, 2026-12-14).
"""

import math

from . import shapes as S
from .materials import matte, metal
from .palette import CREAM, EMERALD_DARK, GOLD, SKIN


def _rotate_z(objs, deg):
    a = math.radians(deg)
    for o in objs:
        x, y, z = o.location
        o.location = (x * math.cos(a) - y * math.sin(a), x * math.sin(a) + y * math.cos(a), z)
        o.rotation_euler.z += a


def book(rot=20):
    cover = matte(EMERALD_DARK, rough=0.5, coat=0.15)
    paper = matte(CREAM, rough=0.8)
    gold = metal(GOLD, rough=0.28)
    W, D, T, c = 1.5, 1.1, 0.24, 0.035  # en, dərinlik, qalınlıq, cild qalınlığı
    parts = [
        S.box((W, D, c), (0, 0, c / 2), cover, round_=0.015, name="cover_bottom"),
        S.box((W - 0.06, D - 0.06, T - 2 * c), (0.02, 0, T / 2), paper, round_=0.01, name="pages"),
        S.box((W, D, c), (0, 0, T - c / 2), cover, round_=0.015, name="cover_top"),
        S.box((0.1, D, T), (-W / 2 + 0.03, 0, T / 2), cover, round_=0.045, name="spine"),
        # Üz qapaqda qızılı çərçivə + səkkizguşəli ulduz (yazı yoxdur).
        S.box((1.08, 0.8, 0.01), (0.05, 0, T + 0.004), gold, round_=0.004, name="frame_gold"),
        S.box((1.0, 0.72, 0.012), (0.05, 0, T + 0.007), cover, round_=0.004, name="frame_inner"),
        S.star8(0.17, 0.016, (0.05, 0, T + 0.014), gold, name="star"),
        # Əlfəcin lenti: səhifələrin önündən sallanır.
        S.box((0.07, 0.008, T - 0.02), (0.4, -D / 2 + 0.025, T / 2), gold, round_=0.002, name="ribbon_a"),
        S.box((0.07, 0.24, 0.008), (0.4, -D / 2 - 0.1, 0.004), gold, round_=0.002, name="ribbon_b"),
    ]
    _rotate_z(parts, rot)
    return None


def clock():
    """Zəngli stolüstü saat — 60 px-də də saat kimi oxunsun deyə iki zəng və iri əqrəblər."""
    body = matte(EMERALD_DARK, rough=0.45, coat=0.3)
    gold = metal(GOLD, rough=0.25)
    face = matte(CREAM, rough=0.7)
    dark = matte("#1E2226", rough=0.4)
    zc = 0.9
    up = (math.pi / 2, 0, 0)  # disk −Y-yə (kameraya) baxır
    S.cylinder(0.6, 0.32, (0, 0, zc), body, rot=up, round_=0.06, name="case")
    S.torus(0.56, 0.045, (0, -0.165, zc), gold, rot=up, name="rim")
    S.cylinder(0.53, 0.02, (0, -0.165, zc), face, rot=up, round_=0.0, name="face")
    for i in range(12):
        a = math.radians(i * 30)
        long_ = i % 3 == 0
        S.box((0.035 if long_ else 0.022, 0.01, 0.1 if long_ else 0.06),
              (math.sin(a) * 0.43, -0.18, zc + math.cos(a) * 0.43), dark, round_=0.004,
              rot=(0, a, 0), name="tick")
    for ang, length, w in ((-60, 0.27, 0.05), (45, 0.38, 0.035)):  # saat və dəqiqə əqrəbi
        a = math.radians(ang)
        S.box((w, 0.012, length), (math.sin(a) * length / 2, -0.19, zc + math.cos(a) * length / 2), dark,
              round_=0.008, rot=(0, a, 0), name="hand")
    S.cylinder(0.045, 0.03, (0, -0.2, zc), gold, rot=up, name="pin")
    for sx in (-1, 1):  # zənglər və ayaqlar
        a = sx * math.radians(38)
        bx, bz = math.sin(a) * 0.66, zc + math.cos(a) * 0.66
        S.dome(0.2, (bx, 0, bz), gold, cut=0.0, scale=(1, 1, 0.9), thickness=0.02, name="bell")
        S.sphere(0.035, (bx, 0, bz + 0.19), gold, name="bell_knob")
        S.box((0.06, 0.06, 0.36), (sx * 0.34, 0.02, 0.2), gold, round_=0.025, rot=(0, sx * -0.45, 0), name="foot")
    S.cylinder(0.025, 0.2, (0, 0, zc + 0.7), gold, name="hammer_stem")
    S.box((0.5, 0.05, 0.05), (0, 0, zc + 0.8), gold, round_=0.02, name="handle")
    return None


def money():
    """Kisə + qızıl sikkə qalaqları (sikkələrdə yazı/rəmz yoxdur)."""
    gold = metal(GOLD, rough=0.22)
    pouch = matte(EMERALD_DARK, rough=0.55)
    S.sphere(0.5, (0.4, 0.3, 0.46), pouch, scale=(1, 0.95, 0.92), name="pouch")
    S.capsule(0.16, 0.12, 0.2, (0.4, 0.3, 0.96), pouch, round_=0.04, name="neck")
    S.capsule(0.12, 0.26, 0.2, (0.4, 0.3, 1.12), pouch, round_=0.05, name="ruffle")
    S.torus(0.15, 0.035, (0.4, 0.3, 0.99), gold, name="tie")
    coin = 0.06
    for (x, y, n) in ((-0.42, -0.25, 9), (-0.02, -0.55, 5), (-0.82, 0.12, 6)):
        for i in range(n):
            jitter = ((i * 37) % 7 - 3) * 0.007
            S.cylinder(0.26, coin, (x + jitter, y - jitter, coin / 2 + i * coin), gold, round_=0.014, name="coin")
        S.torus(0.19, 0.01, (x, y, n * coin + 0.002), gold, name="coin_ring")
    for (x, y, rx) in ((0.45, -0.6, 0.0), (-0.65, -0.72, 0.35)):
        S.cylinder(0.26, coin, (x, y, coin / 2 + (0.07 if rx else 0)), gold, rot=(rx, 0, 0), round_=0.014, name="coin")
    return None


def eye():
    """Ayrıca göz (bədən üzvü kartı): ağ badam forması, bəbək, parıltı."""
    white = matte("#F1EEE6", rough=0.35, coat=0.6)
    S.sphere(0.5, (0, 0, 0.7), white, scale=(1.5, 0.42, 0.78), name="sclera")
    S.sphere(0.27, (0, -0.12, 0.7), matte("#4E8A6A", rough=0.3, coat=0.8), scale=(1, 0.42, 1), name="iris")
    S.sphere(0.13, (0, -0.2, 0.7), matte("#0E1012", rough=0.2, coat=1.0), scale=(1, 0.3, 1), name="pupil")
    S.sphere(0.05, (-0.08, -0.25, 0.78), matte("#FFFFFF", rough=0.1), scale=(1, 0.4, 1), name="glint")
    # Üst və alt qapaq — dəri rəngli nazik qövslər (üzün qalanı yoxdur).
    skin = matte(SKIN, rough=0.5)
    up = (math.pi / 2, 0, 0)
    S.arc(0.62, 0.05, (0, -0.03, 0.47), skin, 30, 150, rot=up, scale=(1.25, 1, 1), name="lid_top")
    S.arc(0.62, 0.035, (0, -0.03, 0.93), skin, 215, 325, rot=up, scale=(1.2, 1, 1), name="lid_bottom")
    return None


def ear():
    """Ayrıca qulaq (bədən üzvü kartı) + yanında səs dalğaları."""
    skin = matte(SKIN, rough=0.5)
    inner = matte("#B98C68", rough=0.55)
    up = (math.pi / 2, 0, 0)
    zc = 0.95
    # Xarici qıvrım (helix): açıq qövs, alt-ön tərəfi açıqdır (başa bitişən yer).
    S.arc(0.36, 0.1, (0, 0, zc), skin, -70, 200, rot=up, scale=(0.72, 1, 1.15), name="helix")
    S.sphere(0.3, (0.0, 0.06, zc - 0.05), inner, scale=(0.7, 0.35, 1.05), name="concha")
    S.arc(0.2, 0.06, (0.02, -0.02, zc + 0.02), skin, 0, 190, rot=up, scale=(0.75, 1, 1.1), name="antihelix")
    S.sphere(0.15, (0.02, 0, zc - 0.43), skin, scale=(0.9, 0.55, 1.05), name="lobe")
    S.sphere(0.07, (-0.2, -0.02, zc - 0.12), skin, scale=(0.8, 0.6, 1.1), name="tragus")
    gold = metal(GOLD, rough=0.3)
    for i, r in enumerate((0.36, 0.56)):
        S.arc(r, 0.03, (-0.5, -0.02, zc), gold, 140, 220, rot=up, name=f"wave{i}")
    return None
