# -*- coding: utf-8 -*-
"""What can be tapped in each picture, and where it goes (build.py uses it).

  captures/hot.json   {code: {"size": [w, h], "els": [{id, label, kind, x, y, w, h}]}}, in points of the picture; a part
                      with "c": 1 is in what scrolls, and its y counts from the start of the long picture; "more": 1 when
                      the app's tree says that more is below
  captures/walk.json  what the UI-test walk learned: [{from, id, label, frame, to}]
  links.json          {code: [{"id", "frame", "to"}]}; to = a code, "back", "dismiss" or "tab:0" to "tab:4"
"""
import re
from fnmatch import fnmatchcase
from collections import Counter, OrderedDict

BUTTON, NAVBAR, TABBAR, SEGMENTED, SWITCH, LINK, KEYBOARD, CELL, WINDOW = 9, 21, 22, 37, 40, 42, 19, 75, 4
COLLECTION, ALERT, SHEET, OTHER = 32, 7, 5, 1
PAGES = re.compile(r'Barra de rolagem vertical, (\d+) p')
KINDS = {9: 'button', 16: 'button', 14: 'button', 12: 'button', 10: 'button', 40: 'switch', 41: 'switch', 42: 'link',
         49: 'field', 50: 'field', 52: 'field', 45: 'field', 54: 'menuItem', 33: 'other', 39: 'other', 94: 'other'}
TABS = 'home clients calendar alerts more'.split()
FIRST = ['IN-01', 'CL-01', 'AG-01', 'AL-01', 'MA-01']
CLOSES = re.compile(r'(close|cancel|done|dismiss|stay|keep|notnow|later)(button)?$', re.I)
UUID = re.compile(r'[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}')


# ---------- what can be tapped ----------

def clip(frame, size):
    x, y, w, h = frame
    left, top, right, bottom = max(0, x), max(0, y), min(size[0], x + w), min(size[1], y + h)
    return (left, top, right - left, bottom - top) if right - left >= 12 and bottom - top >= 12 else None


def inside(point, frame):
    return frame[0] <= point[0] <= frame[0] + frame[2] and frame[1] <= point[1] <= frame[1] + frame[3]


POPOVER = 18
SCROLLS = (33, 32, 46)     # table, collection, scroll view
BAR_EDGE = 12              # a pinned button's bar begins this far above it


def open_part(tree, parents, scrolls, size):
    """The band of the screen between its top bar and its bottom one (tab bar, or the action pinned to the bottom)."""
    top, bottom = 0, size[1]
    for i, node in enumerate(tree):
        x, y, w, h = node['f']
        if h <= 0 or w <= 0:
            continue
        if node['t'] == NAVBAR and y < 160 and w > size[0] * 0.9 and y + h < 260:
            top = max(top, y + h)
        elif node['t'] in (TABBAR, KEYBOARD) and size[1] * 0.4 < y < bottom:
            bottom = y
        elif node['t'] == BUTTON and not scrolls[i] and any(scrolls) and size[1] * 0.6 < y < bottom and y + h <= size[1] \
                and w > size[0] * 0.3 and not any(p['t'] in (NAVBAR, TABBAR, KEYBOARD, POPOVER) for p in parents[i]):
            bottom = min(bottom, y - BAR_EDGE)
    return top, bottom


