# -*- coding: utf-8 -*-
# Page pieces: icons, phone parts, the screen register, the map.
import re
from collections import OrderedDict
from words import W

ICONS = {
 'doc': '<path d="M7 3h7l4 4v14H7z"/><path d="M14 3v4h4M10 12h5M10 16h5"/>',
 'sliders': '<path d="M4 7h16M4 12h16M4 17h16"/><g fill="var(--tile,#fff)"><circle cx="9" cy="7" r="2"/><circle cx="15" cy="12" r="2"/><circle cx="8" cy="17" r="2"/></g>',
 'list': '<path d="M9 6h11M9 12h11M9 18h11"/><g fill="currentColor" stroke="none"><circle cx="4.5" cy="6" r="1.4"/><circle cx="4.5" cy="12" r="1.4"/><circle cx="4.5" cy="18" r="1.4"/></g>',
 'tag': '<path d="M3 12V4h8l9 9-8 8z"/><circle cx="7.5" cy="8.5" r="1.3"/>',
 'down': '<path d="M12 4v13M6 12l6 6 6-6"/>',
 'up': '<path d="M12 20V7M6 12l6-6 6 6"/>',
 'shield': '<path d="M12 3l7 3v5c0 5-3 8-7 10-4-2-7-5-7-10V6z"/>',
 'play': '<path d="M8 5l11 7-11 7z"/>',
 'pen': '<path d="M4 20l1-5L16 4l4 4L9 19z"/>',
 'lock': '<rect x="6" y="11" width="12" height="9" rx="2"/><path d="M9 11V8a3 3 0 016 0v3"/>',
 'clock': '<circle cx="12" cy="12" r="8"/><path d="M12 8v4l3 2"/>',
 'check': '<path d="M5 12.5l4.5 4.5L19 7"/>',
 'alert': '<path d="M12 4l9 16H3z"/><path d="M12 10v4M12 17v.5"/>',
 'search': '<circle cx="11" cy="11" r="6"/><path d="M16 16l4 4"/>',
 'right': '<path d="M9 5l7 7-7 7"/>', 'left': '<path d="M15 5l-7 7 7 7"/>', 'chdown': '<path d="M5 9l7 7 7-7"/>',
 'ud': '<path d="M8 10l4-4 4 4M8 14l4 4 4-4"/>',
 'plus': '<path d="M12 5v14M5 12h14"/>', 'x': '<path d="M6 6l12 12M18 6L6 18"/>',
 'more': '<g fill="currentColor" stroke="none"><circle cx="5" cy="12" r="1.9"/><circle cx="12" cy="12" r="1.9"/><circle cx="19" cy="12" r="1.9"/></g>',
 'home': '<path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z"/>',
 'people': '<circle cx="9" cy="9" r="3"/><path d="M3 19c0-3 3-5 6-5s6 2 6 5M16 6.5a2.6 2.6 0 010 5M17 14.2c2.3.5 4 2.2 4 4.8"/>',
 'cal': '<rect x="4" y="5" width="16" height="15" rx="3"/><path d="M4 10h16M9 3v4M15 3v4"/>',
 'bell': '<path d="M6 17V11a6 6 0 0112 0v6l1.5 1.5h-15zM10 21h4"/>',
 'chat': '<path d="M4 5h16v11H10l-4 4v-4H4z"/>', 'phone': '<path d="M6 3h4l2 5-2.5 2a12 12 0 005 5l2-2.5 5 2v4c0 1-1 2-2 2C10.500 20.500 3.500 13.500 4 5c0-1 1-2 2-2z"/>',
 'share': '<path d="M12 15V4M8 8l4-4 4 4M6 12H5v8h14v-8h-1"/>', 'copy': '<rect x="8" y="8" width="11" height="12" rx="2"/><path d="M5 16V5a1 1 0 011-1h9"/>',
 'trash': '<path d="M5 7h14M10 7V4h4v3M7 7l1 13h8l1-13"/>', 'box': '<rect x="4" y="5" width="16" height="4" rx="1"/><path d="M6 9v10h12V9M10 13h4"/>',
 'wifi': '<path d="M4 4l16 16M5 10c1-.9 2-1.600 3.200-2.100M19 10a11 11 0 00-6-2.900M8 14c.8-.7 1.800-1.200 3-1.400M12 18v.5"/>',
 'undo': '<path d="M9 7L4 12l5 5M4 12h11a5 5 0 010 10"/>', 'crown': '<path d="M4 8l4 4 4-7 4 7 4-4-1.500 10h-13z"/>',
 'grip': '<path d="M5 9h14M5 15h14"/>', 'cam': '<rect x="3" y="7" width="18" height="13" rx="3"/><path d="M8 7l2-3h4l2 3"/><circle cx="12" cy="13" r="3.500"/>',
 'user': '<circle cx="12" cy="8" r="4"/><path d="M4 20c0-4 4-6 8-6s8 2 8 6"/>', 'off': '<path d="M12 4v8"/><path d="M7 7a7.500 7.500 0 1010 0"/>',
 'photo': '<rect x="4" y="5" width="16" height="14" rx="3"/><circle cx="9" cy="10" r="1.500"/><path d="M5 17l5-4 3 2 3-3 4 4"/>',
 'note': '<path d="M5 4h14v16H5z"/><path d="M9 9h6M9 13h6"/>', 'pin': '<path d="M12 21c4-4.500 7-8 7-11.500a7 7 0 10-14 0C5 13 8 16.500 12 21z"/><circle cx="12" cy="9.500" r="2.500"/>', 'refresh': '<path d="M19 8a8 8 0 10.500 7M19 4v5h-5"/>',
 'mic': '<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M6 11a6 6 0 0012 0M12 17v4"/>',
 'cut': '<circle cx="6" cy="7" r="2.500"/><circle cx="6" cy="17" r="2.500"/><path d="M8 8.500L20 16M8 15.500L20 8"/>', 'hist': '<path d="M4 5v5h5M4.500 10a8 8 0 111 5M12 8v4l3 2"/>', 'face': '<path d="M4 8V5a1 1 0 011-1h3M16 4h3a1 1 0 011 1v3M20 16v3a1 1 0 01-1 1h-3M8 20H5a1 1 0 01-1-1v-3M9 9v1.500M15 9v1.500M9 15c1.800 1.500 4.200 1.500 6 0"/>',
 'cloud': '<path d="M7 18a4 4 0 010-8 5 5 0 019.500 1A3.500 3.500 0 0117 18z"/>', 'arrow': '<path d="M5 12h14M13 6l6 6-6 6"/>',
}
def sprite():
    return '<svg width="0" height="0" style="position:absolute" aria-hidden="true">' + ''.join(
        f'<symbol id="i-{k}" viewBox="0 0 24 24">{v}</symbol>' for k, v in ICONS.items()) + '</svg>'
