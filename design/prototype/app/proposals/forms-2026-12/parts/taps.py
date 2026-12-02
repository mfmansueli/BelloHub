# -*- coding: utf-8 -*-
# The taps: every part the app would answer gets data-to (a board code, an app code, back, dismiss, tab:n) or data-toggle.
import re, json, os, html as H
from kit import *
TOK = re.compile(r'<(/?)([a-zA-Z0-9]+)((?:"[^"]*"|[^>"])*)>')
VOID = {'br', 'hr', 'img', 'use', 'path', 'circle', 'rect', 'meta', 'link', 'input'}
APP = re.compile(r'^[A-Z]{2}-\d\d$')
FIXED = re.compile(r'^(back|dismiss|tab:[0-4])$')
REPL = OrderedDict([('IN-01', 'a_home'), ('AD-10', 'a_visita'), ('AD-13', 'a_visita'), ('FC-01', 'f_topo'), ('FC-02', 'f_hist'), ('FC-03', 'f_sobre'), ('FC-14', 'docs'), ('FC-17', 'd_ant'), ('FC-19', 'd_menu'),
  ('RA-01', 'r_topo'), ('RA-02', 'r_fim'), ('RA-07', 'r_sobre'), ('RA-10', 'r_salvo'), ('MA-01', 'mais'), ('MA-02', 'mais'), ('MA-40', 'pers_info'), ('MA-41', 'pers_reg'), ('MA-42', 'novo_info'), ('MA-43', 'edit_campo'), ('MA-44', 'op'),
  ('FO-01', 'forms_vazio'), ('FO-02', 'lista'), ('FO-03', 'sem_pro'), ('FO-04', 'menu_mais'), ('FO-05', 'sem_perg'), ('FO-06', 'montar'), ('FO-07', 'pergunta'), ('FO-08', 'montar'), ('FO-09', 'faixas'), ('FO-10', 'teste_q'),
  ('FO-12', 'conferir'), ('FO-13', 'criado'), ('FO-14', 'l_comp'), ('FO-16', 'sem_net'), ('FO-17', 'toque'), ('FO-18', 'resposta'), ('FO-19', 'cmp'), ('FO-21', 'anotar'), ('FO-22', 'campo'), ('CL-01', 'clientes_todos'), ('FO-20', 'resposta')])
BAD, EDGES, DONE = [], {}, {}
def text(s): return re.sub(r'\s+', ' ', H.unescape(re.sub(r'<[^>]+>', '', re.sub(r'<svg.*?</svg>', '', s, flags=re.S)))).strip()
def kind(cl, parent, inner, at_):
    """None = not a tap; 'need' = must lead somewhere; 'auto' = changes in place when no target is written."""
    c = cl.split()
    if 'btn' in c: return None if 'off' in c else 'need'
    if 'tb' in c: return None if 'off' in c else 'need'
    if 'cb' in c: return 'need'
    if 'row' in c:
        if 'no' in c: return None
        return 'need' if ('add' in c or 'class="ch"' in inner or 'class="rad' in inner or re.search(r'class="chip[^"]*">(Usar|Restaurar)', inner)) else ('auto' if ('class="tg' in inner or 'orow' in c or (not re.search('class="(tile|av|rc|chip|ch)', inner) and '<span>' not in inner)) else 'may')
    if 'ck' in c or 'opt' in c or 'plan' in c or 'tg' in c or 'srch' in c or 'pts' in c or 'rgc' in c or ('fld' in c and 'dis' not in c): return 'auto'
    if parent and set(parent.split()) & {'seg', 'segv', 'stp', 'wk'}: return 'auto'
    if 'vc' in c or 'push' in c or 'news' in c or 'mi' in c or 'ab' in c or 'al' in c or 'na' in c or 'na1' in c or 'tr' in c or 'ab0' in c or 'hlk' in c or 'hls' in c: return 'need'
    if parent and 'addr' in parent.split() and at_ == 'b': return 'need'
    if parent and 'sec' in parent.split() and at_ == 'em': return 'need'
    if 'qa' in c: return 'may'
    return None
def find(key, label, icon):
    for m_ in (WIRE.get(key, {}), ANY):
        for a, b in m_.items():
            if (label and label.startswith(a)) or (not label and icon == a): return b
    return ''
def how_of(src, tgt):
    if tgt not in SCREENS: return 'push'
    h_ = SCREENS[tgt]['html']
    if 'class="menu"' in h_ or 'class="ask' in h_: return 'menu'
    if 'class="phn sh"' in h_: return 'replace' if SCREENS[src]['html'] and 'class="phn sh"' in SCREENS[src]['html'] else 'sheet'
    return 'push'
