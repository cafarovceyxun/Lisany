#!/usr/bin/env python3
"""Lüğətdəki "Quranda N×" rəqəmləri — Quranic Arabic Corpus (v0.4) morfologiyasından.

Hər lüğət sözünün say qaydası `content/quran_counts.json`-dadır (id → {"spec", "count"}).
Bu skript Corpus faylından (`content/raw/quranic-corpus-morphology-0.4.zip`, dəyişdirilmir)
hər qaydanı sayır və:

  python3 -I content/tools/quran_corpus_counts.py           # yoxla: JSON-dakı count düzdürmü
  python3 -I content/tools/quran_corpus_counts.py --update  # count-ları JSON-a yaz
  python3 -I content/tools/quran_corpus_counts.py --apply   # JSON-dakı rəqəmləri dərs fayllarına yaz

`--apply` Kitab 1–2-nin `app/lib/data/course.dart` və `lessons/*.dart` fayllarını və Kitab 3–4-ün
`content/books_3_4.json`-unu dəyişir (sonra build_books_3_4.py + dart format).

Qaydalar (lemma adları Corpus-un Buckwalter yazılışındadır):
  L:lem[+lem2]      lemmanın bütün formaları (+ lüğətdə göstərilən cəmin ayrıca lemması)
  F:lem:X,Y,!Z      lemma + Corpus xüsusiyyətləri (IMPF, 3MS, PASS, JUS, INTG…; ! — olmasın)
  S:lem:3MS         lemma + bitişik əvəzlik (فِيهِ = fiY + 3MS)
  P:3MP             müstəqil əvəzlik (önündə ön qoşma olmayan, هُمْ)
  X:lem:pref        lemma + müəyyən önlük (لَقَدْ = qad + l:EMPH+)
  W:lem:f1|f2       lemma + kök seqmentinin yazılışı bunlardan biri ilə başlayır (أَهْلُونَ)
  B:lem1 lem2       ardıcıl iki söz (أَحَدَ عَشَرَ)
  a;b               qaydaların cəmi
  0                 Quranda yoxdur

Lüğət forması lemmanın özüdürsə (كَتَبَ, بَيْتٌ) lemma sayı, təsrif olunmuş formadırsa
(كُنْتُ, يَكْتُبُ, لَمْ يَكُنْ) həmin formanın sayı verilir. Söz bir dəfə sayılır — eyni ayədə
iki dəfə gəlsə, iki.
"""

import json
import re
import sys
import zipfile
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CORPUS = ROOT / "content" / "raw" / "quranic-corpus-morphology-0.4.zip"
COUNTS = ROOT / "content" / "quran_counts.json"
LESSONS = ROOT / "app" / "lib" / "data" / "lessons"
BOOKS_3_4 = ROOT / "content" / "books_3_4.json"


def load_corpus():
    with zipfile.ZipFile(CORPUS) as z:
        lines = z.read("quranic-corpus-morphology-0.4.txt").decode("utf-8").splitlines()
    words = defaultdict(list)
    order = []
    for line in lines:
        if not line.startswith("("):
            continue
        loc, form, tag, feat = line.split("\t")
        w = loc.rsplit(":", 1)[0]
        if w not in words:
            order.append(w)
        words[w].append((form, tag, feat))
    recs = []
    for w in order:
        segs = words[w]
        stems = [(t, ft) for _, t, ft in segs if "STEM" in ft]
        form = next(f for f, _, ft in segs if "STEM" in ft) if stems else None
        if not stems:
            continue
        tag, feat = stems[0]
        parts = feat.split("|")
        recs.append({
            "lem": next((p[4:] for p in parts if p.startswith("LEM:")), None),
            "lems": {p[4:] for _, ft in stems for p in ft.split("|") if p.startswith("LEM:")},
            "f": set(parts[1:]) | {tag},
            "tag": tag,
            "form": form,
            "pre": {t for _, t, ft in segs if "PREFIX" in ft},
            "pref": {ft.split("|")[1] for _, _, ft in segs if "PREFIX" in ft},
            "suf": {ft.split("PRON:")[1] for _, t, ft in segs if "SUFFIX" in ft and "PRON:" in ft},
        })
    return recs


def _feat(x):
    return "MOOD:JUS" if x == "JUS" else x


