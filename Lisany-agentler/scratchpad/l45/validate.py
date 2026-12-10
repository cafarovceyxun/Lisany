#!/usr/bin/env python3
"""4–5-ci səviyyə məzmununu yoxlayır: python3 -I validate.py <unit>  (məs. unit3, b2_unit4)

Oxuyur: in_<unit>.json (ixrac), out_<unit>.json (agentin yazdığı), grammar_keys.json.
"""
import json
import re
import sys
from collections import Counter
from pathlib import Path

D = Path(__file__).resolve().parent
unit = sys.argv[1]
src = json.loads((D / f"in_{unit}.json").read_text(encoding="utf-8"))
out = json.loads((D / f"out_{unit}.json").read_text(encoding="utf-8"))
gkeys = set(json.loads((D / "grammar_keys.json").read_text(encoding="utf-8")))

errors, warns = [], []
AR = re.compile(r"[\u0600-\u06FF]")
KINDS = {"choice", "listen", "order", "ending", "match", "pick"}


def err(m):
    errors.append(m)


for les in src:
    n = les["n"]
    known = set(les["knownSoFar"]) | gkeys
    old = [e for lv in ("1", "2", "3") for e in les["levels"][lv]]
    old_prompts = {e.get("promptAr") for e in old if e.get("promptAr")}
    old_orders = {e.get("orderAnswer") for e in old if e.get("orderAnswer")}
    got = out.get("lessons", {}).get(str(n))
    if not got:
        err(f"dərs {n}: lessons['{n}'] yoxdur")
        continue
    seen_prompts = set()
    for lvname, base in (("level4", 46), ("level5", 61)):
        exs = got.get(lvname) or []
        if len(exs) != 15:
            err(f"{n}/{lvname}: 15 sual olmalıdır, {len(exs)} var")
        kinds = Counter(e.get("kind") for e in exs)
        for k, mn in (("choice", 2), ("ending", 2), ("listen", 2), ("order", 2), ("match", 1)):
            if kinds[k] < mn:
                err(f"{n}/{lvname}: ən azı {mn} {k} lazımdır ({kinds[k]} var)")
        for i, e in enumerate(exs):
            want = f"q{n}_{base + i:02d}"
            eid = e.get("id")
            tag = f"{n}/{lvname}/{eid}"
            if eid != want:
                err(f"{tag}: id {want} olmalıdır")
            k = e.get("kind")
            if k not in KINDS:
                err(f"{tag}: naməlum növ {k}")
                continue
            for w in list(e.get("focus") or []) + list((e.get("pairs") or {}).keys()):
                if w not in known:
                    err(f"{tag}: '{w}' bu dərsə qədər lüğətdə/qrammatikada yoxdur (focus/pairs yalnız knownSoFar və ya grammar_keys)")
            if k == "match":
                p = e.get("pairs") or {}
                if len(p) != 4 or len(set(p.values())) != 4:
                    err(f"{tag}: match 4 cüt, təkrarsız mənalar")
                continue
            if not e.get("hint"):
                err(f"{tag}: hint (səhvdə izah) yoxdur")
            if not e.get("focus"):
                err(f"{tag}: focus boşdur")
            opts = e.get("options") or []
            if len(opts) < 2 or len(set(opts)) != len(opts):
                err(f"{tag}: variantlar ən azı 2 və təkrarsız olmalıdır")
            if k == "order":
                ans = e.get("orderAnswer") or ""
                if not e.get("promptAz"):
                    err(f"{tag}: order üçün promptAz lazımdır")
                toks = ans.split(" ")
                c_opts = Counter(opts)
                for t, c in Counter(toks).items():
                    if c_opts[t] < c:
                        err(f"{tag}: orderAnswer sözü '{t}' variantlarda yoxdur (dəqiq eyni yazılış)")
                if ans in old_orders:
                    err(f"{tag}: bu cümlə 1–3-cü səviyyədə artıq var")
                if "لَيْسَ" in toks and len(toks) > 1:
                    warns.append(f"{tag}: order-də لَيْسَ — CLAUDE.md tələsinə bax")
                continue
            a = e.get("answer")
            if not isinstance(a, int) or not (0 <= a < len(opts)):
                err(f"{tag}: answer indeksi səhvdir")
            if k in ("choice", "ending"):
                pa = e.get("promptAr") or ""
                if "___" not in pa:
                    err(f"{tag}: promptAr-da ___ boşluğu yoxdur")
                if not e.get("tr") or AR.search(e.get("tr", "")):
                    err(f"{tag}: tr (Azərbaycanca tam cümlə tərcüməsi) yoxdur və ya ərəbcədir")
                for o in opts:
                    if not AR.search(o):
                        err(f"{tag}: variant ərəbcə olmalıdır: {o}")
            if k == "listen":
                if not e.get("promptAr"):
                    err(f"{tag}: listen üçün promptAr lazımdır")
                if len(opts) < 3:
                    err(f"{tag}: listen üçün ən azı 3 Azərbaycanca variant")
                for o in opts:
                    if AR.search(o):
                        err(f"{tag}: listen variantı Azərbaycanca olmalıdır: {o}")
            if k == "pick" and not (e.get("promptAr") or e.get("promptAz")):
                err(f"{tag}: pick üçün promptAr və ya promptAz")
            pa = e.get("promptAr")
            if pa and k != "pick":
                if pa in old_prompts:
                    err(f"{tag}: bu cümlə 1–3-cü səviyyədə artıq var — yeni cümlə yaz")
                if pa in seen_prompts:
                    err(f"{tag}: bu cümlə 4–5-ci səviyyədə təkrarlanır")
                seen_prompts.add(pa)

    # Köhnə 1–3-cü səviyyə choice/ending üçün tərcümə.
    trs = out.get("tr", {})
    for e in old:
        if e["kind"] in ("choice", "ending"):
            t = trs.get(e["id"])
            if not t or AR.search(t):
                err(f"{n}: tr['{e['id']}'] yoxdur və ya ərəbcə hərf var")

for w in warns:
    print("XƏBƏRDARLIQ:", w)
if errors:
    print(f"{len(errors)} XƏTA:")
    for m in errors[:80]:
        print(" -", m)
    sys.exit(1)
print(f"OK: {unit} — {len(src)} dərs")