def elements(tree, own=None):
    """The tappable elements of one saved tree (PrototypeNode.swift). With `own`, the place in the tree of the scroll view
    that has a long picture, its elements come whole and marked "c": nothing covers what can be scrolled into view."""
    size = next((n['f'][2:] for n in tree if n['t'] == WINDOW), tree[0]['f'][2:])
    parents, stack = [], []
    for node in tree:
        while stack and stack[-1]['d'] >= node['d']:
            stack.pop()
        parents.append(list(stack))
        stack.append(node)
    covers = [(i, n['f']) for i, n in enumerate(tree) if n['t'] in (TABBAR, KEYBOARD)]
    navs = [n['f'] for n in tree if n['t'] == NAVBAR]
    small = [n for n in tree if n['t'] == COLLECTION and n['f'][2] <= 320]
    menu = bool(small) and not navs and not covers
    scrolls = [any(p['t'] in SCROLLS for p in up) for up in parents]
    top, bottom = open_part(tree, parents, scrolls, size)
    found, seen_segments = [], Counter()
    for i, node in enumerate(tree):
        up = parents[i]
        kind = KINDS.get(node['t'])
        if kind is None or any(p['t'] == KEYBOARD for p in up):
            continue
        mine = own is not None and any(p is tree[own] for p in up)
        frame = clip(node['f'], size) if not mine else aside(node['f'], size)
        if frame is None:
            continue
        middle = (frame[0] + frame[2] / 2, frame[1] + frame[3] / 2)
        if not mine and any(i < c and inside(middle, f) for c, f in covers):
            continue
        if scrolls[i] and not menu and not mine:     # what moves passes behind the bars: only its visible part can be tapped
            if not top <= middle[1] <= bottom:
                continue
            low, high = max(frame[1], top), min(frame[1] + frame[3], bottom)
            frame = [frame[0], low, frame[2], high - low]
        ident, control = node['i'], next((p for p in up if p['t'] == SEGMENTED), None)
        if control is not None:
            kind = 'segment'
            ident = f'{control["i"]}#{seen_segments[id(control)]}'
            seen_segments[id(control)] += 1
        elif any(p['t'] == TABBAR for p in up):
            kind = 'tab'
            ident = node['i'] or f'tab:{len([f for f in found if f["kind"] == "tab"])}'
        elif any(p['t'] == NAVBAR for p in up) and (ident == 'BackButton' or (node['t'] == BUTTON and not ident and frame[0] < 40)):
            kind = 'back'
        elif menu and node['t'] == BUTTON:
            kind = 'menuItem'
        elif node['t'] == BUTTON and ident == '' and node['l'] in ('Capturador de Folhas', 'Sheet Grabber'):
            continue
        found.append(dict(id=ident, label=node['l'].replace('\n', ' ')[:80], kind=kind, x=frame[0], y=frame[1], w=frame[2],
                          h=frame[3], s=int(node['s']), off=int(not node['e']), c=int(mine), _i=i, _up=[id(p) for p in up],
                          _node=id(node)))
    # The deepest useful element: a nameless button around (or inside) a named one is dropped.
    named = {f['_node'] for f in found if f['id']}
    kept = []
    for one in found:
        if not one['id'] and not one['label'] and one['kind'] == 'switch' and any(p in named for p in one['_up']):
            continue
        if not one['id'] and one['kind'] == 'button':
            if any(p in named for p in one['_up']):
                continue
            if any(one['_node'] in other['_up'] for other in found):
                continue
        elif one['id'] and one['kind'] in ('button', 'switch') and any(p['_node'] in one['_up'] and p['id'] == one['id'] for p in kept):
            continue
        kept.append(one)
    tabs = [k for k in kept if k['kind'] == 'tab']
    for k in kept:
        if k['kind'] == 'tab':
            name = k['id'].rsplit('.', 1)[-1]
            k['index'] = TABS.index(name) if name in TABS else tabs.index(k)
        for private in ('_i', '_up', '_node'):
            del k[private]
        if not k['s'] or k['kind'] == 'tab':
            del k['s']
        for flag in ('off', 'c'):
            if not k[flag]:
                del k[flag]
    once, unique = set(), []
    for k in kept:
        key = (k['id'], k['x'], k['y'], k['w'], k['h'])
        if key not in once:
            once.add(key)
            unique.append(k)
    dismiss = outside(tree, size, menu)
    return dict(size=size, els=uncovered(([dismiss] if dismiss else []) + [k for k in unique if not k.get('c')])
                + [k for k in unique if k.get('c')])


def more_below(tree):
    """Does the tree say that more than the screen shows is below? A scroll view says how many pages it has."""
    bars = [int(PAGES.match(n['l'])[1]) for n in tree if n['t'] == OTHER and n['f'][3] >= 180 and PAGES.match(n['l'])]
    return max(bars, default=1) > 1


