#!/usr/bin/env python3
"""content/books_3_4.json → app-ın Dart dərs faylları (Kitab 3 və 4).

  app/lib/data/lessons/b{3,4}_unitN.dart   — Lesson + 1-ci səviyyə təmrinləri
  app/lib/data/levels/levels_b{3,4}_unitN.dart — 2–5-ci səviyyə

Fayllar yaradılandır — əl ilə dəyişmə, JSON-u düzəlt və skripti yenidən işlət:

  python3 -I content/tools/build_books_3_4.py
  (cd app && dart format lib/data/lessons lib/data/levels)

Quran mətni JSON-da yoxdur, yalnız surə:ayə + vurğu indeksi (Tanzil-dən gəlir).
"""

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "content" / "books_3_4.json"
LESSONS = ROOT / "app" / "lib" / "data" / "lessons"
LEVELS = ROOT / "app" / "lib" / "data" / "levels"

KINDS = {"choice", "listen", "order", "ending", "match", "pick"}


def q(s: str) -> str:
    """Dart tək dırnaqlı sətir."""
    s = s.replace("\\", "\\\\").replace("$", "\\$").replace("\n", "\\n")
    if "'" in s and '"' not in s:
        return f'"{s}"'
    return "'" + s.replace("'", "\\'") + "'"


def qlist(xs) -> str:
    return "[" + ", ".join(q(x) for x in xs) + "]"


def ex(e: dict) -> str:
    kind = e["kind"]
    if kind not in KINDS:
        sys.exit(f"{e['id']}: naməlum növ {kind}")
    out = [f"Ex(\n    {q(e['id'])},\n    ExKind.{kind},"]
    if "label" in e:
        out.append(f"    label: {q(e['label'])},")
    if "prompt_ar" in e:
        out.append(f"    promptAr: {q(e['prompt_ar'])},")
    if "prompt_az" in e:
        out.append(f"    promptAz: {q(e['prompt_az'])},")
    if "tr" in e:
        out.append(f"    tr: {q(e['tr'])},")
    if kind == "match":
        pairs = ", ".join(f"{q(k)}: {q(v)}" for k, v in e["pairs"].items())
        out.append(f"    pairs: {{{pairs}}},")
    else:
        out.append(f"    options: {qlist(e['options'])},")
        if kind == "order":
            out.append(f"    orderAnswer: {q(e['order_answer'])},")
            if e.get("order_alts"):
                out.append(f"    orderAlts: {qlist(e['order_alts'])},")
        else:
            out.append(f"    answer: {e['answer']},")
    if "hint" in e:
        out.append(f"    hint: {q(e['hint'])},")
    if e.get("focus"):
        out.append(f"    focus: {qlist(e['focus'])},")
    out.append("  ),")
    return "\n".join(out)


def ex_list(name: str, items) -> str:
    body = "\n  ".join(ex(e) for e in items)
    return f"const {name} = <Ex>[\n  {body}\n];\n"


