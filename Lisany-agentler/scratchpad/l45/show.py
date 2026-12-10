import json,sys,random
u=sys.argv[1]; ids=set(sys.argv[2:])
d=json.load(open(f'out_{u}.json'))
allx=[e for g in d['lessons'].values() for lv in ('level4','level5') for e in g[lv]]
pick=[e for e in allx if e['id'] in ids]+random.Random(u).sample([e for e in allx if e['id'] not in ids],10)
for e in pick:
  print(e['id'],e['kind'],e.get('label',''),'|',e.get('promptAr') or e.get('promptAz') or e.get('pairs'),'|',e.get('options'),e.get('answer',e.get('orderAnswer')),'|',e.get('tr',''),'|',e.get('hint',''))