def ic(n, s=20, w=1.8, style=''):
    assert n in ICONS, n
    return f'<svg class="ic" width="{s}" height="{s}" stroke-width="{w}" style="{style}" aria-hidden="true"><use href="#i-{n}"/></svg>'

# ---------- phone parts ----------
# Every part that answers a tap takes `to`: a screen key, an app code of catalog.json, back, dismiss, tab:0..tab:4, or
# toggle (changes in place). With "|sheet", "|push"... the way it opens is said; without it, page.py reads it from the target.
def D(to):
    if not to: return ''
    if to == 'toggle': return ' data-toggle=""'
    if to == 'one': return ' data-toggle="one"'   # one of a group
    t, _, how = to.partition('|')
    return f' data-to="@{t}"' + (f' data-how="{how}"' if how else '')
CH = f'<i class="ch">{ic("right",18,1.9)}</i>'
def cls(*a): return ' '.join(x for x in a if x)
def tile(n, c='p'): return f'<span class="tile {c}">{ic(n)}</span>'
def av(i): return f'<span class="av">{i}</span>'
def chip(t, c='', i=None): return f'<span class="chip {c}">{ic(i,14,2) if i else ""}{t}</span>'
def row(lead, title, sub='', chips='', end=CH, tp=False, c='', lines='', to=''):
    if 'rad on' in str(lead) + str(end) and 'on' not in c.split(): c = (c + ' on').strip()
    s = f'<span>{sub}</span>' if sub else ''
    k = f'<div class="rc">{chips}</div>' if chips else ''
    return f'<div class="{cls("row", "tp" if tp else "", c)}"{D(to)}>{lead}<div class="rt"><b>{title}</b>{s}{lines}{k}</div>{end or ""}</div>'
