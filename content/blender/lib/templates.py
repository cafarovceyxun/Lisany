"""Şablonlar: scenes.json-dakı `template` adı → səhnəni quran funksiya.

Hər funksiya obyektləri qurur və kamera spesifikasiyası qaytarır: None — avtomatik (fit_camera),
dict — sabit kamera (seriya şəkillərində bütün seriyada eyni kamera).

Təsvir qaydası (2026-12-14, CLAUDE.md): canlı varlığın üzündə göz/burun/ağız yoxdur. Fiqurun başı hamar
kürədir — bu formada üz cizgisi yaranmır, ona görə qaydanı hər şəkildə ayrıca yoxlamaq lazım deyil.
"""


from . import animals, people, things
from . import shapes as S
from .materials import glass, matte, metal
from .palette import EMERALD, GLASS, GOLD


# ---------------------------------------------------------------- məkan seriyası

STAND_LEG = 0.75
BALL_R = 0.24
SPATIAL_CAMERA = {"target": (0, 0, 1.05), "azimuth": 28, "elevation": 13, "distance": 6.9}


def spatial(where="in"):
    """Şüşə qutu (qızılı çərçivə, dörd ayaq) + yaşıl top. Kamera bütün seriyada eynidir."""
    gold = metal(GOLD, rough=0.25)
    L = STAND_LEG
    S.box((1, 1, 1), (0, 0, L + 0.5), glass(GLASS, alpha=0.22), round_=0.0, name="glass")
    S.frame_edges((1, 1, 1), (0, 0, L + 0.5), gold, thickness=0.05, name="frame")
    for x in (-0.5, 0.5):
        for y in (-0.5, 0.5):
            S.cylinder(0.032, L, (x, y, L / 2), gold, name="leg")
    pos = {
        "in": (0, 0, L + BALL_R + 0.02),
        "on": (0, 0, L + 1 + BALL_R + 0.02),
        "under": (0, 0, BALL_R),
        "front": (0, -1.0, BALL_R),
        "behind": (0, 1.0, BALL_R),
    }[where]
    S.sphere(BALL_R, pos, matte(EMERALD, rough=0.25, coat=0.8), name="ball")
    return SPATIAL_CAMERA


BUILD = {
    "book": things.book,
    "clock": things.clock,
    "money": things.money,
    "eye": things.eye,
    "ear": things.ear,
    "person": people.single,
    "family": people.family,
    "crowd": people.crowd,
    "camel": animals.camel,
    "donkey": animals.donkey,
    "spatial": spatial,
}

# Kontur (arxa) işığının rəngi şablona görə.
RIM = {"spatial": EMERALD}
