import sys,json
sys.path.insert(0,'/Users/macbook/Desktop/Lisany-agentler/scratchpad/l45/w7')
from collections import Counter
out={"lessons":{},"tr":{}}
for n in (19,20,21,22,23):
    m=__import__(f'l{n}'); out["lessons"][str(n)]=m.build(); out["tr"].update(m.TR)
hs=Counter(e.get('hint') for l in out['lessons'].values() for lv in l.values() for e in lv if e.get('hint'))
print([h for h,c in hs.items() if c>1])
json.dump(out,open('/Users/macbook/Desktop/Lisany-agentler/scratchpad/l45/out_unit7.json','w',encoding='utf-8'),ensure_ascii=False,indent=1)
