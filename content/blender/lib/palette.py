"""Rənglər — mövcud SVG lüğət şəkillərinin palitrası (content/vocab_images/svg/*.svg).

Hamısı sRGB hex-dir; Blender materialına `lin()` ilə xətti rəng kimi verilir.
"""

BG = "#16181B"  # kartın fonu (C.bg-yə yaxın) — kompozitdə bütün kənarlar bu rəngdir
GOLD = "#D6B46A"
GOLD_LIGHT = "#F2D794"
GOLD_DARK = "#9E7E3C"
EMERALD = "#6FCF97"
EMERALD_DARK = "#2F7D5B"
BLUE = "#5BA8C9"
RED = "#E5737A"
SLATE = "#2B3038"  # tünd geyim
SLATE_LIGHT = "#454C57"
CREAM = "#EDE6D3"  # kağız, papaq
SKIN = "#D2A47E"  # üzsüz fiqurun dərisi (baş, əl) — cizgi yoxdur
GLASS = "#9FC3D6"

GLOW = {"gold": GOLD, "green": EMERALD, "blue": BLUE, "red": RED}


def srgb(hex_: str) -> tuple[float, float, float]:
    h = hex_.lstrip("#")
    return tuple(int(h[i : i + 2], 16) / 255 for i in (0, 2, 4))


def _to_lin(c: float) -> float:
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def lin(hex_: str, a: float = 1.0) -> tuple[float, float, float, float]:
    r, g, b = srgb(hex_)
    return (_to_lin(r), _to_lin(g), _to_lin(b), a)