def aside(frame, size):
    """A frame cut at the sides of the screen only."""
    x, y, w, h = frame
    left, right = max(0, x), min(size[0], x + w)
    return (left, y, right - left, h) if right - left >= 12 and h >= 12 else None


def long_elements(base, own, positions, long):
    """The elements of a screen with a long picture: the fixed ones of its own tree and everything that scrolls, from the
    trees of all its positions. positions = [(tree, place of the scroll view in it, how far down it is)]."""
    screen = elements(base, own)
    moving = []
    for tree, place, down in positions:
        for one in elements(tree, place)['els']:
            if not one.get('c'):
                continue
            if not 0 <= one['y'] + one['h'] / 2 <= screen['size'][1]:
                continue                     # off the screen a lazy list only guesses where its parts are
            one = dict(one, y=one['y'] + down - long['top'])
            if not 0 <= one['y'] + one['h'] / 2 <= long['height']:
                continue
            if any(o['id'] == one['id'] and o['label'] == one['label'] and o['kind'] == one['kind'] and abs(o['x'] - one['x']) < 5
                   and abs(o['y'] + o['h'] / 2 - one['y'] - one['h'] / 2) < 24 for o in moving):
                continue
            moving.append(one)
    moving.sort(key=lambda o: (o['y'], o['x']))
    return dict(screen, els=[e for e in screen['els'] if not e.get('c')] + uncovered(moving))


def beside(one, others):
    """The largest strip of the dismiss area beside everything that is on the menu or box it closes."""
    x, y, right, bottom = one['x'], one['y'], one['x'] + one['w'], one['y'] + one['h']
    top, low = min(o['y'] for o in others), max(o['y'] + o['h'] for o in others)
    near, far = min(o['x'] for o in others), max(o['x'] + o['w'] for o in others)
    strips = [[x, y, right - x, top - y - 1], [x, low + 1, right - x, bottom - low - 1],
              [x, y, near - x - 1, bottom - y], [far + 1, y, right - far - 1, bottom - y]]
    strips = [s for s in strips if s[2] >= 12 and s[3] >= 12]
    return max(strips, key=lambda s: s[2] * s[3]) if strips else None


def uncovered(els):
    """A small element lies over a big one in the prototype, so a big one whose middle is covered keeps its largest
    free strip: its own place is where its middle is. With no free strip it is left out: what covers it answers."""
    out = []
    for one in els:
        frame = [one['x'], one['y'], one['w'], one['h']]
        smaller = [o for o in els if o is not one and o['w'] * o['h'] <= one['w'] * one['h']
                   and (o['w'] * o['h'] < one['w'] * one['h'] or els.index(o) > els.index(one))]
        for _ in range(12):
            x, y, w, h = frame
            over = next((o for o in smaller if inside((x + w / 2, y + h / 2), (o['x'], o['y'], o['w'], o['h']))), None)
            if over is None:
                break
            if one['kind'] == 'dismiss':
                frame = beside(one, smaller)
                break
            right, bottom = over['x'] + over['w'], over['y'] + over['h']
            strips = [[x, y, w, over['y'] - y - 1], [x, bottom + 1, w, y + h - bottom - 1],
                      [x, y, over['x'] - x - 1, h], [right + 1, y, x + w - right - 1, h]]
            strips = [s for s in strips if s[2] >= 12 and s[3] >= 12]
            if not strips:
                frame = None
                break
            frame = max(strips, key=lambda s: s[2] * s[3])
        else:
            frame = None
        if frame:
            out.append(dict(one, x=frame[0], y=frame[1], w=frame[2], h=frame[3]))
    return out


def outside(tree, size, menu):
    """The area beside a menu, a question or a sheet, which closes it."""
    question = any(n['t'] in (ALERT, SHEET) for n in tree) or any(n['i'] == 'PopoverDismissRegion' for n in tree)
    dims = [i for i, n in enumerate(tree) if n['f'][2] >= size[0] * 2 and n['f'][3] >= size[1] * 2]
    if menu or question:
        return dict(id='outside', label='', kind='dismiss', x=0, y=0, w=size[0], h=size[1])
    if dims:
        tops = [n['f'][1] for n in tree[dims[-1] + 1:] if n['f'][2] >= size[0] - 40 and 40 < n['f'][1] and n['f'][3] > 150
                and n['f'][1] + n['f'][3] >= size[1] - 4]
        if tops and min(tops) > 40:
            return dict(id='outside', label='', kind='dismiss', x=0, y=0, w=size[0], h=min(tops))
    return None