def count(recs, spec):
    if spec == "0":
        return 0
    if ";" in spec:
        return sum(count(recs, s) for s in spec.split(";"))
    kind, rest = spec.split(":", 1)
    if kind == "L":
        ls = set(rest.split("+"))
        return sum(1 for r in recs if r["lems"] & ls)
    if kind == "F":
        lem, fs = rest.rsplit(":", 1)
        toks = fs.split(",")
        need = {_feat(x) for x in toks if not x.startswith("!")}
        neg = {_feat(x[1:]) for x in toks if x.startswith("!")}
        return sum(1 for r in recs if r["lem"] == lem and need <= r["f"] and not neg & r["f"])
    if kind == "S":
        lem, pgn = rest.rsplit(":", 1)
        return sum(1 for r in recs if r["lem"] == lem and pgn in r["suf"])
    if kind == "P":
        return sum(1 for r in recs if r["tag"] == "PRON" and rest in r["f"] and "P" not in r["pre"])
    if kind == "X":
        lem, pf = rest.split(":", 1)
        return sum(1 for r in recs if r["lem"] == lem and pf in r["pref"])
    if kind == "W":
        lem, forms = rest.split(":", 1)
        fs = tuple(forms.split("|"))
        return sum(1 for r in recs if r["lem"] == lem and r["form"].startswith(fs))
    if kind == "B":
        a, b = rest.split(" ")
        return sum(1 for x, y in zip(recs, recs[1:]) if x["lem"] == a and y["lem"] == b)
    raise ValueError(f"naməlum qayda: {spec}")


def compute():
    recs = load_corpus()
    data = json.loads(COUNTS.read_text(encoding="utf-8"))
    bad = []
    for vid, e in data.items():
        n = count(recs, e["spec"])
        if e["spec"] != "0" and n == 0:
            bad.append(f"{vid}: '{e['spec']}' heç nə tapmadı (lemma adı səhvdir?)")
        e["new"] = n
    return data, bad


def apply_counts(data):
    want = {k: v["count"] for k, v in data.items()}
    seen = set()
    vocab_re = re.compile(r"(Vocab\(\s*'([^']+)',\s*'[^']*',\s*'[^']*',\s*'[^']*',\s*)(\d+)", re.S)
    files = [LESSONS.parent / "course.dart"] + sorted(LESSONS.glob("*.dart"))
    for f in files:
        if f.name.startswith(("b3_", "b4_")):
            continue  # Kitab 3–4 JSON-dan yaranır
        s = f.read_text(encoding="utf-8")

        def sub(m):
            vid = m.group(2)
            seen.add(vid)
            return m.group(1) + str(want[vid]) if vid in want else m.group(0)

        t = vocab_re.sub(sub, s)
        if t != s:
            f.write_text(t, encoding="utf-8")
    books = json.loads(BOOKS_3_4.read_text(encoding="utf-8"))
    n = 0

    def walk(x):
        nonlocal n
        if isinstance(x, dict):
            if "quran_count" in x and isinstance(x.get("id"), str) and x["id"] in want:
                seen.add(x["id"])
                if x["quran_count"] != want[x["id"]]:
                    x["quran_count"] = want[x["id"]]
                    n += 1
            for v in x.values():
                walk(v)
        elif isinstance(x, list):
            for v in x:
                walk(v)

    walk(books)
    BOOKS_3_4.write_text(json.dumps(books, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    missing = sorted(set(want) - seen)
    if missing:
        sys.exit(f"dərs fayllarında tapılmadı: {missing[:10]}")
    print(f"yazıldı; books_3_4.json-da {n} dəyişiklik")


def main():
    data, bad = compute()
    for b in bad:
        print("XƏTA", b)
    diff = [(k, e["count"], e["new"]) for k, e in data.items() if e.get("count") != e["new"]]
    if "--update" in sys.argv:
        for e in data.values():
            e["count"] = e.pop("new")
        COUNTS.write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
        print(f"{len(data)} söz, {len(diff)} rəqəm yeniləndi")
    elif "--apply" in sys.argv:
        if diff or bad:
            sys.exit("əvvəl --update")
        apply_counts(data)
    else:
        for k, old, new in diff:
            print(f"{k}: JSON {old}, Corpus {new}")
        print("düzdür" if not diff and not bad else f"{len(diff)} fərq")
        sys.exit(1 if diff or bad else 0)


if __name__ == "__main__":
    main()
