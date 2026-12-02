# -*- coding: utf-8 -*-
import sys, os, base64, re, html as H
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, 'parts'))
from kit import *
import page
open(os.path.join(HERE, 'index.html'), 'w', encoding='utf-8').write(page.render(HERE))
page.check(HERE)
import taps, json
order = [9, 10, 14, 8, 1, 2, 3, 4, 5, 6, 7, 11, 12, 13, 20]
rows = [dict(code=s['code'], title=s['title'], note=s['note'], tag=s['tag'], of=(code(s['st'][1]) if s['st'] else None), label=(s['st'][0] if s['st'] else None), part=(code(s['part']) if s['part'] else None),
             path=s['num'], proposal=s['tag'] not in ('iphone', 'hoje', 'não muda'), html=taps.DONE[k]) for k, s in SCREENS.items()]
read = lambda n: open(os.path.join(HERE, 'parts', n), encoding='utf-8').read()
json.dump(dict(css=read('base.css') + read('more.css'), sprite=sprite(), boards=rows, order=order,
               paths={str(n): dict(title=p['name'], chains=[[l, [code(k) for k in ks]] for l, ks in p['chains']]) for n, p in PATHS.items()}),
          open(os.path.join(HERE, 'player.json'), 'w', encoding='utf-8'), ensure_ascii=False)
