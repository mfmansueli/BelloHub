#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Builds the standard prototype page (index.html) from catalog.json, captures/ and proposals/.

  build.py                     check the catalog, write index.html, print what has no capture
  build.py --import <folder>   first take the <CODE>.png pictures of a capture run into captures/
                               (an optional sources.json there says where each came from: {code: {date, source, note}})
  build.py --check             the checks only; nothing is written

Only Python 3 and macOS's sips are used.
"""
import base64
import html
import importlib
import json
import os
import re
import subprocess
import sys
import time
import hotspots
from collections import Counter, OrderedDict

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
CAPTURES = os.path.join(HERE, 'captures')
INFO = os.path.join(CAPTURES, 'info.json')
HOT = os.path.join(CAPTURES, 'hot.json')
WALK = os.path.join(CAPTURES, 'walk.json')
LINKS = os.path.join(HERE, 'links.json')
PAGE = os.path.join(HERE, 'index.html')
WIDTH = 780                     # 390 points at 2x
QUALITY = 45
MOST = 14 * 1024 * 1024         # past this the page keeps its pictures beside it, in captures/
STATES = {'esperando': 'esperando você', 'aprovado': 'aprovado', 'no app': 'no app'}
MONTHS = 'jan. fev. mar. abr. maio jun. jul. ago. set. out. nov. dez.'.split()
FONTS = ('https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,600'
         '&amp;family=DM+Sans:wght@400;500;600;700&amp;display=swap')


def esc(text):
    return html.escape(text, quote=True)


def read(*parts):
    with open(os.path.join(*parts), encoding='utf-8') as f:
        return f.read()


def day(iso):
    year, month, date = iso.split('-')
    return f'{int(date)} de {MONTHS[int(month) - 1]} de {year}'


def many(count, word, words):
    return f'{count} {word if count == 1 else words}'


# ---------- what the page is made of ----------

def load():
    catalog = json.loads(read(HERE, 'catalog.json'))
    screens = OrderedDict()
    for area in catalog['areas']:
        for screen in area['screens']:
            screen['area'] = area['code']
            screens.setdefault(screen['code'], screen)
    info = json.loads(read(INFO)) if os.path.exists(INFO) else {}
    for code, screen in screens.items():
        path = os.path.join(CAPTURES, screen['file'])
        screen['path'] = path if os.path.exists(path) and code in info else None
        screen['info'] = info.get(code)
    return catalog, screens


def proposals(catalog):
    """Every proposal drawing: {today's code: [drawing]} and, per set, its drawings in order."""
    beside, sets = {}, []
    for entry in catalog['proposals']:
        folder = os.path.join(HERE, *entry['source'].split('/'))
        drawn = canvas(folder)
        prefix = entry['prefix'] + '-'
        today = dict(entry['same'])
        rows = []
        for key, screen in drawn['screens'].items():
            code = screen['code']
            if screen['tag'] not in ('proposta', 'nova'):
                continue
            item = dict(id=prefix + code, code=code, title=screen['title'], tag=screen['tag'], note=screen['note'],
                        html=screen['html'], path=drawn['paths'][screen['num']]['title'],
                        targets=entry['muda'].get(code, []), state=entry['states'].get(code, entry['state']))
            rows.append(item)
            if item['state'] != 'no app':
                for target in item['targets'][:1]:
                    beside.setdefault(target, []).append(item)
        known = {row['code'] for row in rows}

        def relink(text):
            def swap(found):
                code = found.group(1)
                if code in known:
                    return f'href="#{prefix}{code}"'
                return f'href="#{today[code][0]}"' if code in today else 'href="#mudancas"'
            return re.sub(r'href="#t(\w+)"', swap, text)
        for row in rows:
            row['note'], row['html'] = relink(row['note']), relink(row['html'])
        sets.append(dict(entry=entry, rows=rows, sprite=drawn['sprite'], css=drawn['css'],
                         codes={s['code'] for s in drawn['screens'].values()}))
    return beside, sets


def canvas(folder):
    """A canvas' own drawings, run from its sources (kit.py registers the screens, p*.py draws them)."""
    names = ['words', 'kit'] + sorted(f[:-3] for f in os.listdir(folder) if re.match(r'p\d+\.py$', f))
    for name in names:
        sys.modules.pop(name, None)
    written, sys.dont_write_bytecode = sys.dont_write_bytecode, True
    sys.path.insert(0, folder)
    try:
        for name in names:
            importlib.import_module(name)
        kit = sys.modules['kit']
        return dict(screens=kit.SCREENS, paths=kit.PATHS, sprite=kit.sprite(),
                    css=read(folder, 'base.css') + read(folder, 'more.css'))
    finally:
        sys.path.remove(folder)
        sys.dont_write_bytecode = written


# ---------- captures ----------

def convert(source, target):
    subprocess.run(['sips', '-s', 'format', 'jpeg', '-s', 'formatOptions', str(QUALITY), '--resampleWidth', str(WIDTH),
                    source, '--out', target], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def take(folder, screens):
    os.makedirs(CAPTURES, exist_ok=True)
    info = json.loads(read(INFO)) if os.path.exists(INFO) else {}
    listed = os.path.join(folder, 'sources.json')
    sources = json.loads(read(listed)) if os.path.exists(listed) else {}
    taken, unknown = 0, []
    for name in sorted(os.listdir(folder)):
        code, kind = os.path.splitext(name)
        if kind.lower() not in ('.png', '.jpg', '.jpeg'):
            continue
        if code not in screens:
            unknown.append(name)
            continue
        source = os.path.join(folder, name)
        convert(source, os.path.join(CAPTURES, screens[code]['file']))
        came = screens[code]['from']
        info[code] = sources.get(code) or {
            'date': time.strftime('%Y-%m-%d', time.localtime(os.path.getmtime(source))),
            'source': came.get('test') or came.get('spec') or 'capture'}
        taken += 1
    take_hotspots(folder, screens)
    with open(INFO, 'w', encoding='utf-8') as f:
        rows = ',\n'.join(f'  {json.dumps(code)}: {json.dumps(info[code], ensure_ascii=False)}' for code in sorted(info))
        f.write('{\n' + rows + '\n}\n')
    print(f'{taken} pictures taken from {folder}')
    if unknown:
        print('not in the catalog: ' + ' '.join(unknown))


def read_json(path, empty):
    return json.loads(read(path)) if os.path.exists(path) else empty


def write_rows(path, rows, ends):
    with open(path, 'w', encoding='utf-8') as f:
        f.write(ends[0] + '\n' + ',\n'.join(rows) + '\n' + ends[1] + '\n')


def short(value):
    return json.dumps(value, ensure_ascii=False, separators=(',', ':'))


def take_hotspots(folder, screens):
    """<CODE>.tree.json (the app's walk) or <CODE>.json (the web pages) into hot.json; links-*.json into walk.json."""
    hot, walk = read_json(HOT, {}), read_json(WALK, [])
    for name in sorted(os.listdir(folder)):
        code = name.split('.')[0]
        if name.startswith('links-') and name.endswith('.json'):
            fresh = read_json(os.path.join(folder, name), [])
            redone = {link['to'] for link in fresh}
            walk = [link for link in walk if link['to'] not in redone] + fresh
        elif code in screens and name.endswith('.tree.json'):
            hot[code] = hotspots.elements(read_json(os.path.join(folder, name), []))
        elif code in screens and name == code + '.json':
            hot[code] = read_json(os.path.join(folder, name), {})
    write_rows(HOT, [f'{json.dumps(c)}:{short(hot[c])}' for c in sorted(hot) if c in screens], '{}')
    write_rows(WALK, [short(link) for link in sorted(walk, key=lambda l: (l['to'], l['id']))], '[]')


def make_links(catalog, screens):
    hot, walk = read_json(HOT, {}), read_json(WALK, [])
    hot = {c: h for c, h in hot.items() if screens.get(c, {}).get('path')}
    made = hotspots.links(screens, hot, walk, catalog.get('links'))
    write_rows(LINKS, [f'{json.dumps(c)}:{short(made[c])}' for c in made], '{}')
    return hot, made


# ---------- checks ----------

def check(catalog, screens, sets):
    wrong = []
    listed = [s['code'] for area in catalog['areas'] for s in area['screens']]
    wrong += [f'{code} is listed twice' for code, n in Counter(listed).items() if n > 1]
    reached = {code for code, s in screens.items() if s.get('entry')}
    for area in catalog['areas']:
        for screen in area['screens']:
            code = screen['code']
            if not re.match(area['code'] + r'-\d{2,3}):
                wrong.append(f'{code} is in area {area["code"]}')
            for target in screen['opens']:
                if target not in screens:
                    wrong.append(f'{code} opens {target}, which does not exist')
                reached.add(target)
            if screen['state'] == 'variation':
                if screen.get('of') not in screens:
                    wrong.append(f'{code} varies {screen.get("of")}, which does not exist')
                reached.add(code)
        for path in area['paths']:
            wrong += [f'path "{path["title"]}" goes to {code}, which does not exist'
                      for code in path['steps'] if code not in screens]
    for code, screen in screens.items():
        near = [screen[k] for k in ('below', 'above') if screen.get(k)] + list((screen.get('links') or {}).values())
        wrong += [f'{code} links to {t}, which does not exist' for t in near
                  if isinstance(t, str) and t not in screens and not re.match(r'(back|dismiss|tab:[0-4]|SY-\d\d)$', t)]
    wrong += [f'no screen opens {code}' for code in screens if code not in reached]
    for group in sets:
        entry = group['entry']
        for name in ('muda', 'same'):
            for code, targets in entry[name].items():
                if code not in group['codes']:
                    wrong.append(f'{entry["id"]}: {code} is not a screen of the canvas')
                wrong += [f'{entry["id"]}: {code} points at {t}, which does not exist' for t in targets if t not in screens]
        wrong += [f'{entry["id"]}: {row["code"]} changes no screen of today' for row in group['rows'] if not row['targets']]
        wrong += [f'{entry["id"]}: {c} has an unknown state' for c, s in entry['states'].items() if s not in STATES]
    taken = set()
    tests = os.path.join(REPO, 'BelloHubUITests')
    for name in os.listdir(tests):
        if name.startswith('PrototypeShotsUITests'):
            taken |= set(re.findall(r'"([A-Z]{2}-\d{2,3})"', read(tests, name)))
    spec = read(HERE, 'web', 'prototype.spec.mts')
    taken |= set(re.findall(r"'(WB-\d{2,3})'", spec))
    for code, screen in screens.items():
        if 'pending' not in screen['from'] and code not in taken:
            wrong.append(f'{code} says a test captures it, and none does')
        if 'pending' in screen['from'] and code in taken:
            wrong.append(f'{code} says it has no capture, and a test takes it')
    wrong += [f'a test captures {code}, which is not in the catalog' for code in sorted(taken) if code not in screens]
    if os.path.isdir(CAPTURES):
        files = {s['file'] for s in screens.values()}
        wrong += [f'captures/{f} belongs to no screen' for f in os.listdir(CAPTURES) if f.endswith('.jpg') and f not in files]
    return wrong


def dead_links(document):
    ids = set(re.findall(r'\sid="([^"]+)"', document))
    return sorted({h for h in re.findall(r'href="#([^"]+)"', document) if h not in ids})


# ---------- the page ----------

def link(code, screens):
    return f'<a href="#{code}" title="{esc(screens[code]["title"])}">{code}</a>'


def today_board(screen, screens, src, beside):
    code = screen['code']
    if screen['path']:
        alt = esc(f'Captura de {code}, {screen["title"]}')
        inner = (f'<button class="px-shot" type="button" aria-label="Ampliar {code}">'
                 f'<img loading="lazy" decoding="async" alt="{alt}" src="{src(screen)}"></button>')
        tag = '<span class="tag warn">hoje</span>'
        meta = f'Captura de {day(screen["info"]["date"])}'
        if screen['info'].get('note'):
            meta += ', ' + screen['info']['note']
        if tall(screen['path']):
            meta += '. Tela comprida: toque para ver inteira'
    else:
        inner = f'<div class="px-none"><b>{code}</b><span>captura pendente</span></div>'
        tag, meta = '<span class="tag same">pendente</span>', 'Esta tela já existe. Falta a captura'
    kind = f'Variação de {link(screen["of"], screens)}. ' if screen['state'] == 'variation' else ''
    go = ''
    if screen['opens']:
        go = '<p class="px-go">Daqui vai para ' + ' '.join(link(c, screens) for c in screen['opens']) + '</p>'
    changed = beside.get(code)
    if changed:
        go += '<p class="px-go">Propostas ' + ' '.join(f'<a href="#{p["id"]}">{p["id"]}</a>' for p in changed) + '</p>'
    return (f'<figure class="board" id="{code}" data-code="{code}" data-changes="{1 if changed else 0}" '
            f'data-find="{esc(code + " " + screen["title"] + " " + screen["caption"])}">'
            f'<figcaption><span class="code">{code}</span><span class="bt">{esc(screen["title"])}</span>{tag}</figcaption>'
            f'<div class="frame">{inner}</div><p class="note">{esc(screen["caption"])}</p>'
            f'<p class="px-meta">{kind}{meta}.</p>{go}</figure>')


def proposal_board(item, target, screens):
    tag = '<span class="tag">nova</span>' if item['tag'] == 'nova' else '<span class="tag">proposta</span>'
    verb = 'Tela nova, perto da' if item['tag'] == 'nova' else 'Muda a'
    return (f'<figure class="board px-prop" id="{item["id"]}" data-code="{item["code"]}" '
            f'data-find="{esc(item["id"] + " " + item["title"] + " " + target["code"])}">'
            f'<figcaption><span class="code">{item["id"]}</span><span class="bt">{item["title"]}</span>{tag}</figcaption>'
            f'<div class="frame">{item["html"]}</div><p class="note">{item["note"]}</p>'
            f'<p class="px-meta">{verb} {link(target["code"], screens)}. {STATES[item["state"]].capitalize()}.</p></figure>')


def tall(path):
    out = subprocess.run(['sips', '-g', 'pixelWidth', '-g', 'pixelHeight', path], capture_output=True, text=True).stdout
    width, height = (int(n) for n in re.findall(r'pixel\w+: (\d+)', out))
    return height / width > 2.4


def area_section(area, screens, src, beside):
    have = sum(1 for s in area['screens'] if screens[s['code']]['path'])
    paths = ''
    for path in area['paths']:
        steps = ''.join(f'<li><a class="ms same" href="#{c}"><b>{c}</b>{esc(screens[c]["title"])}</a></li>' for c in path['steps'])
        paths += f'<div><p>{esc(path["title"])}</p><ol class="mch">{steps}</ol></div>'
    boards = ''
    for listed in area['screens']:
        screen = screens[listed['code']]
        board = today_board(screen, screens, src, beside)
        drawn = beside.get(screen['code'])
        if drawn:
            rest = ''.join(proposal_board(item, screen, screens) for item in drawn)
            board = (f'<section class="px-set"><h3>{screen["code"]}: hoje e {many(len(drawn), "proposta", "propostas")}</h3>'
                     f'<div class="px-boards">{board}{rest}</div></section>')
        boards += board
    return (f'<section class="px-area" id="area-{area["code"]}"><h2>{esc(area["title"])}</h2>'
            f'<p class="sub">{esc(area["intro"])} Os códigos começam com {area["code"]}. '
            f'{many(len(area["screens"]), "tela", "telas")}, {have} com captura.</p>'
            f'<div class="mrow px-map" data-quiet="hoje">{paths}</div><div class="px-boards">{boards}</div></section>')


def changes(sets):
    out = ''
    for group in sets:
        entry = group['entry']
        counts = Counter(row['state'] for row in group['rows'])
        total = ', '.join(f'{n} {STATES[state]}' for state, n in counts.items())
        out += (f'<h3 style="margin:26px 0 4px;font-size:21px">{esc(entry["title"])}</h3>'
                f'<p class="sub" style="margin:0">De {day(entry["date"])}. {many(len(group["rows"]), "mudança", "mudanças")}: {total}.</p>')
        rows, part = '', None
        for row in group['rows']:
            if row['path'] != part:
                part = row['path']
                rows += f'<tr class="px-part"><th colspan="4" scope="colgroup">{esc(part)}</th></tr>'
            code = row['id'] if row['state'] == 'no app' else f'<a class="cr" href="#{row["id"]}">{row["id"]}</a>'
            targets = ' '.join(f'<a class="cr" href="#{t}">{t}</a>' for t in row['targets'])
            near = 'Perto de' if row['tag'] == 'nova' else 'Muda'
            rows += (f'<tr><td data-l="Código">{code}</td><td data-l="O que muda"><b>{row["title"]}.</b> {row["note"]}</td>'
                     f'<td data-l="Tela de hoje">{near} {targets}</td>'
                     f'<td data-l="Estado"><span class="px-state">{STATES[row["state"]]}</span></td></tr>')
        out += ('<div class="tw"><table><thead><tr><th>Código</th><th>O que muda</th><th>Tela de hoje</th><th>Estado</th></tr></thead>'
                f'<tbody>{rows}</tbody></table></div>')
    return out


def render(catalog, screens, beside, sets, src):
    dates = sorted(s['info']['date'] for s in screens.values() if s['path'])
    have = len(dates)
    when = 'Ainda sem capturas.'
    if dates:
        when = f'Capturas de {day(dates[-1])}.' if dates[0] == dates[-1] else f'Capturas de {day(dates[0])} a {day(dates[-1])}.'
    drawn = sum(len(items) for items in beside.values())
    waiting = sum(1 for g in sets for r in g['rows'] if r['state'] == 'esperando')
    css = ''.join(OrderedDict((g['css'], 1) for g in sets)) + read(HERE, 'page.css')
    sprite = ''.join(OrderedDict((g['sprite'], 1) for g in sets))
    index = ''
    options = ''
    for area in catalog['areas']:
        got = sum(1 for s in area['screens'] if screens[s['code']]['path'])
        index += (f'<li><a href="#area-{area["code"]}"><b>{esc(area["title"])}</b>{area["code"]}: '
                  f'{many(len(area["screens"]), "tela", "telas")}, {got} com captura</a></li>')
        options += f'<option value="area-{area["code"]}">{esc(area["title"])}</option>'
    index += f'<li><a href="#mudancas"><b>Mudanças</b>{many(waiting, "espera", "esperam")} você</a></li>'
    options += '<option value="mudancas">Mudanças</option>'
    sections = ''.join(area_section(a, screens, src, beside) for a in catalog['areas'])
    title = esc(catalog['title'])
    return f'''<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="referrer" content="no-referrer">
<title>{title}</title>
<link rel="stylesheet" href="{FONTS}">
<style>
{css}
</style>
</head>
<body>
{sprite}
<header class="wrap px-top">
<h1>{title}</h1>
<p class="lede">Todas as telas do app e das páginas do cliente, num lugar só. {when} Dados de exemplo.</p>
<ul class="px-steps"><li><b>{len(screens)}</b> telas, <b>{have}</b> com captura e <b>{len(screens) - have}</b> pendentes.</li>
<li><b>{drawn}</b> propostas desenhadas.</li>
<li>Para pedir uma mudança, diga o código: <span class="px-nb">"muda a CL-12"</span>.</li></ul>
</header>
<div class="px-bar"><form class="wrap" role="search">
<label class="px-field"><svg class="ic" width="20" height="20" stroke-width="2" viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="6"/><path d="M16 16l4 4"/></svg><span class="px-sr">Buscar por código ou nome</span><input id="busca" type="search" autocomplete="off" placeholder="Código ou nome"></label>
<select class="px-select" id="area" aria-label="Ir para a área"><option value="">Áreas</option>{options}</select>
<div class="px-seg" role="group" aria-label="O que mostrar"><button type="button" value="hoje" aria-pressed="false">Hoje</button><button type="button" value="propostas" aria-pressed="false">Propostas</button><button type="button" value="tudo" aria-pressed="true">Tudo</button></div>
<p class="px-found" role="status"></p>
</form></div>
<main class="wrap" style="padding-top:0">
<ul class="px-index" data-quiet="hoje">{index}</ul>
<p class="px-empty" hidden>Nenhuma tela com esse nome ou código.</p>
{sections}
<section class="px-changes" id="mudancas" data-quiet="propostas" style="padding-top:56px"><h2>Mudanças</h2>
<p class="sub">Tudo o que está proposto. Quando entra no app, a captura nova toma o lugar do desenho.</p>
{changes(sets)}</section>
</main>
<dialog class="px-full" aria-label="Captura inteira"><header><b></b><button type="button">Fechar</button></header><div tabindex="0"><img alt="" src="data:,"></div></dialog>
<script>
{read(HERE, 'page.js')}
</script>
</body>
</html>
'''


def build(catalog, screens, beside, sets):
    def beside_page(screen):
        return f'captures/{screen["file"]}'

    def inside(screen):
        with open(screen['path'], 'rb') as f:
            return 'data:image/jpeg;base64,' + base64.b64encode(f.read()).decode()
    size = sum(os.path.getsize(s['path']) for s in screens.values() if s['path']) * 4 // 3
    embedded = size < MOST - 1024 * 1024
    document = render(catalog, screens, beside, sets, inside if embedded else beside_page)
    with open(PAGE, 'w', encoding='utf-8') as f:
        f.write(document)
    where = 'pictures inside' if embedded else 'pictures in captures/, beside the page'
    print(f'{os.path.relpath(PAGE, REPO)}: {len(document.encode()) / 1048576:.1f} MB, {where}')
    return dead_links(document)


def report(catalog, screens):
    for area in catalog['areas']:
        missing = [s['code'] for s in area['screens'] if not screens[s['code']]['path']]
        total = len(area['screens'])
        print(f'{area["code"]} {total - len(missing)}/{total}' + (f'  pending: {" ".join(missing)}' if missing else ''))
    have = sum(1 for s in screens.values() if s['path'])
    print(f'{len(screens)} screens, {have} captured, {len(screens) - have} pending')


def main(args):
    catalog, screens = load()
    if args[:1] == ['--import'] and len(args) == 2:
        take(args[1], screens)
        catalog, screens = load()
    elif args not in ([], ['--check']):
        sys.exit(__doc__)
    beside, sets = proposals(catalog)
    wrong = check(catalog, screens, sets)
    hot, made = read_json(HOT, {}), read_json(LINKS, {})
    if args != ['--check']:
        hot, made = make_links(catalog, screens)
    neither = hotspots.unanswered({c: h for c, h in hot.items() if screens.get(c, {}).get('path')}, made)
    wrong += [f'{code}: "{el["id"] or el["label"]}" goes nowhere and says nothing' for code, el in neither]
    if args != ['--check']:
        wrong += [f'dead link #{h}' for h in build(catalog, screens, beside, sets)]
        report(catalog, screens)
        hotspots.coverage(screens, hot, made)
    for line in wrong:
        print('error: ' + line, file=sys.stderr)
    sys.exit(1 if wrong else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
, code):
                wrong.append(f'{code} is in area {area["code"]}')
            for target in screen['opens']:
                if target not in screens:
                    wrong.append(f'{code} opens {target}, which does not exist')
                reached.add(target)
            if screen['state'] == 'variation':
                if screen.get('of') not in screens:
                    wrong.append(f'{code} varies {screen.get("of")}, which does not exist')
                reached.add(code)
        for path in area['paths']:
            wrong += [f'path "{path["title"]}" goes to {code}, which does not exist'
                      for code in path['steps'] if code not in screens]
    for code, screen in screens.items():
        near = [screen[k] for k in ('below', 'above') if screen.get(k)] + list((screen.get('links') or {}).values())
        wrong += [f'{code} links to {t}, which does not exist' for t in near
                  if isinstance(t, str) and t not in screens and not re.match(r'(back|dismiss|tab:[0-4]|SY-\d\d)$', t)]
    wrong += [f'no screen opens {code}' for code in screens if code not in reached]
    for group in sets:
        entry = group['entry']
        for name in ('muda', 'same'):
            for code, targets in entry[name].items():
                if code not in group['codes']:
                    wrong.append(f'{entry["id"]}: {code} is not a screen of the canvas')
                wrong += [f'{entry["id"]}: {code} points at {t}, which does not exist' for t in targets if t not in screens]
        wrong += [f'{entry["id"]}: {row["code"]} changes no screen of today' for row in group['rows'] if not row['targets']]
        wrong += [f'{entry["id"]}: {c} has an unknown state' for c, s in entry['states'].items() if s not in STATES]
    taken = set()
    tests = os.path.join(REPO, 'BelloHubUITests')
    for name in os.listdir(tests):
        if name.startswith('PrototypeShotsUITests'):
            taken |= set(re.findall(r'"([A-Z]{2}-\d\d)"', read(tests, name)))
    spec = read(HERE, 'web', 'prototype.spec.mts')
    taken |= set(re.findall(r"'(WB-\d\d)'", spec))
    for code, screen in screens.items():
        if 'pending' not in screen['from'] and code not in taken:
            wrong.append(f'{code} says a test captures it, and none does')
        if 'pending' in screen['from'] and code in taken:
            wrong.append(f'{code} says it has no capture, and a test takes it')
    wrong += [f'a test captures {code}, which is not in the catalog' for code in sorted(taken) if code not in screens]
    if os.path.isdir(CAPTURES):
        files = {s['file'] for s in screens.values()}
        wrong += [f'captures/{f} belongs to no screen' for f in os.listdir(CAPTURES) if f.endswith('.jpg') and f not in files]
    return wrong


def dead_links(document):
    ids = set(re.findall(r'\sid="([^"]+)"', document))
    return sorted({h for h in re.findall(r'href="#([^"]+)"', document) if h not in ids})


# ---------- the page ----------

def link(code, screens):
    return f'<a href="#{code}" title="{esc(screens[code]["title"])}">{code}</a>'


def today_board(screen, screens, src, beside):
    code = screen['code']
    if screen['path']:
        alt = esc(f'Captura de {code}, {screen["title"]}')
        inner = (f'<button class="px-shot" type="button" aria-label="Ampliar {code}">'
                 f'<img loading="lazy" decoding="async" alt="{alt}" src="{src(screen)}"></button>')
        tag = '<span class="tag warn">hoje</span>'
        meta = f'Captura de {day(screen["info"]["date"])}'
        if screen['info'].get('note'):
            meta += ', ' + screen['info']['note']
        if tall(screen['path']):
            meta += '. Tela comprida: toque para ver inteira'
    else:
        inner = f'<div class="px-none"><b>{code}</b><span>captura pendente</span></div>'
        tag, meta = '<span class="tag same">pendente</span>', 'Esta tela já existe. Falta a captura'
    kind = f'Variação de {link(screen["of"], screens)}. ' if screen['state'] == 'variation' else ''
    go = ''
    if screen['opens']:
        go = '<p class="px-go">Daqui vai para ' + ' '.join(link(c, screens) for c in screen['opens']) + '</p>'
    changed = beside.get(code)
    if changed:
        go += '<p class="px-go">Propostas ' + ' '.join(f'<a href="#{p["id"]}">{p["id"]}</a>' for p in changed) + '</p>'
    return (f'<figure class="board" id="{code}" data-code="{code}" data-changes="{1 if changed else 0}" '
            f'data-find="{esc(code + " " + screen["title"] + " " + screen["caption"])}">'
            f'<figcaption><span class="code">{code}</span><span class="bt">{esc(screen["title"])}</span>{tag}</figcaption>'
            f'<div class="frame">{inner}</div><p class="note">{esc(screen["caption"])}</p>'
            f'<p class="px-meta">{kind}{meta}.</p>{go}</figure>')


def proposal_board(item, target, screens):
    tag = '<span class="tag">nova</span>' if item['tag'] == 'nova' else '<span class="tag">proposta</span>'
    verb = 'Tela nova, perto da' if item['tag'] == 'nova' else 'Muda a'
    return (f'<figure class="board px-prop" id="{item["id"]}" data-code="{item["code"]}" '
            f'data-find="{esc(item["id"] + " " + item["title"] + " " + target["code"])}">'
            f'<figcaption><span class="code">{item["id"]}</span><span class="bt">{item["title"]}</span>{tag}</figcaption>'
            f'<div class="frame">{item["html"]}</div><p class="note">{item["note"]}</p>'
            f'<p class="px-meta">{verb} {link(target["code"], screens)}. {STATES[item["state"]].capitalize()}.</p></figure>')


def tall(path):
    out = subprocess.run(['sips', '-g', 'pixelWidth', '-g', 'pixelHeight', path], capture_output=True, text=True).stdout
    width, height = (int(n) for n in re.findall(r'pixel\w+: (\d+)', out))
    return height / width > 2.4


def area_section(area, screens, src, beside):
    have = sum(1 for s in area['screens'] if screens[s['code']]['path'])
    paths = ''
    for path in area['paths']:
        steps = ''.join(f'<li><a class="ms same" href="#{c}"><b>{c}</b>{esc(screens[c]["title"])}</a></li>' for c in path['steps'])
        paths += f'<div><p>{esc(path["title"])}</p><ol class="mch">{steps}</ol></div>'
    boards = ''
    for listed in area['screens']:
        screen = screens[listed['code']]
        board = today_board(screen, screens, src, beside)
        drawn = beside.get(screen['code'])
        if drawn:
            rest = ''.join(proposal_board(item, screen, screens) for item in drawn)
            board = (f'<section class="px-set"><h3>{screen["code"]}: hoje e {many(len(drawn), "proposta", "propostas")}</h3>'
                     f'<div class="px-boards">{board}{rest}</div></section>')
        boards += board
    return (f'<section class="px-area" id="area-{area["code"]}"><h2>{esc(area["title"])}</h2>'
            f'<p class="sub">{esc(area["intro"])} Os códigos começam com {area["code"]}. '
            f'{many(len(area["screens"]), "tela", "telas")}, {have} com captura.</p>'
            f'<div class="mrow px-map" data-quiet="hoje">{paths}</div><div class="px-boards">{boards}</div></section>')


def changes(sets):
    out = ''
    for group in sets:
        entry = group['entry']
        counts = Counter(row['state'] for row in group['rows'])
        total = ', '.join(f'{n} {STATES[state]}' for state, n in counts.items())
        out += (f'<h3 style="margin:26px 0 4px;font-size:21px">{esc(entry["title"])}</h3>'
                f'<p class="sub" style="margin:0">De {day(entry["date"])}. {many(len(group["rows"]), "mudança", "mudanças")}: {total}.</p>')
        rows, part = '', None
        for row in group['rows']:
            if row['path'] != part:
                part = row['path']
                rows += f'<tr class="px-part"><th colspan="4" scope="colgroup">{esc(part)}</th></tr>'
            code = row['id'] if row['state'] == 'no app' else f'<a class="cr" href="#{row["id"]}">{row["id"]}</a>'
            targets = ' '.join(f'<a class="cr" href="#{t}">{t}</a>' for t in row['targets'])
            near = 'Perto de' if row['tag'] == 'nova' else 'Muda'
            rows += (f'<tr><td data-l="Código">{code}</td><td data-l="O que muda"><b>{row["title"]}.</b> {row["note"]}</td>'
                     f'<td data-l="Tela de hoje">{near} {targets}</td>'
                     f'<td data-l="Estado"><span class="px-state">{STATES[row["state"]]}</span></td></tr>')
        out += ('<div class="tw"><table><thead><tr><th>Código</th><th>O que muda</th><th>Tela de hoje</th><th>Estado</th></tr></thead>'
                f'<tbody>{rows}</tbody></table></div>')
    return out


def render(catalog, screens, beside, sets, src):
    dates = sorted(s['info']['date'] for s in screens.values() if s['path'])
    have = len(dates)
    when = 'Ainda sem capturas.'
    if dates:
        when = f'Capturas de {day(dates[-1])}.' if dates[0] == dates[-1] else f'Capturas de {day(dates[0])} a {day(dates[-1])}.'
    drawn = sum(len(items) for items in beside.values())
    waiting = sum(1 for g in sets for r in g['rows'] if r['state'] == 'esperando')
    css = ''.join(OrderedDict((g['css'], 1) for g in sets)) + read(HERE, 'page.css')
    sprite = ''.join(OrderedDict((g['sprite'], 1) for g in sets))
    index = ''
    options = ''
    for area in catalog['areas']:
        got = sum(1 for s in area['screens'] if screens[s['code']]['path'])
        index += (f'<li><a href="#area-{area["code"]}"><b>{esc(area["title"])}</b>{area["code"]}: '
                  f'{many(len(area["screens"]), "tela", "telas")}, {got} com captura</a></li>')
        options += f'<option value="area-{area["code"]}">{esc(area["title"])}</option>'
    index += f'<li><a href="#mudancas"><b>Mudanças</b>{many(waiting, "espera", "esperam")} você</a></li>'
    options += '<option value="mudancas">Mudanças</option>'
    sections = ''.join(area_section(a, screens, src, beside) for a in catalog['areas'])
    title = esc(catalog['title'])
    return f'''<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="referrer" content="no-referrer">
<title>{title}</title>
<link rel="stylesheet" href="{FONTS}">
<style>
{css}
</style>
</head>
<body>
{sprite}
<header class="wrap px-top">
<h1>{title}</h1>
<p class="lede">Todas as telas do app e das páginas do cliente, num lugar só. {when} Dados de exemplo.</p>
<ul class="px-steps"><li><b>{len(screens)}</b> telas, <b>{have}</b> com captura e <b>{len(screens) - have}</b> pendentes.</li>
<li><b>{drawn}</b> propostas desenhadas.</li>
<li>Para pedir uma mudança, diga o código: <span class="px-nb">"muda a CL-12"</span>.</li></ul>
</header>
<div class="px-bar"><form class="wrap" role="search">
<label class="px-field"><svg class="ic" width="20" height="20" stroke-width="2" viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="6"/><path d="M16 16l4 4"/></svg><span class="px-sr">Buscar por código ou nome</span><input id="busca" type="search" autocomplete="off" placeholder="Código ou nome"></label>
<select class="px-select" id="area" aria-label="Ir para a área"><option value="">Áreas</option>{options}</select>
<div class="px-seg" role="group" aria-label="O que mostrar"><button type="button" value="hoje" aria-pressed="false">Hoje</button><button type="button" value="propostas" aria-pressed="false">Propostas</button><button type="button" value="tudo" aria-pressed="true">Tudo</button></div>
<p class="px-found" role="status"></p>
</form></div>
<main class="wrap" style="padding-top:0">
<ul class="px-index" data-quiet="hoje">{index}</ul>
<p class="px-empty" hidden>Nenhuma tela com esse nome ou código.</p>
{sections}
<section class="px-changes" id="mudancas" data-quiet="propostas" style="padding-top:56px"><h2>Mudanças</h2>
<p class="sub">Tudo o que está proposto. Quando entra no app, a captura nova toma o lugar do desenho.</p>
{changes(sets)}</section>
</main>
<dialog class="px-full" aria-label="Captura inteira"><header><b></b><button type="button">Fechar</button></header><div tabindex="0"><img alt="" src="data:,"></div></dialog>
<script>
{read(HERE, 'page.js')}
</script>
</body>
</html>
'''


def build(catalog, screens, beside, sets):
    def beside_page(screen):
        return f'captures/{screen["file"]}'

    def inside(screen):
        with open(screen['path'], 'rb') as f:
            return 'data:image/jpeg;base64,' + base64.b64encode(f.read()).decode()
    size = sum(os.path.getsize(s['path']) for s in screens.values() if s['path']) * 4 // 3
    embedded = size < MOST - 1024 * 1024
    document = render(catalog, screens, beside, sets, inside if embedded else beside_page)
    with open(PAGE, 'w', encoding='utf-8') as f:
        f.write(document)
    where = 'pictures inside' if embedded else 'pictures in captures/, beside the page'
    print(f'{os.path.relpath(PAGE, REPO)}: {len(document.encode()) / 1048576:.1f} MB, {where}')
    return dead_links(document)


def report(catalog, screens):
    for area in catalog['areas']:
        missing = [s['code'] for s in area['screens'] if not screens[s['code']]['path']]
        total = len(area['screens'])
        print(f'{area["code"]} {total - len(missing)}/{total}' + (f'  pending: {" ".join(missing)}' if missing else ''))
    have = sum(1 for s in screens.values() if s['path'])
    print(f'{len(screens)} screens, {have} captured, {len(screens) - have} pending')


def main(args):
    catalog, screens = load()
    if args[:1] == ['--import'] and len(args) == 2:
        take(args[1], screens)
        catalog, screens = load()
    elif args not in ([], ['--check']):
        sys.exit(__doc__)
    beside, sets = proposals(catalog)
    wrong = check(catalog, screens, sets)
    hot, made = read_json(HOT, {}), read_json(LINKS, {})
    if args != ['--check']:
        hot, made = make_links(catalog, screens)
    neither = hotspots.unanswered({c: h for c, h in hot.items() if screens.get(c, {}).get('path')}, made)
    wrong += [f'{code}: "{el["id"] or el["label"]}" goes nowhere and says nothing' for code, el in neither]
    if args != ['--check']:
        wrong += [f'dead link #{h}' for h in build(catalog, screens, beside, sets)]
        report(catalog, screens)
        hotspots.coverage(screens, hot, made)
    for line in wrong:
        print('error: ' + line, file=sys.stderr)
    sys.exit(1 if wrong else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
