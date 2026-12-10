#!/usr/bin/env python3
"""out_<bölmə>.json → layihə. python3 -I apply.py <bölmə> [...]

Kitab 1–2: Dart fayllarına birbaşa (tr sətri + level4/5 siyahıları + Lesson-a qoşma).
Kitab 3–4: content/books_3_4.json-a yazır (sonra generator işlədilməlidir).
"""
import json
import re
import sys
from pathlib import Path

D = Path(__file__).resolve().parent
ROOT = Path.home() / "Desktop" / "Lisany"
DATA = ROOT / "app" / "lib" / "data"
B34 = ROOT / "content" / "books_3_4.json"


def q(s: str) -> str:
    s = s.replace("\\", "\\\\").replace("$", "\\$").replace("\n", "\\n")
    if "'" in s and '"' not in s:
        return f'"{s}"'
    return "'" + s.replace("'", "\\'") + "'"


def qlist(xs) -> str:
    return "[" + ", ".join(q(x) for x in xs) + "]"


def dart_ex(e: dict) -> str:
    k = e["kind"]
    out = [f"Ex(\n    {q(e['id'])},\n    ExKind.{k},"]
    if e.get("label"):
        out.append(f"    label: {q(e['label'])},")
    if e.get("promptAr"):
        out.append(f"    promptAr: {q(e['promptAr'])},")
    if e.get("promptAz"):
        out.append(f"    promptAz: {q(e['promptAz'])},")
    if e.get("tr"):
        out.append(f"    tr: {q(e['tr'])},")
    if k == "match":
        pairs = ", ".join(f"{q(a)}: {q(b)}" for a, b in e["pairs"].items())
        out.append(f"    pairs: {{{pairs}}},")
    else:
        out.append(f"    options: {qlist(e['options'])},")
        if k == "order":
            out.append(f"    orderAnswer: {q(e['orderAnswer'])},")
        else:
            out.append(f"    answer: {e['answer']},")
    if e.get("hint"):
        out.append(f"    hint: {q(e['hint'])},")
    if e.get("focus"):
        out.append(f"    focus: {qlist(e['focus'])},")
    out.append("  ),")
    return "\n".join(out)


def dart_list(name, items):
    body = "\n  ".join(dart_ex(e) for e in items)
    return f"const {name} = <Ex>[\n  {body}\n];\n"


def add_tr(files, tr: dict):
    """Ex('id', …) blokunda promptAr sətrindən sonra tr sətri."""
    texts = {f: f.read_text(encoding="utf-8") for f in files}
    missing = []
    for eid, t in tr.items():
        if int(eid.split("_")[1]) > 45:  # yeni sualın tr-i öz içindədir
            continue
        pat = re.compile(r"Ex\(\n(\s+)'" + re.escape(eid) + r"',\n")
        for f, s in texts.items():
            m = pat.search(s)
            if not m:
                continue
            end = s.index("\n  ),", m.end())
            block = s[m.start():end]
            if "\n    tr: " in block or re.search(r"\n\s+tr: ", block):
                break
            pm = re.search(r"\n(\s+)promptAr:(?: [^\n]*|\n\s+[^\n]*),\n", block)
            if not pm:
                missing.append(eid)
                break
            ins = m.start() + pm.end()
            s = s[:ins] + f"{pm.group(1)}tr: {q(t)},\n" + s[ins:]
            texts[f] = s
            break
        else:
            missing.append(eid)
    for f, s in texts.items():
        f.write_text(s, encoding="utf-8")
    if missing:
        sys.exit(f"tr yeri tapılmadı: {missing[:10]}")


def apply_dart(unit, out):
    lessons_file = DATA / "lessons" / f"{unit}.dart"
    levels_file = DATA / "levels" / f"levels_{unit}.dart"
    files = [lessons_file, levels_file]
    if unit == "unit1":
        files += [DATA / "exercises.dart", DATA / "course.dart"]
    files = [f for f in files if f.exists()]
    add_tr(files, out["tr"])
    lv = levels_file.read_text(encoding="utf-8")
    for n, got in sorted(out["lessons"].items(), key=lambda x: int(x[0])):
        for k in (4, 5):
            name = f"lesson{n}Level{k}"
            if f"const {name} " in lv:
                sys.exit(f"{name} artıq var")
            lv += "\n" + dart_list(name, got[f"level{k}"])
        # Lesson(...)-a qoşma: lessons faylında və ya (dərs 1–2) course.dart-da.
        for f in [lessons_file, DATA / "course.dart"]:
            if not f.exists():
                continue
            s = f.read_text(encoding="utf-8")
            old = f"  level3: lesson{n}Level3,\n"
            if old in s:
                s = s.replace(
                    old,
                    old + f"  level4: lesson{n}Level4,\n  level5: lesson{n}Level5,\n",
                )
                f.write_text(s, encoding="utf-8")
                break
        else:
            sys.exit(f"dərs {n}: level3 sətri tapılmadı")
    levels_file.write_text(lv, encoding="utf-8")


SNAKE = {"promptAr": "prompt_ar", "promptAz": "prompt_az", "orderAnswer": "order_answer"}


def apply_json(out):
    d = json.loads(B34.read_text(encoding="utf-8"))
    by_n = {l["n"]: l for l in d["lessons"]}
    tr = dict(out["tr"])
    for n, got in out["lessons"].items():
        sec = next(s for s in by_n[int(n)]["sections"] if s["type"] == "exercises")
        for lvname in ("level1", "level2", "level3"):
            for e in sec[lvname]:
                if e["id"] in tr:
                    e["tr"] = tr.pop(e["id"])
        for k in (4, 5):
            sec[f"level{k}"] = [
                {SNAKE.get(a, a): b for a, b in e.items() if b not in (None, "", [])}
                for e in got[f"level{k}"]
            ]
    if tr:
        sys.exit(f"JSON-da tapılmayan tr id-ləri: {list(tr)[:10]}")
    B34.write_text(json.dumps(d, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


for unit in sys.argv[1:]:
    out = json.loads((D / f"out_{unit}.json").read_text(encoding="utf-8"))
    if unit.startswith(("b3_", "b4_")):
        apply_json(out)
    else:
        apply_dart(unit, out)
    print("tətbiq olundu:", unit)