def lesson(l: dict, lex: dict) -> str:
    n = l["n"]
    sec = {s["type"]: s for s in l["sections"]}
    st, qr = sec["structure"], sec["quran"]
    d = l["diagram"]
    if len(d["parts"]) != 2 or len(d.get("labels") or []) != 2:
        sys.exit(f"{n}: diagram 2 hissəli olmalıdır")
    kws = "\n    ".join(
        f"({q(k['ar'])}, {q(k['az'])}, {q(k['note'])})," for k in st["key_words"]
    )
    exs = "\n    ".join(
        f"Example({q(e['id'])}, {q(e['ar'])}, {q(e['az'])}, {q(e['voice'])}),"
        for e in sec["examples"]["items"]
    )
    refs = ", ".join(
        f"QuranRef({r['surah']}, {r['ayah']}, {q(r['surah_az'])}, {r['highlight']})"
        for r in qr["refs"]
    )
    vocab = []
    for vid in sec["vocab"]["items"]:
        v = lex[vid]
        plural = f", plural: {q(v['plural'])}" if v.get("plural") else ""
        vocab.append(
            f"Vocab({q(v['id'])}, {q(v['ar'])}, {q(v['az'])}, {q(v['root'])}, "
            f"{v['quran_count']}{plural}),"
        )
    vocab_s = "\n    ".join(vocab)
    objectives = "\n    ".join(f"{q(o)}," for o in l["objectives"])
    note = f"\n  quranNote: {q(qr['note_az'])}," if qr.get("note_az") else ""
    ex_sec = sec["exercises"]
    extra_levels = "".join(
        f"\n  level{k}: lesson{n}Level{k}," for k in (4, 5) if ex_sec.get(f"level{k}")
    )
    return f"""// {'─' * 26} Kitab {l['book']} · Dərs {l['lesson']} {'─' * 26}

const lesson{n} = Lesson(
  n: {n},
  ar: {q(l['title']['ar'])},
  az: {q(l['title']['az'])},
  objectives: [
    {objectives}
  ],
  diagram: ({q(d['parts'][0])}, {q(d['parts'][1])}, {q(d['az'])}),
  diagramLabels: ({q(d['labels'][0])}, {q(d['labels'][1])}),
  structure: {q(st['az'])},
  keyTitle: {q(st['key_title'])},
  keyWords: [
    {kws}
  ],
  examples: [
    {exs}
  ],
  quranWord: {q(qr['word'])},{note}
  quranRefs: [{refs}],
  vocab: [
    {vocab_s}
  ],
  exercises: lesson{n}Exercises,
  level2: lesson{n}Level2,
  level3: lesson{n}Level3,{extra_levels}
);

"""


HEADER = "// YARADILAN FAYL — content/tools/build_books_3_4.py (mənbə: content/books_3_4.json).\n"


def main():
    d = json.loads(SRC.read_text(encoding="utf-8"))
    lex = {v["id"]: v for v in d["lexicon"]}
    by_n = {l["n"]: l for l in d["lessons"]}
    written = []
    for book in d["books"]:
        b = book["book"]
        for unit in book["units"]:
            u = unit["unit"]
            ls = [by_n[n] for n in unit["lessons"]]
            name = f"b{b}_unit{u}"
            src = [
                HEADER,
                "import '../course.dart';\n",
                "import '../demo_data.dart';\n",
                "import '../exercises.dart';\n",
                f"import '../levels/levels_{name}.dart';\n\n",
                f"// Kitab {b} · Bölmə {u}: {unit['title_az']}.\n",
                "// Dərslər ümumi nömrə ilə saxlanır (bax: bookFirstLesson).\n",
                "// Qrammatika mənbəyi: Şəkərov, Mədinə kursu qrammatikası, "
                f"Kitab {b}.\n\n",
            ]
            lv = [HEADER, "import '../exercises.dart';\n\n",
                  f"// Kitab {b} · Bölmə {u} — 2–5-ci səviyyə (məşq, çətin, möhkəmləndirmə, ustalıq).\n\n"]
            for l in ls:
                ex_sec = next(s for s in l["sections"] if s["type"] == "exercises")
                src.append(lesson(l, lex))
                src.append(ex_list(f"lesson{l['n']}Exercises", ex_sec["level1"]))
                src.append("\n")
                lv.append(f"// Kitab {b} · Dərs {l['lesson']} (n {l['n']})\n\n")
                lv.append(ex_list(f"lesson{l['n']}Level2", ex_sec["level2"]))
                lv.append("\n")
                lv.append(ex_list(f"lesson{l['n']}Level3", ex_sec["level3"]))
                lv.append("\n")
                for k in (4, 5):
                    if ex_sec.get(f"level{k}"):
                        lv.append(ex_list(f"lesson{l['n']}Level{k}", ex_sec[f"level{k}"]))
                        lv.append("\n")
            (LESSONS / f"{name}.dart").write_text("".join(src), encoding="utf-8")
            (LEVELS / f"levels_{name}.dart").write_text("".join(lv), encoding="utf-8")
            written.append(name)
    print("yazıldı:", ", ".join(written))


if __name__ == "__main__":
    main()
