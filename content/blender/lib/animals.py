"""Heyvanlar — yumşaq oyuncaq formaları, gözsüz (CLAUDE.md, 2026-12-14). Hamısı −X istiqamətinə baxır."""

import math

from . import shapes as S
from .materials import matte, metal
from .palette import EMERALD_DARK, GOLD


def _limb(p0, p1, r, mat, name="limb"):
    """İki nöqtə arasında kapsul (XZ müstəvisində)."""
    dx, dz = p1[0] - p0[0], p1[2] - p0[2]
    length = math.hypot(dx, dz)
    mid = ((p0[0] + p1[0]) / 2, (p0[1] + p1[1]) / 2, (p0[2] + p1[2]) / 2)
    tilt = math.atan2(dx, dz)
    return S.capsule(r, r * 0.9, length, mid, mat, rot=(0, tilt, 0), name=name)


def _head(base, tip, r, mat, name="head"):
    """Baş — iki nöqtə arasında uzunsov ellipsoid (boru yox): qalın, ucu yumru."""
    dx, dz = tip[0] - base[0], tip[2] - base[2]
    length = math.hypot(dx, dz)
    mid = ((base[0] + tip[0]) / 2, 0, (base[2] + tip[2]) / 2)
    o = S.sphere(r, mid, mat, scale=(1, 0.8, length / (2 * r)), name=name)
    o.rotation_euler = (0, math.atan2(dx, dz), 0)
    return o


def _camel(saddle=False):
    fur = matte("#C8A275", rough=0.7)
    dark = matte("#9C7A50", rough=0.7)
    S.sphere(0.55, (0, 0, 1.25), fur, scale=(1.4, 0.75, 0.72), name="body")
    S.sphere(0.36, (0.08, 0, 1.64), fur, scale=(1.05, 0.8, 0.95), name="hump")
    for x in (-0.5, 0.52):
        for y in (-0.2, 0.2):
            _limb((x, y, 1.1), (x + (0.03 if x > 0 else -0.02), y, 0.07), 0.1, fur, "leg")
            S.sphere(0.11, (x, y, 0.06), dark, scale=(1.3, 1, 0.55), name="hoof")
    _limb((-0.62, 0, 1.3), (-1.0, 0, 1.82), 0.17, fur, "neck")
    _head((-0.9, 0, 1.98), (-1.5, 0, 1.86), 0.21, fur)
    S.sphere(0.15, (-1.45, 0, 1.83), fur, scale=(1, 0.9, 0.85), name="muzzle")
    for y in (-0.11, 0.11):
        S.sphere(0.06, (-0.92, y, 2.17), dark, scale=(0.8, 0.6, 1.4), name="ear")
    _limb((0.75, 0, 1.3), (0.84, 0, 0.92), 0.04, dark, "tail")
    if saddle:
        S.sphere(0.42, (0.08, 0, 1.68), matte(EMERALD_DARK, rough=0.5), scale=(1.12, 0.84, 0.75), name="blanket")
        S.torus(0.45, 0.022, (0.08, 0, 1.57), metal(GOLD, rough=0.3), scale=(1.1, 0.83, 1), name="trim")
        for y in (-0.34, 0.34):
            S.box((0.36, 0.03, 0.42), (0.08, y, 1.42), matte(EMERALD_DARK, rough=0.5), round_=0.015, name="flap")
            S.box((0.38, 0.035, 0.035), (0.08, y, 1.22), metal(GOLD, rough=0.3), round_=0.01, name="flap_trim")


def camel(saddle=True, calf=False):
    S.group(lambda: _camel(saddle))
    if calf:
        S.group(lambda: _camel(False), (0.25, -0.85, 0), -8, 0.52, name="calf")
    return None


def _donkey():
    fur = matte("#8E949C", rough=0.7)
    light = matte("#C9CDD2", rough=0.7)
    dark = matte("#3B3F46", rough=0.6)
    S.sphere(0.5, (0, 0, 0.98), fur, scale=(1.3, 0.72, 0.72), name="body")
    S.sphere(0.36, (0, 0, 0.86), light, scale=(1.4, 0.76, 0.55), name="belly")
    for x in (-0.42, 0.44):
        for y in (-0.18, 0.18):
            _limb((x, y, 0.85), (x, y, 0.07), 0.09, fur, "leg")
            S.sphere(0.09, (x, y, 0.05), dark, scale=(1.2, 1, 0.6), name="hoof")
    _limb((-0.5, 0, 1.05), (-0.8, 0, 1.45), 0.2, fur, "neck")
    _head((-0.82, 0, 1.6), (-1.13, 0, 1.18), 0.18, fur)
    S.sphere(0.15, (-1.12, 0, 1.17), light, scale=(1, 0.9, 0.85), name="muzzle")
    for y in (-0.08, 0.08):
        _limb((-0.8, y, 1.66), (-0.7 + (0.02 if y > 0 else -0.02), y * 1.8, 2.08), 0.06, fur, "ear")
    _limb((-0.68, 0, 1.68), (-0.4, 0, 1.25), 0.045, dark, "mane")
    _limb((0.6, 0, 1.05), (0.68, 0, 0.62), 0.03, fur, "tail")
    S.sphere(0.06, (0.69, 0, 0.58), dark, scale=(0.8, 0.8, 1.5), name="tuft")


def donkey():
    S.group(_donkey)
    return None
