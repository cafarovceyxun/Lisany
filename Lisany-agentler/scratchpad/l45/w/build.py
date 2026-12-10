import json, sys
sys.path.insert(0,'/Users/macbook/Desktop/Lisany-agentler/scratchpad/l45/w')
from tr import TR

class B:
    def __init__(s,n,start): s.n=n; s.i=start; s.items=[]
    def _id(s):
        x=f"q{s.n}_{s.i:02d}"; s.i+=1; return x
    def choice(s,prompt,opts,tr,hint,focus,label=None,kind="choice"):
        d={"id":s._id(),"kind":kind}
        if label: d["label"]=label
        d.update({"promptAr":prompt,"options":opts,"answer":0,"hint":hint,"focus":focus,"tr":tr}); s.items.append(d)
    def ending(s,*a,**k): s.choice(*a,kind="ending",**k)
    def listen(s,prompt,opts,hint,focus):
        s.items.append({"id":s._id(),"kind":"listen","promptAr":prompt,"options":opts,"answer":0,"hint":hint,"focus":focus})
    def order(s,az,ans,extra,hint,focus):
        toks=ans.split(" ")
        opts=toks+extra
        s.items.append({"id":s._id(),"kind":"order","promptAz":az,"options":opts,"orderAnswer":ans,"hint":hint,"focus":focus})
    def match(s,pairs):
        s.items.append({"id":s._id(),"kind":"match","pairs":pairs})
    def pick(s,label,prompt,opts,hint,focus):
        s.items.append({"id":s._id(),"kind":"pick","label":label,"promptAr":prompt,"options":opts,"answer":0,"hint":hint,"focus":focus})
