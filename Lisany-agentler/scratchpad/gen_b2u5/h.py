import random
def _fin(q, lesson, num):
    q["id"] = f"q{lesson}_{num:02d}"
    return q
def C(label, pa, correct, wrong, tr, hint, focus, kind="choice"):
    opts = [correct] + wrong
    return dict(kind=kind, label=label, promptAr=pa, _opts=opts, tr=tr, hint=hint, focus=focus)
def E(pa, correct, wrong, tr, hint, focus, label=None):
    q = C(label, pa, correct, wrong, tr, hint, focus, kind="ending")
    if label is None: del q["label"]
    return q
def L(pa, correct, wrong, hint, focus):
    return dict(kind="listen", promptAr=pa, _opts=[correct]+wrong, hint=hint, focus=focus)
def O(pz, tokens, answer, hint, focus):
    return dict(kind="order", promptAz=pz, _opts=tokens, orderAnswer=answer, hint=hint, focus=focus)
def P(label, pz, correct, wrong, hint, focus):
    return dict(kind="pick", label=label, promptAz=pz, _opts=[correct]+wrong, hint=hint, focus=focus)
def M(pairs):
    return dict(kind="match", pairs=pairs)
def build(lesson, base, qs):
    out = []
    for i, q in enumerate(qs):
        q = dict(q)
        num = base + i
        rnd = random.Random(f"{lesson}-{num}")
        opts = q.pop("_opts", None)
        if opts is not None:
            if q["kind"] == "order":
                o = opts[:]; rnd.shuffle(o); q["options"] = o
            else:
                correct = opts[0]; o = opts[:]; rnd.shuffle(o)
                q["options"] = o; q["answer"] = o.index(correct)
        q["id"] = f"q{lesson}_{num:02d}"
        # key order
        order = ["id","kind","label","promptAr","promptAz","options","answer","orderAnswer","pairs","tr","hint","focus"]
        out.append({k: q[k] for k in order if k in q})
    assert len(out) == 15, (lesson, base, len(out))
    return out
