#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""The data of the standard prototype: the catalog's checks, the pictures and what every part of a picture answers.
player.py makes the clickable page from it.

  build.py                     check the catalog, write links.json, print what has no capture
  build.py --import <folder>   first take the <CODE>.png pictures of a capture run into captures/
                               (an optional sources.json there says where each came from: {code: {date, source, note}})
                               and make the long picture of every screen that scrolls (stitch.py; it needs Pillow)
  build.py --check             the checks only; nothing is written

Only Python 3 and macOS's sips are used, and Pillow to import.
"""
import json
import os
import re
import subprocess
import sys
import time
from collections import Counter, OrderedDict

import hotspots

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
CAPTURES = os.path.join(HERE, 'captures')
INFO = os.path.join(CAPTURES, 'info.json')
HOT = os.path.join(CAPTURES, 'hot.json')
WALK = os.path.join(CAPTURES, 'walk.json')
LONG = os.path.join(CAPTURES, 'long.json')
LINKS = os.path.join(HERE, 'links.json')
BUILT = 'no app'                # the state of a proposal whose screens are in the app now
WIDTH = 780                     # 390 points at 2x
QUALITY = 17
FONTS = ('https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,600'
         '&amp;family=DM+Sans:wght@400;500;600;700&amp;display=swap')


def read(*path):
    with open(os.path.join(*path), encoding='utf-8') as f:
        return f.read()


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


def parts_of(catalog):
    """The codes of before that are a part of a longer screen now: {code: (the screen, how far down, title)}."""
    return {part['code']: (screen['code'], part['at'], part['title'])
            for area in catalog['areas'] for screen in area['screens'] for part in screen.get('parts', [])}


# ---------- captures ----------

def convert(source, target, width=WIDTH):
    subprocess.run(['sips', '-s', 'format', 'jpeg', '-s', 'formatOptions', str(QUALITY), '--resampleWidth', str(width),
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
    take_hotspots(folder, screens, take_long(folder, screens))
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


def take_long(folder, screens):
    """The long picture of every screen of the run that scrolls, into captures/ and long.json: {code: its positions}."""
    import stitch
    rows, made, scrolling = read_json(LONG, {}), {}, set(stitch.codes(folder))
    redone = {name.split('.')[0] for name in os.listdir(folder) if name.endswith('.png')}
    for code in sorted(redone | {c for c in rows if c not in screens}):
        rows.pop(code, None)
        for kind in ('long', 'tabs'):
            if os.path.exists(os.path.join(CAPTURES, f'{code}.{kind}.jpg')):
                os.remove(os.path.join(CAPTURES, f'{code}.{kind}.jpg'))
    temporary = os.path.join(folder, 'long', 'strip.png')
    for code in sorted(scrolling & set(screens)):
        one = stitch.of(folder, code)
        picture = one.picture()
        for part, kind in ((picture, 'long'), (one.bar(), 'tabs')):
            if part:
                part.save(temporary)
                width = round(WIDTH * part.size[0] / one.pictures[0].size[0])
                convert(temporary, os.path.join(CAPTURES, f'{code}.{kind}.jpg'), width)
        look = one.first_look(picture)
        for line in one.notes + ([f'the long picture is not the same as the screen ({look:.1f})'] if look > 4 else []):
            print(f'warning: {code}: {line}')
        rows[code], made[code] = one.row(), one
    if os.path.exists(temporary):
        os.remove(temporary)
    write_rows(LONG, [f'{json.dumps(c)}:{short(rows[c])}' for c in sorted(rows)], '{}')
    print(f'{len(made)} long pictures')
    return made


def take_hotspots(folder, screens, long):
    """<CODE>.tree.json (the app's walk) or <CODE>.json (the web pages) into hot.json; links-*.json into walk.json."""
    hot, walk = read_json(HOT, {}), read_json(WALK, [])
    for name in sorted(os.listdir(folder)):
        code = name.split('.')[0]
        if name.startswith('links-') and name.endswith('.json'):
            fresh = read_json(os.path.join(folder, name), [])
            redone = {link['to'] for link in fresh}
            walk = [link for link in walk if link['to'] not in redone] + fresh
        elif code in screens and name.endswith('.tree.json'):
            tree = read_json(os.path.join(folder, name), [])
            hot[code] = long[code].elements() if code in long else hotspots.elements(tree)
            if hotspots.more_below(tree):
                hot[code]['more'] = 1
        elif code in screens and name == code + '.json':
            saved = read_json(os.path.join(folder, name), {})
            hot[code] = long[code].elements() if code in long else dict(saved, els=hotspots.uncovered(saved['els']))
    write_rows(HOT, [f'{json.dumps(c)}:{short(hot[c])}' for c in sorted(hot) if c in screens], '{}')
    walk = [link for link in walk if link['to'] in screens and link.get('from', link['to']) in screens]
    write_rows(WALK, [short(link) for link in sorted(walk, key=lambda l: (l['to'], l['id']))], '[]')


def make_links(catalog, screens):
    hot, walk = read_json(HOT, {}), read_json(WALK, [])
    hot = {c: h for c, h in hot.items() if screens.get(c, {}).get('path')}
    made = hotspots.links(screens, hot, walk, catalog.get('links'))
    write_rows(LINKS, [f'{json.dumps(c)}:{short(made[c])}' for c in made], '{}')
    return hot, made


# ---------- checks ----------

def check(catalog, screens):
    wrong = []
    parts = parts_of(catalog)
    wrong += [f'{code} is a screen and a part of {parts[code][0]}' for code in parts if code in screens]
    listed = [s['code'] for area in catalog['areas'] for s in area['screens']]
    wrong += [f'{code} is listed twice' for code, n in Counter(listed).items() if n > 1]
    reached = {code for code, s in screens.items() if s.get('entry')}
    for area in catalog['areas']:
        for screen in area['screens']:
            code = screen['code']
            if not re.match(area['code'] + r'-\d{2,3}$', code):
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
                      for code in path['steps'] if code not in screens and code not in parts]
    for code, screen in screens.items():
        wrong += [f'{code} links to {t}, which does not exist' for t in (screen.get('links') or {}).values()
                  if isinstance(t, str) and t not in screens and not re.match(r'(back|dismiss|tab:[0-4]|SY-\d\d)$', t)]
    wrong += [f'no screen opens {code}' for code in screens if code not in reached]
    for entry in catalog['proposals']:
        folder = os.path.join(HERE, *entry['source'].split('/'))
        boards = {b['code'] for b in read_json(os.path.join(folder, 'player.json'), {'boards': []})['boards']}
        if entry['state'] == BUILT:
            wrong += unbuilt(entry, folder, screens)
            continue
        if not boards and not os.path.exists(os.path.join(folder, 'flow.py')):
            wrong.append(f'{entry["id"]} has no drawn screens: run {entry["source"]}/build.py')
        for today, board in read_json(os.path.join(folder, 'replaces.json'), {}).items():
            if today not in screens and today not in parts:
                wrong.append(f'{entry["id"]}: {board} takes the place of {today}, which does not exist')
            if board not in boards:
                wrong.append(f'{entry["id"]}: {today} gives its place to {board}, which is not drawn')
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
        files = {s['file'] for s in screens.values()} | {row[k] for row in read_json(LONG, {}).values()
                                                          for k in ('file', 'tabs') if k in row}
        wrong += [f'captures/{f} belongs to no screen' for f in os.listdir(CAPTURES) if f.endswith('.jpg') and f not in files]
    return wrong


def unbuilt(entry, folder, screens):
    """A proposal that is in the app says in became.json which real screen each drawing became, or why it has none."""
    became, drawn = read_json(os.path.join(folder, 'became.json'), {}), read_json(os.path.join(folder, 'player.json'), {'boards': []})
    wrong = [f'{entry["id"]}: {board} became {code}, which does not exist' for board, code in became.items()
             if isinstance(code, str) and code not in screens]
    return wrong + [f'{entry["id"]}: became.json does not say what {b["code"]} became' for b in drawn['boards']
                    if b['tag'] not in ('hoje', 'iphone') and b['code'] not in became]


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
    wrong = check(catalog, screens)
    hot, made = read_json(HOT, {}), read_json(LINKS, {})
    if args != ['--check']:
        hot, made = make_links(catalog, screens)
    neither = hotspots.unanswered({c: h for c, h in hot.items() if screens.get(c, {}).get('path')}, made)
    wrong += [f'{code}: "{el["id"] or el["label"]}" goes nowhere and says nothing' for code, el in neither]
    if args != ['--check']:
        report(catalog, screens)
        hotspots.coverage(screens, hot, made)
    for line in wrong:
        print('error: ' + line, file=sys.stderr)
    sys.exit(1 if wrong else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
