"""Üzsüz fiqurlar və onlardan qurulan səhnələr (ailə, qrup).

Təsvir qaydası (2026-12-14, CLAUDE.md): üzdə göz/burun/ağız yoxdur. Baş hamar kürədir; qadın və qız
örtüklüdür (örtüyün önündəki açıq yerdə də yalnız hamar baş görünür).

Qohumluq sözləri (أَبٌ، ابْنٌ، أَخٌ…) tək fiqurla bir-birindən seçilmir: səhnədə iki fiqur olur, sözün
göstərdiyi fiqur qızılı altlıq üstündə durur (`highlight`).
"""

import math

from . import shapes as S
from .materials import matte, metal
from .palette import CREAM, GOLD, SKIN, SLATE, SLATE_LIGHT

LOOK = {
    # kind: (geyim, örtük/papaq/saç, böyükdür?)
    "man": (SLATE, CREAM, True),
    "woman": ("#2F6E55", "#3F8A69", True),
    "boy": ("#3E6A8A", "#2B2420", False),
    "girl": ("#A9844A", "#C9A458", False),
}
CHILD_SCALE = 0.68


def _body_radius(z, z0, h, r0, r1):
    return r0 + (r1 - r0) * (z - z0) / h


def _person(kind):
    cloth, head_hex, adult = LOOK[kind]
    female = kind in ("woman", "girl")
    cloth_m = matte(cloth, rough=0.6)
    trim_m = metal(GOLD, rough=0.3)
    skin = matte(SKIN, rough=0.5)
    shoe = matte("#4A3A2A", rough=0.5)
    head_m = matte(head_hex, rough=0.65)

    z0, h = 0.06, 1.10
    r0, r1 = (0.35, 0.24) if female else (0.32, 0.24)
    top = z0 + h
    head_r = 0.2 if adult else 0.235  # uşağın başı bədəninə görə iri
    for sx in (-1, 1):
        S.sphere(0.09, (sx * 0.1, -0.13, 0.045), shoe, scale=(1, 1.5, 0.55), name="shoe")
    S.capsule(r0, r1, h, (0, 0, z0 + h / 2), cloth_m, round_=0.05, name="robe")
    S.capsule(0.13, 0.13, 0.66, (0, 0, top - 0.03), cloth_m, rot=(0, math.pi / 2, 0), name="shoulders")
    zr = 0.2
    S.torus(_body_radius(zr, z0, h, r0, r1) + 0.002, 0.016, (0, 0, zr), trim_m, name="hem")
    if not female:
        slope = math.atan((r0 - r1) / h)
        zs = 0.82
        S.box((0.05, 0.02, 0.5), (0, -_body_radius(zs, z0, h, r0, r1) - 0.006, zs), trim_m,
              round_=0.008, rot=(-slope, 0, 0), name="placket")
    for sx in (-1, 1):
        ah = 0.62
        tilt = sx * -0.07
        ax, az = sx * 0.3, top - ah / 2
        S.capsule(0.072, 0.068, ah, (ax, 0, az), cloth_m, rot=(0, tilt, 0), name="sleeve")
        bx = ax - math.sin(tilt) * ah / 2
        bz = az - math.cos(tilt) * ah / 2
        S.torus(0.066, 0.013, (bx + math.sin(tilt) * 0.06, 0, bz + 0.06), trim_m,
                rot=(0, tilt, 0), name="cuff")
        S.sphere(0.064, (bx, 0, bz - 0.01), skin, name="hand")

    hz = top + 0.16 + head_r * 1.06
    S.cylinder(0.065, 0.14, (0, 0, top + 0.12), skin, name="neck")
    S.sphere(head_r, (0, 0, hz), skin, scale=(1, 1, 1.06), name="head")
    if female:
        R = head_r * 1.12

        def opening(co):  # önündə oval açıq yer (hamar baş görünür) və boyun üçün alt
            oval = (co.x / (0.6 * R)) ** 2 + ((co.z + 0.08 * R) / (0.62 * R)) ** 2 < 1
            return (co.y < 0 and oval) or co.z < -0.8 * R

        S.shell(R, (0, 0, hz), head_m, opening, scale=(1, 1, 1.06), thickness=0.02, name="hijab")
        S.capsule(0.34, head_r * 0.85, 0.42, (0, 0, top + 0.08), head_m, round_=0.1, name="drape")
    else:
        S.torus(0.095, 0.02, (0, 0, top + 0.09), trim_m, name="collar")
        cut = 0.18 if kind == "man" else 0.02  # papaq / saç
        S.dome(head_r * 1.05, (0, 0, hz), head_m, cut=cut, scale=(1, 1, 1.06), name="cap")


def person(kind="man", loc=(0, 0, 0), rot=0.0, highlight=False):
    """Bir fiqur. highlight — qızılı altlıq: səhnədə sözün göstərdiyi fiqur."""
    adult = LOOK[kind][2]
    s = 1.0 if adult else CHILD_SCALE
    x, y, z = loc
    if highlight:
        S.cylinder(0.5 * s + 0.08, 0.035, (x, y, 0.0175), metal(GOLD, rough=0.22), round_=0.012, name="base")
        z += 0.035
    return S.group(lambda: _person(kind), (x, y, z), rot, s, name=kind)


# ---------------------------------------------------------------- səhnələr

def single(kind="man"):
    person(kind)
    return None


def family(people):
    """Yan-yana fiqurlar, bir-birinə azca dönük. people: [{"kind": "man", "highlight": true}, …]."""
    widths = [0.9 if LOOK[p["kind"]][2] else 0.9 * CHILD_SCALE for p in people]
    total = sum(widths) + 0.08 * (len(people) - 1)
    x = -total / 2
    n = len(people)
    for i, (p, w) in enumerate(zip(people, widths)):
        cx = x + w / 2
        turn = 0 if n == 1 else (-14 + 28 * i / (n - 1))
        person(p["kind"], (cx, 0, 0), turn, p.get("highlight", False))
        x += w + 0.08
    return None


def house(loc, rot=0.0, s=1.0):
    def build():
        S.box((0.9, 0.8, 0.7), (0, 0, 0.35), matte(SLATE_LIGHT, rough=0.6), round_=0.03, name="walls")
        S.pyramid(1.1, 0.5, (0, 0, 0.95), metal(GOLD, rough=0.35), name="roof")
        S.box((0.2, 0.04, 0.36), (0, -0.41, 0.18), matte("#3F8A69", rough=0.4), round_=0.02, name="door")
        S.box((0.16, 0.04, 0.16), (0.26, -0.41, 0.45), matte(GOLD, rough=0.4), round_=0.01, name="window")

    S.group(build, loc, rot, s, name="house")


def crowd(rows, houses=False):
    """Qrup: rows — öndən arxaya fiqur növlərinin siyahıları. houses — arxada kənd (قَوْمٌ)."""
    for r, kinds in enumerate(rows):
        n = len(kinds)
        step = 0.78
        for i, k in enumerate(kinds):
            x = (i - (n - 1) / 2) * step + (0.39 if r % 2 else 0)
            person(k, (x, r * 0.75, 0), (i - (n - 1) / 2) * -6)
    if houses:  # fiqurlardan hündür, arxada — damlar başların üstündən görünsün
        depth = len(rows) * 0.75 + 1.0
        for x, rot, s in ((-1.6, 14, 1.9), (0.15, -4, 2.2), (1.85, -14, 1.8)):
            house((x, depth + (0.4 if x == 0.15 else 0), 0), rot, s)
    return None
