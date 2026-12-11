#!/usr/bin/env python3
"""KÖHNƏ — app rəqəmləri artıq quran_corpus_counts.py-dandır (Quranic Arabic Corpus).

Dərs sözlərinin Quranda neçə dəfə işləndiyini təxmini sayır (Tanzil mətni).

Üsul: hərəkələr silinir, Osmanlı yazısı (dagger alif, ٱ) adi yazıya
yaxınlaşdırılır; hər tokenin önündən و/ف + ب/ك/ل + ال, sonundan şəxs şəkilçisi
və tənvin əlifi atılır və qalan kök-forma sözün tək və ya cəm formasının
hərəkəsiz yazılışı ilə müqayisə olunur.

Bu, Quranic Arabic Corpus-un lemma saylarının TƏXMİNİDİR (forma uyğunluğu):
fel törəmələri sayılmır, bəzi qırıq cəm/hal formaları qaçırıla bilər.

  python3 -I content/tools/quran_counts.py هذا جبل:جبال ...
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TEXT = ROOT / "content" / "raw" / "quran-uthmani.txt"

DIAC = re.compile("[ؐ-ًؚ-ٟۖ-ۭـ]")
PREFIXES = ["وال", "فال", "بال", "كال", "لل", "ال", "و", "ف", "ب", "ك", "ل", "أ"]
SUFFIXES = ["هما", "كما", "هم", "هن", "كم", "كن", "نا", "ها", "ه", "ك", "ي", "ا"]


def norm(s: str, dagger: str = "") -> str:
    s = s.replace("ٰ", dagger)
    s = DIAC.sub("", s)
    s = re.sub("[ٱأإآ]", "ا", s)
    s = s.replace("ى", "ي")
    return s


def variants(tok: str):
    """Dagger alif bəzən adi yazıda əlifdir (كِتَٰب → كتاب), bəzən yox
    (هَٰذَا → هذا) — hər ikisi yoxlanılır."""
    return {norm(tok, ""), norm(tok, "ا")}


def candidates(tok: str):
    """Tokenin mümkün "çılpaq" formaları (önlük/şəkilçi atılmış)."""
    out = {tok}
    for p in [""] + PREFIXES:
        if not tok.startswith(p):
            continue
        t = tok[len(p):]
        if len(t) < 2:
            continue
        out.add(t)
        for s in SUFFIXES:
            if t.endswith(s) and len(t) - len(s) >= 2:
                out.add(t[: -len(s)])
    return out


def main():
    words = []
    for arg in sys.argv[1:]:
        forms = {norm(f) for f in arg.split(":")}
        words.append((arg, forms))
    counts = {a: 0 for a, _ in words}
    for line in TEXT.read_text(encoding="utf-8").splitlines():
        if not line or line.startswith("#"):
            continue
        for tok in line.split("|", 2)[2].split():
            c = set().union(*(candidates(v) for v in variants(tok)))
            for a, forms in words:
                if c & forms:
                    counts[a] += 1
    for a, _ in words:
        print(f"{a}\t{counts[a]}")


if __name__ == "__main__":
    main()
