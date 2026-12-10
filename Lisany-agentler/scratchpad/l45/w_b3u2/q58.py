# Helper + lesson 58 and 59
import random
def shuf(opts, seed):
    # opts[0] correct; return shuffled, answer idx
    r = random.Random(seed)
    idx = list(range(len(opts))); r.shuffle(idx)
    return [opts[i] for i in idx], idx.index(0)

def mk(n, num, kind, seed, **kw):
    e = {"id": f"q{n}_{num:02d}", "kind": kind}
    if kind in ("choice", "ending", "pick", "listen"):
        opts, a = shuf(kw.pop("opts"), seed*7+num)
        if kind == "listen" or kind == "pick" or kind == "choice" or kind == "ending":
            pass
    if kind == "choice" or kind == "ending":
        if kw.get("label"): e["label"] = kw["label"]
        e["promptAr"] = kw["ar"]; e["options"] = opts; e["answer"] = a
        e["hint"] = kw["hint"]; e["focus"] = kw["focus"]; e["tr"] = kw["tr"]
    elif kind == "listen":
        e["promptAr"] = kw["ar"]; e["options"] = opts; e["answer"] = a
        e["hint"] = kw["hint"]; e["focus"] = kw["focus"]
    elif kind == "pick":
        e["label"] = kw["label"]
        if kw.get("az"): e["promptAz"] = kw["az"]
        if kw.get("ar"): e["promptAr"] = kw["ar"]
        e["options"] = opts; e["answer"] = a
        e["hint"] = kw["hint"]; e["focus"] = kw["focus"]
    elif kind == "order":
        words = kw["words"]; dis = kw.get("dis", [])
        o = words + dis
        random.Random(seed*13+num).shuffle(o)
        e["promptAz"] = kw["az"]; e["options"] = o
        e["orderAnswer"] = " ".join(words)
        e["hint"] = kw["hint"]; e["focus"] = kw["focus"]
    elif kind == "match":
        e["pairs"] = kw["pairs"]
    return e

def build(n, specs, base):
    out = []
    for i, (kind, kw) in enumerate(specs):
        out.append(mk(n, base+i, kind, n, **kw))
    return out