def card(*rows, style='', c=''): return f'<div class="{cls("card",c)}"{" style=%r" % style if style else ""}>{"".join(rows)}</div>'
def sec(t, em='', to=''): return f'<div class="sec"><b>{t}</b>{f"<em{D(to)}>{em}</em>" if em else ""}</div>'
def h(t, sub='', style=''):
    st_ = f' style="{style}"' if style else ''
    s_ = f'<p class="m mt">{sub}</p>' if sub else ''
    return f'<div><h3{st_}>{t}</h3>{s_}</div>'
def m(t): return f'<p class="m mz">{t}</p>'
def f(t, style=''): return f'<p class="f mz"{" style=%r" % style if style else ""}>{t}</p>'
def line(i, t, c=''): return f'<p class="{cls("line mz",c)}">{ic(i,17,1.9)}<span>{t}</span></p>'
def btn(t, k='pri', i=None, tp=False, style='', to=''): return f'<div class="{cls("btn",k,"tp" if tp else "")}"{" style=%r" % style if style else ""}{D(to)}>{ic(i,19,2) if i else ""}{t}</div>'
def fld(t, lab='', ph=False, style='', c='', to=''):
    l = f'<div class="lab">{lab}</div>' if lab else ''
    return f'<div>{l}<div class="{cls("fld","ph" if ph else "",c)}"{" style=%r" % style if style else ""}{D(to)}>{t}</div></div>'
def seg(items, on, to=()): return '<div class="seg">' + ''.join(f'<span class="{"on" if i == on else ""}"{D(to[i] if i < len(to) and i != on and to[i] else "one")}>{t}</span>' for i, t in enumerate(items)) + '</div>'
def chips(items, on=(), lab='', add=''):
    on = on if isinstance(on, (list, tuple)) else (on,)
    r = '<div class="chips">' + ''.join(f'<span class="{cls("ck","on" if i in on else "")}">{t}</span>' for i, t in enumerate(items)) + (f'<span class="ck new"{D(add)}>+ Nova opção</span>' if add else '') + '</div>'
    return (f'<div><div class="lab">{lab}</div>{r}</div>') if lab else r
def opt(t, on=False, end='', tp=False, to='one'): return f'<div class="{cls("opt","on" if on else "","tp" if tp else "")}"{D(to)}><i></i><span style="flex:1;min-width:0">{t}</span>{end}</div>'
def chk(t, on=False): return f'<div class="{cls("opt sq","on" if on else "")}"><i>{ic("check",13,3.4) if on else ""}</i><span style="flex:1">{t}</span></div>'
def tg(on=True): return f'<span class="{cls("tg","" if on else "o")}"></span>'
def step(kind, title, sub='', i=None):
    ico = i or {'': 'check', 'w': 'clock', 'n': 'clock'}[kind]
    return f'<div class="step"><span class="{cls("dot",kind)}">{ic(ico,15,2.4)}</span><div><b>{title}</b>{f"<div class=m>{sub}</div>" if sub else ""}</div></div>'
def note_card(i, title, text='', c='a', action='', to=''):
    t = f'<span class="nt">{text}</span>' if text else ''
    a = f'<b class="na"{D(to)}>{action}</b>' if action else ''
    return f'<div class="nc {c}">{ic(i,20,1.9)}<div><b>{title}</b>{t}{a}</div></div>'
