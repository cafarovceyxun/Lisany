#!/usr/bin/env python3
"""Quran app paketi: Tanzil mətni + Azərbaycan tərcüməsi + söz-söz məna.

Giriş (content/raw/):
  quran-uthmani.txt            Tanzil Uthmani (dəyişdirilmir)
  quran_translations_data.json AnaMuslim tərcüməsi (Mürşüd Yusifoğlu), Supabase-dən
  wbw_az.json.gz               AnaMuslim söz-söz Azərbaycan mənaları

Çıxış:
  app/assets/quran/quran.json.gz

Quran mətni dəyişdirilmir. Yalnız bir şey çıxarılır: Tanzil-in yükləmə zamanı
əlavə etdiyi "bismillah" seçimi (2–114-cü surələrin 1-ci ayəsinin əvvəlindəki
bəsmələ, 9-cu surədən başqa). Bu, standart Tanzil mətnində ayənin hissəsi deyil.
"""

import gzip
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RAW = ROOT / "content" / "raw"
OUT = ROOT / "app" / "assets" / "quran" / "quran.json.gz"

MARKS = range(0x06D6, 0x06EE)  # dayanma və s. Quran işarələri


def tanzil_version(lines):
    for l in lines:
        m = re.search(r"Tanzil Quran Text \(([^)]+)\)", l)
        if m:
            return m.group(1)
    return "?"


def words(text):
    """Ayəni sözlərə bölür; təkcə işarədən ibarət tokeni əvvəlki sözə birləşdirir."""
    out = []
    for t in text.split(" "):
        if not t:
            continue
        if out and all(ord(c) in MARKS for c in t):
            out[-1] = f"{out[-1]} {t}"
        else:
            out.append(t)
    return out


def main():
    lines = (RAW / "quran-uthmani.txt").read_text(encoding="utf-8").splitlines()
    version = tanzil_version(lines)
    ayahs = {}
    stripped = 0
    # Bəsmələ prefiksi faylın öz 1:1 ayəsindən götürülür (əl ilə yazılmır).
    first = next(l for l in lines if l.startswith("1|1|"))
    basmala = first.split("|", 2)[2] + " "
    for l in lines:
        if not l or l.startswith("#"):
            continue
        s, a, text = l.split("|", 2)
        s, a = int(s), int(a)
        if a == 1 and s not in (1, 9):
            # 95 və 97-də Tanzil birinci sözü şəddə ilə yazır (بِّسْمِ).
            head, _, rest = text.partition(" ")
            b_head, _, b_rest = basmala.partition(" ")
            if head.replace("\u0651", "") == b_head and rest.startswith(b_rest):
                text = rest[len(b_rest):]
                stripped += 1
        w = words(text)
        assert " ".join(w) == text, f"{s}:{a} sözlərdən bərpa olunmur"
        ayahs[(s, a)] = {"t": w}
    assert len(ayahs) == 6236, len(ayahs)
    assert stripped == 112, f"bəsmələ əlavəsi 112 surədə gözlənirdi, {stripped} tapıldı"

    tr = json.loads((RAW / "quran_translations_data.json").read_text())
    for r in tr:
        key = (r["chapter_no"], r["verse_no"])
        ayahs[key]["az"] = re.sub(r"^-\d+:\s*", "", r["text"] or "").strip()
    missing_tr = [k for k, v in ayahs.items() if not v.get("az")]

    wbw = json.load(gzip.open(RAW / "wbw_az.json.gz"))["verses"]
    mismatch = []
    for (s, a), v in ayahs.items():
        entry = wbw.get(f"{s}{a:03d}", {})
        toks = [entry[k] for k in sorted(entry, key=int) if entry[k][1]]
        if len(toks) == len(v["t"]):
            v["w"] = [[m, tr_] for m, tr_ in toks]
        else:
            mismatch.append(f"{s}:{a} ({len(v['t'])}≠{len(toks)})")

    data = {
        "meta": {
            "text": f"Tanzil.net — {version}, CC BY 3.0, dəyişdirilməyib",
            "translation": "Mürşüd Yusifoğlu (AnaMuslim)",
            "wbw": "AnaMuslim — azərbaycanca sözbəsöz",
        },
        "ayahs": {f"{s}:{a}": v for (s, a), v in sorted(ayahs.items())},
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    raw = json.dumps(data, ensure_ascii=False, separators=(",", ":")).encode()
    OUT.write_bytes(gzip.compress(raw, 9))

    print(f"Tanzil: {version}; ayə: {len(ayahs)}; bəsmələ əlavəsi çıxarıldı: {stripped}")
    print(f"tərcüməsiz ayə: {len(missing_tr)}; söz-söz uyğun gəlməyən: {len(mismatch)} {mismatch[:5]}")
    print(f"{OUT.relative_to(ROOT)}: {OUT.stat().st_size / 1e6:.2f} MB (açılmış {len(raw) / 1e6:.1f} MB)")
    if missing_tr:
        sys.exit("tərcümə çatışmır")


if __name__ == "__main__":
    main()
