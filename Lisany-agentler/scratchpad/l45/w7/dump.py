import sys,json
sys.path.insert(0,'/Users/macbook/Desktop/Lisany-agentler/scratchpad/l45/w7')
for n in map(int,sys.argv[1:]):
    r=__import__(f'l{n}').build()
    for lv in ('level4','level5'):
        for e in r[lv]:
            k=e['kind']
            if k=='match': print(e['id'],'M',list(e['pairs'].items())); continue
            ans = e['orderAnswer'] if k=='order' else e['options'][e['answer']]
            print(e['id'],k,e.get('promptAr') or e.get('promptAz'),'|',ans,'|',e.get('tr',''),'|',e['hint'])