# ---------- where it goes ----------

def shape(ident):
    """home.visit.<uuid> and home.visit.<another uuid> open the same screen; so do row.0 and row.1."""
    return re.sub(r'(?<=\.)\d+$', '*', UUID.sub('*', ident))


def top_of(code, screens):
    seen = set()
    while screens[code].get('above') and code not in seen:
        seen.add(code)
        code = screens[code]['above']
    return code


def learned(walk, screens, hot):
    """{identifier shape: [targets]}, most often seen first."""
    count = OrderedDict()
    for link in walk:
        if link['id'] in ('', 'scroll', 'BackButton') or link['id'].startswith('tab:') or link['to'] not in screens:
            continue
        count.setdefault(shape(link['id']), Counter())[top_of(link['to'], screens)] += 1
    return {key: [c for c, _ in targets.most_common()] for key, targets in count.items()}


def by_hand(table, el):
    """The answer written in the catalog: the exact identifier or label, else the longest name with "*" that fits."""
    table = table or {}
    for name in (el['id'], el['label']):
        if name and name in table:
            return table[name]
    if el.get('off'):
        return None
    fits = [k for k in table if any(c in k for c in '*?[') and (fnmatchcase(el['id'], k) or fnmatchcase(el['label'], k))]
    return table[max(fits, key=len)] if fits else None


WRITES = 'Abre o teclado para escrever.'
FLIPS = 'A chave liga e desliga aqui mesmo.'
CHOSEN = 'Já está escolhido.'
DAY = re.compile(r'(segunda|terça|quarta|quinta|sexta)-feira, |(sábado|domingo), ')
WAITS = 'Fica apagado até preencher o que falta.'


def answer(made):
    """A target as a row of links.json: a place to go, or what happens right there."""
    return dict(does=made['does']) if isinstance(made, dict) else dict(to=made)


def links(screens, hot, walk, everywhere=None):
    known = learned(walk, screens, hot)
    out = OrderedDict()
    exact = {}
    for link in walk:
        if link.get('from') and link['id'] != 'scroll' and link['to'] in screens:
            exact.setdefault(link['from'], []).append(link)
    for code, screen in screens.items():
        if code not in hot:
            continue
        rows = []
        for el in hot[code]['els']:
            target = target_of(code, screen, el, screens, hot, exact.get(code, []), known, everywhere)
            if target:
                rows.append(dict(id=el['id'] or el['label'], frame=[el['x'], el['y'], el['w'], el['h']], **answer(target),
                                 **({'c': 1} if el.get('c') else {})))
        for link in exact.get(code, []):     # touched, but not an element of its own (a drawn cell, a grid)
            if any(e.get('c') for e in hot[code]['els']):
                break                        # where it was touched says nothing: the screen had been scrolled
            size = hot[code]['size']
            frame = clip(link['frame'], size)
            if frame and not any(r['id'] == link['id'] or r.get('to') == link['to'] for r in rows) and not any(
                    e['id'] == link['id'] and e['id'] for e in hot[code]['els']):
                rows.append(dict(id=link['id'] or link['label'], frame=list(frame), to=link['to']))
        if rows:
            out[code] = rows
    return out