def board(key, html):
    s = SCREENS[key]
    if html.startswith('<img'):
        html = '<div class="phn imgb">' + html + ''.join(f'<a class="hs"{D(to)} style="left:{x}px;top:{y}px;width:{w_}px;height:{h_}px"></a>' for x, y, w_, h_, to in s['hs']) + '</div>'
    stack, els = [], []
    for mt in TOK.finditer(html):
        close, tag, attrs = mt.groups()
        if tag in VOID or attrs.rstrip().endswith('/'): continue
        if not close:
            cl = re.search(r'class="?([^">]*)"?', attrs); cl = cl.group(1) if cl else ''
            e = dict(tag=tag, cl=cl, s=mt.start(), e=mt.end(), attrs=attrs, par=stack[-1] if stack else None, fin=None)
            stack.append(e); els.append(e)
        else:
            while stack:
                e = stack.pop()
                if e['tag'] == tag: e['fin'] = mt.start(); break
    ins = []
    under = html.find('class="dim')   # what a menu or question covers does not answer
    for e in els:
        has = 'data-to=' in e['attrs'] or 'data-toggle' in e['attrs']
        e['tap'] = has
        if has or e['s'] < under - 6: continue
        inner = html[e['e']:e['fin'] or len(html)]
        k = kind(e['cl'], e['par']['cl'] if e['par'] else '', inner, e['tag'])
        if not k: continue
        p_, up = e['par'], False
        while p_:
            if p_.get('tap') and 'phn' not in p_['cl']: up = True
            p_ = p_['par']
        icm = re.search(r'#i-([a-z]+)', inner)
        own = find(key, text(inner), icm.group(1) if icm else '')
        if not own and up: continue
        if not own:
            if k == 'auto': own = 'one' if (e['cl'].split() and e['cl'].split()[0] == 'plan') or (e['par'] and set(e['par']['cl'].split()) & {'seg', 'segv', 'wk', 'nw'}) else 'toggle'
            elif k == 'may': continue
            else: BAD.append(f'{s["code"]} tap with no target: "{text(inner)[:36] or (icm and icm.group(1))}" ({e["cl"]})'); continue
        e['tap'] = True
        ins.append((e['e'] - 1, D(own)))
    for pos, a in sorted(ins, reverse=True): html = html[:pos] + a + html[pos:]
    cut = html.find('<div class="dim')
    if cut > 0: html = re.sub(r' data-(?:to|how|toggle)="[^"]*"', '', html[:cut]) + html[cut:]
    out = EDGES.setdefault(key, set())
    def fix(mt):
        t, how = mt.group(1), mt.group(3)
        if t.startswith('@'): t = t[1:]
        if FIXED.match(t): code_ = t; how = how or ('replace' if t.startswith('tab') else '')
        elif t in SCREENS: code_ = code(t); how = how or how_of(key, t)
        elif APP.match(t): code_ = t; how = how or 'push'
        else: BAD.append(f'{s["code"]} unknown target {t}'); code_ = t
        out.add(t)
        return f'data-to="{code_}"' + (f' data-how="{how}"' if how else '')
    html = re.sub(r'data-to="([^"]+)"( data-how="([^"]*)")?', fix, html)
    DONE[key] = html
    return html
def check(here):
    bad = list(dict.fromkeys(BAD))
    cat = None
    for p in (os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'catalog.json'),):
        if os.path.exists(p): cat = {x['code'] for a in json.load(open(p))['areas'] for s in a['screens'] for x in [s] + s.get('parts', [])}
    root = {'IN-01': 0, 'CL-01': 1, 'AG-01': 2, 'AL-01': 3, 'MA-01': 4}
    reach, todo = set(), list(dict.fromkeys(REPL.values()))
    st = {k for k, s in SCREENS.items() if s['st'] or s['num'] == 20}   # the iPhone's screens open from the app's own screens
    todo += st
    while todo:
        k = todo.pop()
        if k in reach: continue
        reach.add(k)
        for t in EDGES.get(k, ()):
            t = REPL.get(t, t)
            if t in SCREENS and t not in reach: todo.append(t)
    for k, s in SCREENS.items():
        if k not in reach: bad.append(f'no way in: {s["code"]} {s["title"]}')
        if not (EDGES.get(k, set()) - {k}): bad.append(f'no way out: {s["code"]} {s["title"]}')
        if s['st'] and s['st'][1] not in SCREENS: bad.append(f'state of nothing: {s["code"]}')
        for t in EDGES.get(k, ()):
            if cat and APP.match(t) and t not in cat and t not in SCREENS: bad.append(f'{s["code"]} app code not in the catalog: {t}')
    for a, b in REPL.items():
        if b not in SCREENS or (cat and a not in cat): bad.append(f'replaces: {a} {b}')
    json.dump(OrderedDict((a, code(b)) for a, b in REPL.items()), open(os.path.join(here, 'replaces.json'), 'w'), ensure_ascii=False, indent=1)
    json.dump([dict(code=s['code'], title=s['title'], caption=s['note'], tag=s['tag'], proposal=s['tag'] not in ('iphone', 'hoje', 'não muda'), state=(dict(of=code(s['st'][1]), label=s['st'][0]) if s['st'] else None), path=dict(code=s['num'], title=PATHS[s['num']]['title'])) for s in SCREENS.values()],
              open(os.path.join(here, 'boards.json'), 'w'), ensure_ascii=False, indent=1)
    n = sum(len(re.findall(r'data-to=', h_)) for h_ in DONE.values()); g = sum(len(re.findall(r'data-toggle', h_)) for h_ in DONE.values())
    print(n, 'taps that lead somewhere,', g, 'that change in place;', len(st), 'boards reached as a state')
    return bad
