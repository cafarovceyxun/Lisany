import random
def _rot(correct, wrongs, pos):
    opts = list(wrongs)
    pos = pos % (len(opts)+1)
    opts.insert(pos, correct)
    return opts, pos
class Lv:
    def __init__(self, n, base, seed=0):
        self.n=n; self.base=base; self.items=[]; self.rng=random.Random(n*100+base+seed)
    def _id(self): return f"q{self.n}_{self.base+len(self.items):02d}"
    def _pos(self): return (len(self.items)*7+3)  # varied
    def C(self,label,ar,c,w,hint,focus,tr):
        o,p=_rot(c,w,self._pos()%(len(w)+1))
        d={"id":self._id(),"kind":"choice"}
        if label: d["label"]=label
        d.update(promptAr=ar,options=o,answer=p,hint=hint,focus=focus,tr=tr); self.items.append(d)
    def E(self,ar,c,w,hint,focus,tr):
        o,p=_rot(c,w,self._pos()%(len(w)+1))
        self.items.append({"id":self._id(),"kind":"ending","promptAr":ar,"options":o,"answer":p,"hint":hint,"focus":focus,"tr":tr})
    def L(self,ar,c,w,hint,focus):
        o,p=_rot(c,w,self._pos()%(len(w)+1))
        self.items.append({"id":self._id(),"kind":"listen","promptAr":ar,"options":o,"answer":p,"hint":hint,"focus":focus})
    def O(self,az,ans,dis,hint,focus):
        toks=ans.split(" ")+list(dis)
        for _ in range(20):
            self.rng.shuffle(toks)
            if " ".join(toks)!=ans: break
        self.items.append({"id":self._id(),"kind":"order","promptAz":az,"options":toks,"orderAnswer":ans,"hint":hint,"focus":focus})
    def M(self,pairs):
        self.items.append({"id":self._id(),"kind":"match","pairs":pairs})
    def P(self,label,prompt,c,w,hint,focus,ar=False):
        o,p=_rot(c,w,self._pos()%(len(w)+1))
        d={"id":self._id(),"kind":"pick","label":label}
        d["promptAr" if ar else "promptAz"]=prompt
        d.update(options=o,answer=p,hint=hint,focus=focus); self.items.append(d)