def target_of(code, screen, el, screens, hot, exact, known, everywhere):
    hand = by_hand(screen.get('links'), el)
    if hand:
        return hand
    if el['kind'] == 'dismiss':
        return 'dismiss'
    if el.get('off'):
        return dict(does=WAITS)
    if el['kind'] == 'tab':
        return f'tab:{el["index"]}'
    for link in exact:
        if link['id'] == el['id'] and (el['id'] or link['label'] == el['label']):
            twins = el['id'] and shape(el['id']) == el['id'] and sum(1 for o in hot[code]['els'] if o['id'] == el['id']) > 1
            if twins and (link['label'] != el['label'] if el.get('c') else abs(link['frame'][1] - el['y']) > 40):
                continue
            return link['to']
    if el['kind'] == 'back':
        return 'back'
    if el['id']:
        options = [t for t in known.get(shape(el['id']), []) if t != code and top_of(code, screens) != t]
        if options:
            opens = [t for t in options if t in screen['opens']]
            usual = [t for t in options if screens[t]['state'] != 'variation']
            return (opens or usual or options)[0]
    hand = by_hand(everywhere, el)
    if hand:
        return hand
    if el['id']:
        if el['kind'] in ('button', 'link') and (CLOSES.search(el['id']) or el['id'] == 'back'):
            return 'back' if el['id'] == 'back' else 'dismiss'
    elif el['label'] in ('Fechar', 'Cancelar') and el['kind'] == 'button':
        return 'dismiss'
    if el.get('off'):
        return dict(does=WAITS)
    if el.get('s') and el['kind'] in ('segment', 'button'):
        return dict(does=CHOSEN)
    if not el['id'] and DAY.search(el['label']):
        return dict(does='O dia fica escolhido.')
    if el['kind'] == 'menuItem':      # choosing an option closes the menu
        return 'back'
    if el['kind'] == 'field':
        return dict(does=WRITES)
    if el['kind'] == 'switch':
        return dict(does=FLIPS)
    return None


def same_place(one, two):
    return one['frame'] == [two['x'], two['y'], two['w'], two['h']] and one.get('c') == two.get('c')


def unanswered(hot, made):
    """Every element with neither a place to go nor a sentence: there must be none."""
    out = []
    for code, picture in hot.items():
        rows = made.get(code, [])
        out += [(code, el) for el in picture['els']
                if not any(same_place(r, el) and r['id'] == (el['id'] or el['label']) for r in rows)]
    return out


# ---------- coverage ----------

def coverage(screens, hot, made):
    captured = [c for c, s in screens.items() if s['path']]
    ways = {c: {r['to'] for r in made.get(c, []) if 'to' in r} for c in screens}
    for code, screen in screens.items():
        for side in ('below', 'above'):
            if screen.get(side):
                ways[code].add(screen[side])
    reached, queue = set(), [c for c in ['EN-01', 'WB-01', 'WB-43'] + FIRST + [c for c, s in screens.items() if s.get('entry')]]
    while queue:
        code = queue.pop()
        if code in reached:
            continue
        reached.add(code)
        queue += [t for t in ways[code] if t in screens]
        queue += [c for c, s in screens.items() if s.get('of') == code]
    no_in = [c for c in captured if c not in reached]
    by_taps = {t for c in screens for t in ways[c]} | set(FIRST)
    no_out = [c for c in captured if c in hot and not ways[c]]
    no_hot = [c for c in captured if c not in hot]
    dead = [f'{c}>{t}' for c in captured if c in hot for t in screens[c]['opens'] if t not in ways[c] and screens[t]['path']]
    variations = [c for c in captured if screens[c]['state'] == 'variation' and c not in by_taps]
    total = sum(len(h['els']) for h in hot.values())
    does = Counter(r['does'] for rows in made.values() for r in rows if 'does' in r)
    open_ones = unanswered(hot, made)
    print(f'elements {total}: to {total - sum(does.values()) - len(open_ones)}, does {sum(does.values())}, '
          f'neither {len(open_ones)}')
    for words, count in does.most_common():
        print(f'  does {count}: {words}')
    print(f'captured {len(captured)} / {len(screens)}; with elements {len([c for c in captured if c in hot])}; '
          f'links {sum(len(r) for r in made.values())}')
    print(f'no way in ({len(no_in)}): ' + ' '.join(no_in))
    print(f'reached only as a state of another screen ({len(variations)}): ' + ' '.join(variations))
    print(f'no way out ({len(no_out)}): ' + ' '.join(no_out))
    print(f'no elements saved ({len(no_hot)}): ' + ' '.join(no_hot))
    print(f'"opens" without a hotspot ({len(dead)}): ' + ' '.join(dead))
