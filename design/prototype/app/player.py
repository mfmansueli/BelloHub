#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Builds the clickable prototype (player): one phone that answers to taps, with every screen of the app and every
proposal of the canvases. Reads catalog.json, captures/, captures/hot.json, links.json and the proposals.

  player.py [--out <folder>]   writes <folder>/index.html (default: player/ beside this file) and prints what is missing
"""
import argparse
import base64
import html
import json
import os
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.dont_write_bytecode = True
import build  # noqa: E402
import live  # noqa: E402

PACK = 6     # pictures in one file: a published page may have 511 files, and the app has more screens than that
TABS = ['IN-01', 'CL-01', 'AG-01', 'AL-01', 'MA-01']
TAGS = {'proposta': 'proposta', 'nova': 'tela nova', 'same': 'não muda', 'hoje': 'hoje', 'não muda': 'não muda', 'iphone': 'tela do iPhone',
        'desenho': 'desenho, falta a foto'}


def load(path, default):
    return json.loads(build.read(path)) if os.path.exists(path) else default


def text_only(markup):
    return re.sub(r'\s+', ' ', html.unescape(re.sub(r'<[^>]+>', '', markup))).strip()


def ratio(path):
    out = subprocess.run(['sips', '-g', 'pixelWidth', '-g', 'pixelHeight', path], capture_output=True, text=True).stdout
    width, height = (int(n) for n in re.findall(r'pixel\w+: (\d+)', out))
    return round(height / width, 4)


def built_boards(drawn, became, screens):
    """What a proposal that is in the app still shows: the iPhone's own screens, and the drawing of a screen that has no
    picture yet, in its place. Returns the boards, their markup and {screen: its drawing}."""
    boards, templates, stands = {}, [], {}
    goes = {b['code']: b['of'] for b in drawn['boards'] if b['tag'] == 'hoje'}
    goes.update({b: code if isinstance(code, str) else 'back' for b, code in became.items()})
    for b in drawn['boards']:
        code = became.get(b['code'])
        if b['tag'] != 'iphone':
            if not isinstance(code, str) or b.get('part') or code in stands or screens[code]['path']:
                continue
            stands[code] = b['code']
        boards[b['code']] = dict(t=text_only(b['title']), n=text_only(b['note']), tag='iphone' if b['tag'] == 'iphone' else 'desenho')
        templates.append((b['code'], re.sub(r'data-to="([^"]+)"', lambda m: f'data-to="{goes.get(m.group(1)) or m.group(1)}"', b['html'])))
    return boards, templates, stands


def boards_of(catalog, screens):
    """Every drawn board with its taps, the app screens they replace, and the ready-made paths of the proposals."""
    boards, templates, replaces, css, sprite, groups, paths, pieces = {}, [], {}, '', '', [], [], {}
    for entry in catalog['proposals']:
        folder = os.path.join(HERE, *entry['source'].split('/'))
        drawn = load(os.path.join(folder, 'player.json'), None)
        if not drawn:
            continue
        css, sprite = drawn['css'], drawn['sprite']
        if entry['state'] == build.BUILT:
            of_app, markup, stands = built_boards(drawn, load(os.path.join(folder, 'became.json'), {}), screens)
            boards.update(of_app)
            templates += markup
            replaces.update(stands)
            groups.append(dict(title='Telas do iPhone', codes=[c for c, b in of_app.items() if b['tag'] == 'iphone']))
            continue
        replaces.update(load(os.path.join(folder, 'replaces.json'), {}))
        kept = [b for b in drawn['boards'] if b['tag'] != 'hoje']
        instead = {b['code']: b['of'] for b in drawn['boards'] if b['tag'] == 'hoje'}   # the real capture is in the app
        by_path = {}
        for b in kept:
            if b.get('part'):        # drawn apart in the canvas, the lower part of one screen here
                pieces[b['code']] = [b['part'], '@' + b['code'], text_only(b['title'])]
                continue
            boards[b['code']] = dict(t=text_only(b['title']), n=text_only(b['note']), tag=b['tag'])
            if b['of'] and b['of'] not in instead:
                boards[b['code']].update(of=b['of'], label=text_only(b['label'] or ''))
            markup = re.sub(r'data-to="([^"]+)"', lambda m: f'data-to="{instead.get(m.group(1)) or m.group(1)}"', b['html'])
            templates.append((b['code'], markup))
            by_path.setdefault(b['path'], []).append(b['code'])
        for number in drawn['order']:
            path = drawn['paths'][str(number)]
            if number in by_path:
                groups.append(dict(title=text_only(path['title']), codes=by_path[number]))
            for label, steps in path['chains']:
                steps = [c for c in steps if c in boards or c in pieces]
                if len(steps) > 1:
                    label = text_only(label)
                    title = text_only(path['title']) + (': ' + (label if label.split(' ')[0] in ('Sobre', 'Pro') else label[:1].lower() + label[1:]) if label else '')
                    paths.append(dict(title=title, steps=steps, new=True))
    return boards, templates, replaces, css, sprite, groups, paths, pieces


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--out', default=os.path.join(HERE, 'player'))
    out = parser.parse_args().out
    catalog, screens = build.load()
    hot = load(os.path.join(build.CAPTURES, 'hot.json'), {})
    links = load(os.path.join(HERE, 'links.json'), {})
    long = {c: row for c, row in load(build.LONG, {}).items() if c in screens and screens[c]['path']}
    parts_of = build.parts_of(catalog)
    boards, templates, replaces, css, sprite, groups, drawn_paths, pieces = boards_of(catalog, screens)
    parts_of = {**parts_of, **pieces}
    replaces = {a: b for a, b in replaces.items() if (a in screens or a in parts_of) and (b in boards or b in pieces)}

    data = dict(base='captures/', screens={}, boards=boards, replaces=replaces, hot={}, parent={}, how={}, groups=[],
                paths=drawn_paths, tabs=TABS, tagName=TAGS, pack={}, long={}, parts=parts_of)
    for code, row in long.items():               # what motion.js and player.js need of a long picture, in short names
        data['long'][code] = dict(f=row['file'], x=row['x'], w=row['w'], t=row['top'], b=row['bottom'], h=row['height'],
                                  at=row['at'], **{short: row[k] for k, short in (('tabs', 'tabs'), ('round', 'r'), ('low', 'low'), ('high', 'high')) if row.get(k)})
    for area in catalog['areas']:
        for listed in area['screens']:
            code, s = listed['code'], screens[listed['code']]
            row = dict(t=s['title'], c=s['caption'], f=s['file'] if s['path'] else None, o=s['opens'])
            if s['path']:
                row['r'] = ratio(s['path'])
            if s.get('of'):
                row['of'] = s['of']
            data['screens'][code] = row
            if s.get('how'):
                data['how'][code] = s['how']
            for target in s['opens']:
                data['parent'].setdefault(target, code)
            if s.get('of'):
                data['parent'].setdefault(code, s['of'])
        data['groups'].append(dict(title=area['title'], codes=[s['code'] for s in area['screens']]))
        data['paths'] += [dict(title=p['title'], steps=p['steps']) for p in area['paths']]
    waiting = any(entry['state'] != build.BUILT for entry in catalog['proposals'])
    data['waiting'] = waiting
    data['groups'] = [dict(title=g['title'], codes=g['codes'], new=waiting) for g in groups] + data['groups']
    for code in TABS:
        data['parent'].pop(code, None)

    inside = re.compile(r'data-to="([^"]+)"')
    for code, markup in templates:
        for target in inside.findall(markup):
            if target in boards:
                data['parent'].setdefault(target, code)
    for app, board in replaces.items():
        data['parent'][board] = data['parent'].get(app, '')
        if not data['parent'][board]:
            data['parent'].pop(board)

    live.add(catalog, data, templates, screens)

    bare, dead, silent = [], [], []
    for code, row in data['screens'].items():
        if not row['f']:
            continue
        if code not in hot:
            bare.append(code)
            continue
        found = links.get(code, [])
        els = []
        for e in hot[code]['els']:
            to = how = does = None
            for link in found:
                near = link.get('frame') and link.get('c') == e.get('c') and all(abs(a - b) < 3 for a, b in zip(link['frame'], (e['x'], e['y'], e['w'], e['h'])))
                if near or (not link.get('frame') and link.get('id') and link['id'] in (e.get('id'), e.get('label'))):
                    to, how, does = link.get('to'), link.get('how'), link.get('does')
                    break
            item = dict(x=e['x'], y=e['y'], w=e['w'], h=e['h'], label=e.get('label') or e.get('id') or '')
            for key, name in (('kind', 'k'), ('s', 's'), ('off', 'off'), ('c', 'c')):     # what motion.js needs to know of a part
                if e.get(key):
                    item[name] = e[key]
            if to:
                item['to'] = to
                if how:
                    item['how'] = how
            elif does:
                item['does'] = does
            else:
                silent.append(f'{code} {item["label"]}')
            els.append(item)
        for link in found:
            to = link.get('to') or 'back'
            if not (to in screens or to in parts_of or to in boards or to in ('back', 'dismiss') or re.match(r'tab:[0-4]$', to)):
                dead.append(f'{code} -> {to}')
        els.sort(key=lambda e: -e['w'] * e['h'])          # a small target over a big one stays on top
        data['hot'][code] = dict(size=hot[code]['size'], els=els, **({'more': 1} if hot[code].get('more') else {}))
    for code, markup in templates:
        for target in inside.findall(markup):
            if not (target in screens or target in parts_of or target in boards or target in ('back', 'dismiss') or re.match(r'tab:[0-4]$', target)):
                dead.append(f'{code} -> {target}')

    pictures = []
    for code, row in data['screens'].items():
        if row['f']:
            pictures += [row['f']] + ([long[code][k] for k in ('file', 'tabs') if long[code].get(k)] if code in long else [])
    for i, name in enumerate(pictures):
        data['pack'][name] = f'p{i // PACK:03d}.json'

    data['motion'] = load(os.path.join(HERE, 'motion.json'), {})
    parts = ''.join(f'<template id="b-{code}">{markup}</template>' for code, markup in templates)
    packed = json.dumps(data, ensure_ascii=False, separators=(',', ':')).replace('</', '<\\/')
    have = sum(1 for r in data['screens'].values() if r['f'])
    count = len(data['screens'])
    scroll = len(data['long'])
    switch = '''<div class="pl-seg" role="group" aria-label="O que mostrar"><button type="button" value="hoje" aria-pressed="false">App de hoje</button><button type="button" value="propostas" aria-pressed="true">Com propostas</button></div>
''' if waiting else ''
    own = sum(1 for b in boards.values() if b['tag'] == 'iphone')
    drawings = f'{len(boards)} telas desenhadas' if waiting else f'{own} telas do próprio iPhone, desenhadas'
    page = f'''<title>Bello Hub: protótipo</title>
<meta name="claude:viewport-fit-sides" content="cover">
<link rel="stylesheet" href="{build.FONTS}">
<style>
{css}
{build.read(HERE, 'player.css')}
{build.read(HERE, 'motion.css')}
</style>
{live.head()}{sprite}
{parts}
<div class="pl">
<nav class="pl-side" aria-label="Telas">
<h1>Bello Hub</h1>
<p class="pl-lede">O app inteiro para tocar. {have} de {count} telas com foto do app e {drawings}. Dados de exemplo.</p>
{switch}<form class="pl-field" role="search"><label class="pl-sr" for="pl-find">Buscar por código ou nome</label><input id="pl-find" type="search" autocomplete="off" placeholder="Código ou nome"></form>
<div class="pl-btns"><button class="pl-btn" type="button" id="pl-all-open">Ver todas as telas</button><button class="pl-btn pl-mob" type="button" id="pl-side-close">Fechar</button></div>
<div class="pl-lists" style="margin-top:14px"></div>
</nav>
<main class="pl-stage"><div class="pl-phone" role="region" aria-label="Telefone"><div class="pl-note" role="status"></div></div><div class="pl-under"></div></main>
<aside class="pl-info" aria-label="Sobre esta tela" aria-live="polite"></aside>
</div>
<div class="pl-all" hidden><header><b>Todas as telas</b><button class="pl-btn pri" type="button" id="pl-all-close">Fechar</button></header><div class="pl-groups"></div></div>
<script type="application/json" id="pl-data">{packed}</script>
{live.script()}<script>
{build.read(HERE, 'motion.js')}
</script>
<script>
{build.read(HERE, 'player.js')}
</script>
'''
    os.makedirs(out, exist_ok=True)
    with open(os.path.join(out, 'index.html'), 'w', encoding='utf-8') as f:
        f.write(page)
    target = os.path.join(out, 'captures')
    shutil.rmtree(target, ignore_errors=True)
    os.makedirs(target)
    size = 0
    for i in range(0, len(pictures), PACK):
        packed_pictures = {}
        for name in pictures[i:i + PACK]:
            with open(os.path.join(build.CAPTURES, name), 'rb') as f:
                raw = f.read()
            size += len(raw)
            packed_pictures[name] = base64.b64encode(raw).decode()
        with open(os.path.join(target, f'p{i // PACK:03d}.json'), 'w', encoding='utf-8') as f:
            json.dump(packed_pictures, f)
    print(f'{len(page.encode()) / 1048576:.1f} MB page, {size / 1048576:.1f} MB pictures, {have}/{count} screens, {scroll} scroll, {len(boards)} boards, '
          f'{sum(1 for h in data["hot"].values() for e in h["els"] if e.get("to"))} taps')
    if bare:
        print(f'{len(bare)} pictures with no taps: ' + ' '.join(bare))
    if silent:
        print(f'{len(silent)} parts that do not answer yet: ' + '; '.join(silent[:40]))
    missing = [t for t in TABS if t not in screens]
    if dead or missing:
        print('dead: ' + '; '.join(sorted(set(dead))[:60] + [f'tab {t}' for t in missing]))
        sys.exit(1)


main()