def qa(q, a, end='', to='', c=''): return f'<div class="{cls("qa",c)}"{D(to)}><div><span>{q}</span><b>{a}</b></div>{end}</div>'
def ba(a, b, la='Antes', lb='Agora', c=''): return f'<div class="{cls("ba",c)}"><div><small>{la}</small>{a}</div>{ic("arrow",18,2)}<div class="n"><small>{lb}</small>{b}</div></div>'
def search(t, to='toggle'): return f'<div class="srch"{D(to)}>{ic("search",19,1.9)}{t}</div>'

ST = '<div class="st"><span>09:30</span><span class="si"><i></i><b></b></span></div>'
def cb(i, tp=False, to=''): return f'<span class="{cls("cb","tp" if tp else "")}"{D(to)}>{ic(i,20,2.1)}</span>'
def tb(t, k='', tp=False, to=''): return f'<span class="{cls("tb",k,"tp" if tp else "")}"{D(to)}>{t}</span>'
NO = '<span class="cb0"></span>'
def nav(title, left='left', right='', sub='', ltp=False, rtp=False, lto='', to=''):
    lto = lto or {'left': 'back', 'right': 'back', 'x': 'dismiss'}.get(left, 'dismiss')
    L = NO if left is None else (cb(left, ltp, lto) if left in ICONS else tb(left, '', ltp, lto))
    R = NO if not right else (cb(right, rtp, to) if right in ICONS else (right if right.startswith('<') else tb(right, 'go', rtp, to)))
    s = f'<small>{sub}</small>' if sub else ''
    return f'<div class="nav">{L}<b>{title}{s}</b>{R}</div>'
def body(*c, style='', cl=''): return f'<div class="{cls("body",cl)}"{" style=%r" % style if style else ""}>{"".join(c)}</div>'
TABS = [('home', 'Início'), ('people', 'Clientes'), ('cal', 'Agenda'), ('bell', 'Alertas'), ('more', 'Mais')]
def tabs(on=4, labels=None, badge=None):
    L = labels or [t for _, t in TABS]
    return '<div class="tabs">' + ''.join(f'<span class="{"on" if i == on else ""}" data-to="tab:{i}" data-how="replace">{ic(n,22,1.9)}{L[i]}{"<i class=bdg>%s</i>" % badge[i] if badge and i in badge else ""}</span>' for i, (n, _) in enumerate(TABS)) + '</div>'
def bot(*b): return f'<div class="bot">{"".join(b)}</div>'
def sheet(*c, inset=58): return f'<div class="sheet" style="top:{inset}px"><span class="grab"></span>{"".join(c)}</div>'
def toast(t, i='check', b=96): return f'<div class="toast" style="bottom:{b}px">{ic(i,18,2.3)}<span>{t}</span></div>'
def menu(items, style):
    r = ''
    for it in items:
        if it == '-': r += '<hr>'; continue
        t, i = it[0], it[1]; c = it[2] if len(it) > 2 else ''; sub = it[3] if len(it) > 3 else ''; go = it[4] if len(it) > 4 else ''
        if c == 'hd': r += f'<div class="mh">{t}</div>'; continue
        r += f'<div class="{cls("mi",c)}"{D(go)}>{ic(i,19,1.9) if i else "<i class=nb></i>"}<span>{t}{f"<small>{sub}</small>" if sub else ""}</span></div>'
    return f'<div class="menu" style="{style}">{r}</div>'
def ask(title, text, buttons, style):
    b = ''.join(f'<div class="{cls("ab",x[1])}"{D(x[2] if len(x) > 2 else "")}>{x[0]}</div>' for x in buttons)
    return f'<div class="ask" style="{style}"><b>{title}</b>{f"<p>{text}</p>" if text else ""}{b}</div>'
