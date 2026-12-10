import json, random, sys
sys.path.insert(0,'/Users/macbook/Desktop/Lisany-agentler/scratchpad/u4work')
from l9 import lesson9
from l10 import lesson10
from l11 import lesson11
from l12 import lesson12
from tr import TR
rnd=random.Random(45)
def shuf(e):
    if e["kind"] in ("choice","ending","listen","pick"):
        correct=e["options"][0]
        o=e["options"][:]; rnd.shuffle(o); e["options"]=o; e["answer"]=o.index(correct)
    elif e["kind"]=="order":
        o=e["options"][:]; rnd.shuffle(o); e["options"]=o
    return e
out={"lessons":{},"tr":dict(TR)}
for n,f in ((9,lesson9),(10,lesson10),(11,lesson11),(12,lesson12)):
    l4,l5=f()
    for e in l4+l5:
        shuf(e)
        if e["kind"] in ("choice","ending"): out["tr"][e["id"]]=e["tr"]
    out["lessons"][str(n)]={"level4":l4,"level5":l5}
json.dump(out,open('/Users/macbook/Desktop/Lisany-agentler/scratchpad/l45/out_unit4.json','w'),ensure_ascii=False,indent=1)