def dim(): return '<div class="dim" data-to="dismiss"></div>'
def alertbox(title, text, buttons):
    b = ''.join(f'<div class="{cls("ab",x[1])}"{D(x[2] if len(x) > 2 else "")}>{x[0]}</div>' for x in buttons)
    return f'<div class="dim k"></div><div class="ask alx"><b>{title}</b><p>{text}</p>{b}</div>'
def phone(*c, sheet_bg=False, dark=False, ax=False, rtl=False, cl=''):
    return f'<div class="{cls("phn","sh" if sheet_bg else "","dark" if dark else "","ax" if ax else "",cl)}"{" dir=rtl lang=ar" if rtl else ""}>{"".join(c)}</div>'

# the client's record
def hero(name='Marina Costa', ini='MC', sub='Cliente desde mar. de 2025 ·<br>Atendimentos: 9', edit='CL-11'):   # today's approved top
    return (f'<div class="hero"><div class="htop"><span class="hav">{ini}</span><div><h3>{name}</h3><p>{sub}</p></div></div>'
            f'<div class="hact"><span{D("IN-17|sheet")}><i>{ic("chat")}</i>Mensagem</span><span{D(edit)}><i>{ic("pen")}</i>Editar</span></div></div>')
def nextstep(reg='r_topo'): return '<div class="nstep">' + btn('Agendar próximo atendimento', to='AD-01|sheet') + btn(W['registrar'], 'sec2', 'plus', to=reg + '|cover') + '</div>'
def imp(*ls, to='f_sobre'):
    ls = ls or ('<b>Alergias:</b> Fragrância', '<b>Sensibilidades:</b> Ácidos acima de 20%')
    return f'<div class="nc c bfi"{D(to)}>{ic("alert",20,1.9)}<div><b class="bt1">{W["importante"]}</b>' + ''.join(f'<p>{x}</p>' for x in ls) + '</div></div>'
MAR = ('<b>Alergias:</b> Fragrância', '<b>Sensibilidades:</b> Ácidos acima de 20%', 'Pele reage a calor. Começar com água morna.')
ULT = ('12 de nov.', 'Limpeza de pele profunda', ('Ácido mandélico, Niacinamida', 'Resultado: Pele mais calma', 'Sensação: Leve ardência'))
def antes(alert=MAR, lem=('Extração só na zona T', 'Prefere fim da tarde'), last=ULT, to='d_ant', more='', ato='', short=False):
    """The summary before the visit: the same card in the appointment and in the record."""
    o = ''
    if alert: o += f'<div class="bfa"{D(ato or "f_sobre")}>{ic("alert",20,1.9)}<div><b class="bt1">{W["importante"]}</b>' + ''.join(f'<p>{x}</p>' for x in alert) + '</div></div>'
    if lem: o += f'<div class="bfl"{D(ato or "f_sobre")}>{ic("user",20,1.9)}<div><b class="bt1">{W["lembrar"]}</b>' + ''.join(f'<p>{x}</p>' for x in lem) + (f'<p class="more"{D("f_sobre")}>{more}</p>' if more else '') + '</div></div>'
    if last:
        d, s, ls = last
        o += f'<div class="bfl"{D(to)}>{ic("cal",20,1.9)}<div><b class="bt1">{W["ultima"]} · {d}</b><p>{s}</p>' + ''.join(f'<p class="q">{x}</p>' for x in ls) + f'</div>{CH}</div>'
    return f'<div class="card bf">{o}</div>'
def news(t, tp=False, to='resposta'): return f'<div class="{cls("news","tp" if tp else "")}"{D(to)}><span>{t}</span><b>Ver</b></div>'
SEC_TO = ('f_hist|replace', 'FC-08|replace', 'f_sobre|replace', 'docs|replace')
def secs(on, to=SEC_TO): return seg(['Histórico', 'Fotos', W['info'], 'Documentos'], on, to).replace('class="seg"', 'class="seg s4"')
def topo(reg='r_topo'): return lo(hero(), antes(lem=(), ato='f_sobre'), nextstep(reg))   # what is above the four pieces of the record
def av_row(name='Marina Costa', ini='MC'): return row(av(ini), name)
def add(t='Novo campo', sub='', to='', tp=False):
    s = f'<div class="rt"><b>{t}</b><span>{sub}</span></div>' if sub else f'<b>{t}</b>'
    return f'<div class="{cls("row add", "tp" if tp else "")}"{D(to)}>{ic("plus",18,2)}{s}</div>'

# browser page
def web(*c, bar='bellohub.app', foot='', msg=''):
    return (f'<div class="phn wb">{ST}<div class="wbody">{"".join(c)}</div>{f"<div class=wbar>{foot}</div>" if foot else ""}'
            f'<div class="url" data-toggle="">{ic("lock",14,2)}<span>{bar}</span></div><span class="cb ux" data-to="dismiss">{ic("x",20,2.1)}</span></div>')
def more(html, what): return html + f'<div class="hid">{what}</div>'   # shown after the tap on the part before it
def novo_campo(t='Nova opção'): return f'<div class="fld ph on" data-toggle="">{t}</div>'
def wpro(): return '<div class="wpro"><span class="av">LR</span><div><b>Luana Reis</b><span>Estética facial</span></div></div>'

# ---------- register ----------
SCREENS = OrderedDict()
PATHS = OrderedDict()
def path(num, key, title, intro, name=None):
    PATHS[num] = dict(num=num, key=key, title=title, intro=intro, name=name or title, chains=[], branches={}, screens=[])
RETIRED = {10: 'EF'}   # 10E and 10F were dictation: voice comes after launch (D53, D69)
def S(num, key, title, tag, html, note, st=None, hs=(), fixed='', part=''):   # st = (label, key of the screen this is a state of); hs = taps over a capture: (x, y, w, h, to); part = key of the screen this is a lower part of
    assert key not in SCREENS, key
    p = PATHS[num]
    letters = [x for x in 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' if x not in RETIRED.get(num, '')]   # a code given once is never given again
    i = len(p['screens']); assert fixed or i < len(letters), num
    code = fixed or f'{num}{letters[i]}'
    SCREENS[key] = dict(code=code, title=title, tag=tag, html=html, note=note, num=num, st=st, hs=hs, part=part)
    p['screens'].append(key)
def shot(src, alt): return f'<img class="shot" alt="{alt}" src="{src}">'
def code(key): return SCREENS[key]['code']
def ref(key): c = code(key); return f'<a class="cr" href="#t{c}">{c}</a>'
def chain(num, *steps, label=''): PATHS[num]['chains'].append((label, list(steps)))
def branch(num, frm, *items):   # (why, key), drawn under the last chain that has the step
    PATHS[num]['branches'].setdefault(frm, []).extend(items)
def _mark(html, name='', attr=''):
    m_ = re.match(r'<\w+', html)
    head = html[:html.index('>')]
    if name: html = html.replace('class="', f'class="{name} ', 1) if 'class="' in head else html[:m_.end()] + f' class="{name}"' + html[m_.end():]
    return html[:m_.end()] + attr + html[m_.end():]
# The canvas draws one phone of each screen; the player scrolls to the rest of it. lo = only where it scrolls, cv = only in
# the drawing, sp = where a code (of the app or of a board) begins, for who opens the screen at that part.
def lo(*c): return ''.join(_mark(x, 'lo') for x in c if x)
def cv(x): return _mark(x, 'cv')
def sp(codes, x): return _mark(x, '', f' data-at="{codes}"')
def at(html, t): return html.replace('<span>09:30</span><span class="si">', f'<span>{t}</span><span class="si">')

# ---------- taps by words ----------
# For parts written without `to`: {screen key: {start of the words: target}}. ANY holds for every screen.
WIRE = {}
ANY = {}
def wire(key, m): WIRE.setdefault(key, {}).update(m)
