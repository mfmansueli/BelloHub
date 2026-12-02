# -*- coding: utf-8 -*-
"""The boards of the onboarding proposal. Every word the phone shows is read at build time: the proposal's from data.json,
the app's from its String Catalog, its professions and its Swift constants. Only the words outside the phone are here.
"""
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, *['..'] * 5))
APP = os.path.join(REPO, 'BelloHub')
sys.path.insert(0, os.path.join(HERE, '..', 'forms-2026-12', 'parts'))
import kit  # noqa: E402  the proposals' icons and phone

LANGS = ('pt-BR', 'en')
COUNTRIES = (('BR', 'pt-BR'), ('US', 'en'))       # the two countries of this prototype and the catalog each one reads
SCREENS = {'15A': 'place', '15B': 'country', '15C': 'profession', '15D': 'services', '15E': 'edit', '15F': 'new', '15G': 'ready'}
KEYS = '''common.back common.close common.cancel common.stepProgress onb.continue onb.workplace.title onb.workplace.subtitle
onb.workplace.country onb.profession.title onb.profession.subtitle onb.service.title onb.service.name onb.service.category
onb.service.price onb.service.pricePrompt onb.service.duration onb.service.followUp onb.service.followUpHint
onb.service.photos onb.service.photosHint onb.service.aftercare onb.service.aftercareHint onb.service.add onb.ready.title
onb.ready.almost onb.ready.go onb.about.namePrompt choice.none workplaceMode.studio workplaceMode.studio.detail
workplaceMode.clientHomes workplaceMode.clientHomes.detail workplaceMode.both workplaceMode.both.detail
workplace.address.optional workplace.address.search workplace.address.note workplace.area.optional workplace.area.prompt
workplace.area.travel readiness.link readiness.place readiness.place.hint.studio readiness.place.hint.clientHomes
readiness.place.hint.both readiness.services readiness.services.count readiness.hours readiness.hours.suggested
clientWhatsApp.title checklist.check checklist.optional checklist.done availability.summary.days toast.action.undo
toast.onboarding.servicesTakenOff toast.onboarding.serviceRemoved'''.split()
# The symbols of the app that the kit does not have, drawn the same way (a 24 point square, round ends).
ICONS = {
    'shop': '<path d="M4 9.500l1.300-5h13.400l1.300 5M4 9.500a2.700 2.700 0 005.300 0 2.700 2.700 0 005.400 0 2.700 2.700 0 005.300 0M5.500 12v8h13v-8M8 15h4v5M14.500 15h2v2h-2z"/>',
    'car': '<path d="M5.500 11l1.700-4.500h9.600l1.700 4.500M3.500 17v-3.500c0-1.500 1-2.500 2.500-2.500h12c1.500 0 2.500 1 2.500 2.500V17zM5 17v2h2v-2M17 17v2h2v-2M9.500 14.500h5"/><g fill="currentColor" stroke="none"><circle cx="6.500" cy="14" r="1.100"/><circle cx="17.500" cy="14" r="1.100"/></g>',
    'swap': '<path d="M20 8.500H5M8.500 5L5 8.500 8.500 12M4 15.500h15M15.500 12l3.500 3.500-3.500 3.500"/>',
    'sparkle': '<path d="M14.500 7c.6 4 1.500 5 5.500 5.600-4 .6-4.900 1.600-5.500 5.600-.6-4-1.500-5-5.500-5.600 4-.6 4.900-1.600 5.500-5.600zM6.500 3.500c.3 2 .8 2.500 2.800 2.800-2 .3-2.500.8-2.800 2.800-.3-2-.8-2.500-2.800-2.800 2-.3 2.500-.8 2.800-2.800zM7 15.500c.2 1.500.6 1.900 2.100 2.100-1.500.2-1.900.6-2.100 2.100-.2-1.500-.6-1.900-2.100-2.100 1.500-.2 1.900-.6 2.100-2.100z" fill="currentColor" stroke-width=".6"/>',
    'eye': '<path d="M2.500 12S6 6 12 6s9.500 6 9.500 6-3.500 6-9.500 6-9.500-6-9.500-6z"/><circle cx="12" cy="12" r="3.200"/><circle cx="12" cy="12" r="1.200" fill="currentColor"/>',
    'hand': '<path d="M8 13V6.200a1.300 1.300 0 012.600 0V11M10.600 11V4.300a1.300 1.300 0 012.600 0V11M13.200 11V5.200a1.300 1.300 0 012.600 0V12M15.800 12V7.700a1.300 1.300 0 012.600 0V15c0 4-2.500 6-5.700 6-2.700 0-4.200-1.200-5.500-3.500l-2.200-4c-.7-1.300 1-2.200 1.900-1.100L8 14"/>',
    'brush': '<path d="M20 4c-4 2.500-7.500 5.500-9.500 9l1.500 1.500c3.500-2 6.500-6 8-10.500zM10 14.500c-2.500-.5-4 1-4.200 3-.1 1.200-.8 2-2.300 2.300 3.500 1.200 7.500.2 7.500-3.500z"/>',
    'tip': '<path d="M12 3.500L8 16l1.500 4.500M12 3.500L16 16l-1.500 4.500M9.500 12.500h5"/>',
    'mustache': '<path d="M12 10.500c-1-1.700-3-2-4.500-.8-1.500 1.300-2.500 3-5 2.800 1 2 3 3 5.200 2.800 2-.1 3.500-1 4.300-2.300.8 1.300 2.300 2.200 4.300 2.300 2.200.2 4.200-.8 5.200-2.800-2.500.2-3.500-1.500-5-2.800-1.500-1.200-3.500-.9-4.500.8z"/>',
    'leaf': '<path d="M5 5c8 0 15 2 14.500 9-.3 3.500-3 5-6 5C8 19 5 14 5 5zM10 10.500c2.500 1 5.500 4 9 8.500"/>',
    'chain': '<path d="M10 14a4 4 0 006 .4l3-3a4 4 0 00-5.700-5.700L12 7M14 10a4 4 0 00-6-.4l-3 3a4 4 0 005.700 5.700L12 17"/>',
    'okring': '<circle cx="12" cy="12" r="8.500"/><path d="M8.300 12.300l2.600 2.600 4.800-5.600"/>',
}
OF_PROFESSION = dict(esthetician='sparkle', hair='cut', lash='eye', nail='hand', makeup='brush', tattoo='tip', barber='mustache', massage='leaf', other='more')


def read(*parts):
    with open(os.path.join(*parts), encoding='utf-8') as f:
        return f.read()


def found(pattern, *parts):
    """A value of the app's own Swift; the build stops when the app no longer says it there."""
    match = re.search(pattern, read(APP, *parts), re.S)
    assert match, (pattern, parts)
    return match.group(1)


def strings():
    catalog = json.loads(read(APP, 'SupportFiles', 'Localizable.xcstrings'))['strings']

    def value(localization):
        if 'stringUnit' in localization:
            return localization['stringUnit']['value']
        plural = localization['variations']['plural']
        return {form: plural[form]['stringUnit']['value'] for form in ('one', 'other')}
    out = {}
    for lang in LANGS:
        out[lang] = {}
        for key in KEYS:
            entry = catalog.get(key) or catalog[key + ' %lld']
            out[lang][key] = value(entry['localizations'][lang])
    return out


def chosen(data, p):
    """The services that start chosen, by country: data.json says which, and it is not always the first rows."""
    out = {c: data['preselect'][p['id']][c] for c, _ in COUNTRIES}
    for c, concepts in out.items():
        assert concepts and set(concepts) <= {row['concept'] for row in p[c]}, (p['id'], c, concepts)
    return out


def twins(data):
    """The same name in two professions at once: the app has no two services with one name, so one row gets another."""
    out = []
    for same in data['duplicates']['same']:
        said = re.search(r'the (\w+) row reads "([^"]+)"', same['recommendation'])
        assert said and said.group(1) in same['professions'], same
        out.append(dict(country=same['country'], professions=same['professions'], name=same['name'], who=said.group(1), reads=said.group(2)))
    return out


def professions(data):
    app = {country: {p['id']: p for p in json.loads(read(APP, 'Resources', 'Professions', f'professions-{loc}.json'))['professions']} for country, loc in COUNTRIES}
    out = []
    for p in data['professions']:
        first = {c: app[c][p['id']]['services'][0] for c, _ in COUNTRIES}
        out.append(dict(
            id=p['id'], name=p['name'], icon=OF_PROFESSION[p['id']], lists={c: p[c] for c, _ in COUNTRIES},
            pre=chosen(data, p), category={c: first[c]['category'] for c, _ in COUNTRIES},
            weeks=first['BR']['followUpWeeks'], photos=first['BR']['photos']))
    return out


def icon(name, size, width, css=''):
    return kit.ic(name, size, width, css) if name in kit.ICONS else (
        f'<svg class="ic" width="{size}" height="{size}" stroke-width="{width}" style="{css}" aria-hidden="true"><use href="#i-lv-{name}"/></svg>')


def icons():
    rows = dict(back=('left', 22, 2.4), forward=('right', 19, 2), updown=('ud', 19, 2.1), check=('check', 19, 2.8), checkmenu=('check', 19, 2.1), x=('x', 30, 1.7),
                search=('search', 21, 1.9), lock=('lock', 15, 1.6), plus=('plus', 21, 2.2), pen=('pen', 20, 1.9), seal=('check', 34, 2.2), done=('okring', 20, 1.9),
                chain=('chain', 23, 1.7), pin=('pin', 23, 1.7), cut=('cut', 25, 1.6), clock=('clock', 23, 1.7), chat=('chat', 23, 1.7), shop=('shop', 27, 1.4), car=('car', 27, 1.4),
                swap=('swap', 26, 1.4), carsmall=('car', 15, 1.6), carrow=('car', 26, 1.5), toast=('check', 17, 3))
    out = {k: icon(*v) for k, v in rows.items()}
    out.update({'p-' + k: icon(v, 23, 1.6) for k, v in OF_PROFESSION.items()})
    return out


def number(code, pattern, digits):
    return f'+{code} ' + re.sub('#', lambda m, it=iter(digits): next(it), pattern)


def build(folder):
    data = json.loads(read(folder, 'data.json'))
    words = strings()
    regions = {r['code']: r for r in json.loads(read(APP, 'Resources', 'Regions', 'regions.json'))}
    native = {loc: found(r'var nativeName: String.*?case \.%s: "([^"]+)"' % case, 'Models', 'Locale', 'AppLocalization.swift') for loc, case in (('pt-BR', 'ptBR'), ('en', 'en'))}
    phones = {'BR': number('55', regions['BR']['phonePatterns']['11'], '11987654321'), 'US': number('1', regions['US']['phonePatterns']['10'], '2125550143')}
    live = dict(
        screens=SCREENS, ui=data['ui'], text=words, professions=professions(data), twins=twins(data), icons=icons(),
        lands={c: {l: data['countryForms'][c][l]['name'] for l in LANGS} for c, _ in COUNTRIES},
        countries=[dict(code=c, lang=loc, native=native[regions[c]['defaultLocalization']], currency=regions[c]['defaultCurrency'], phone=phones[c]) for c, loc in COUNTRIES],
        minutes=[int(n) for n in re.findall(r'\d+', found(r'durationOptions = \[(.*?)\]', 'Screens', 'Onboarding', 'Support', 'OnboardingRules.swift'))],
        weeks=[int(n) for n in re.findall(r'\d+', found(r'followUpWeekOptions = \[(.*?)\]', 'Screens', 'Onboarding', 'Support', 'OnboardingRules.swift'))],
        draft=dict(minutes=int(found(r'minutes: Int = (\d+)', 'Screens', 'Onboarding', 'Support', 'DraftService.swift')), weeks=int(found(r'followUpWeeks: Int\? = (\d+)', 'Screens', 'Onboarding', 'Support', 'DraftService.swift'))),
        travel=int(found(r'travelMinutes = (\d+)', 'Models', 'Agenda', 'TimeBetweenClients.swift')),
        host=found(r'webBaseURL: URL\(string: "https://([^"]+)"', 'Models', 'Booking', 'ServerConfig.swift'),
        states={}, pairs={})
    return dict(boards(data, words, live), data=live, sprite='<svg width="0" height="0" style="position:absolute" aria-hidden="true">' + ''.join(
        f'<symbol id="i-lv-{k}" viewBox="0 0 24 24">{v}</symbol>' for k, v in ICONS.items()) + '</svg>\n')


def boards(data, words, live):
    pt, ui = words['pt-BR'], data['ui']
    rows, templates, order, parent = {}, [], [], {}

    def board(code, screen, title, note, tag, of='', label='', up='', state=None):
        rows[code] = dict(t=title, n=note, tag=tag)
        if of:
            rows[code].update(of=of, label=label)
        if state is not None:
            live['states'][code] = dict(state, screen=screen)
        sheet = screen in ('edit', 'new')
        templates.append((code, f'<lv-screen class="phn lv{" sh" if sheet else ""}" data-code="{code}">' + ('<div class="sheet lv-sheet"></div>' if sheet else '') + '</lv-screen>'))
        order.append(code)
        if up:
            parent[code] = up

    board('15A', 'place', pt['onb.workplace.title'], 'A tela de hoje. No protótipo, a lista de países tem só Brasil e Estados Unidos.', 'same', up='EN-05')
    board('15B', 'country', pt['onb.workplace.country'], 'O país decide quais serviços o app sugere.', 'same', up='15A')
    board('15C', 'profession', pt['onb.profession.title'], 'A tela de hoje. Escolha uma ou mais.', 'same', up='15A')
    board('15D', 'services', ui['title']['pt-BR'], 'No lugar de "Seu primeiro serviço": seis sugestões por profissão. Tocar marca ou desmarca. O lápis muda nome, tempo e preço.', 'proposta', up='15C')
    board('15E', 'edit', ui['editTitle']['pt-BR'], 'A mesma folha de "Novo serviço", já preenchida. "Restaurar sugestão" só aparece se algo mudou.', 'nova', up='15D')
    board('15F', 'new', pt['onb.service.title'], 'A folha de hoje. Também serve para editar.', 'same', up='15D')
    board('15G', 'ready', pt['onb.ready.title'], 'A tela de hoje, com o número de serviços escolhidos.', 'same', up='15D')
    main = list(order)
    board('15H', 'services', 'Nenhum escolhido', 'Continuar fica desligado e uma linha diz por quê.', 'proposta', '15D', 'Nenhum escolhido', '15C', dict(kind='none', profs=['esthetician']))
    board('15I', 'services', 'Três profissões', 'Um título por profissão. Quando duas têm um serviço com o mesmo nome, um deles ganha outro nome.', 'proposta', '15D', 'Três profissões', '15C', dict(kind='list', profs=['hair', 'barber', 'nail']))
    board('15J', 'services', 'Serviço editado', 'Tempo e preço mudados por ela.', 'proposta', '15D', 'Serviço editado', '15C', dict(kind='edited', profs=['esthetician']))
    board('15K', 'services', 'Serviço criado por ela', 'Fica no topo da lista. O lápis edita; excluir está dentro da folha.', 'proposta', '15D', 'Serviço criado por ela', '15C', dict(kind='own', profs=['esthetician']))
    board('15L', 'services', 'País trocado', 'A lista muda. O que ela criou ou editou continua, com nome e tempo. O preço é apagado: outra moeda, outro preço.', 'proposta', '15D', 'País trocado', '15C', dict(kind='country', profs=['esthetician']))
    board('15M', 'services', 'Modo escuro', 'A mesma tela com o iPhone no modo escuro. Siga o fluxo: ele continua escuro.', 'proposta', '15D', 'Modo escuro', '15C', dict(kind='list', profs=['esthetician'], dark=True))
    board('15N', 'services', 'Letra maior', 'A mesma tela com a maior letra do iPhone. Siga o fluxo: ele continua assim.', 'proposta', '15D', 'Letra maior', '15C', dict(kind='list', profs=['esthetician'], big=True))
    states = order[len(main):]
    lists = {}
    for country, lang in COUNTRIES:
        lists[country] = []
        for i, p in enumerate(data['professions'], 1):
            code = f'15{country}{i}'
            where = 'Lista do Brasil, em português.' if country == 'BR' else 'Lista dos Estados Unidos, em inglês.'
            board(code, 'services', p['name'][lang], where, 'proposta', '15D', p['name'][lang], '15C', dict(kind='list', profs=[p['id']], lang=lang))
            lists[country].append(code)
    for a, b in zip(lists['BR'], lists['US']):
        live['pairs'].update({a: b, b: a})
    replaces = {'EN-08': '15A', 'EN-09': '15A', 'EN-10': '15A', 'EN-43': '15A', 'EN-42': '15B', 'EN-11': '15C', 'EN-12': '15D', 'EN-44': '15D',
                'EN-45': '15D', 'EN-48': '15D', 'EN-13': '15F', 'EN-46': '15F', 'EN-47': '15F', 'EN-14': '15G'}
    name = 'Onboarding: seus serviços'
    groups = [dict(title=name, codes=main + states, new=True), dict(title='Onboarding: as 9 listas em português', codes=lists['BR'], new=True),
              dict(title='Onboarding: as 9 listas em inglês', codes=lists['US'], new=True)]
    paths = [dict(title=name, steps=['15A', '15C', '15D', '15G'], new=True), dict(title='Onboarding: as 9 listas em português', steps=lists['BR'], new=True),
             dict(title='Onboarding: as 9 listas em inglês', steps=lists['US'], new=True)]
    return dict(boards=rows, templates=templates, replaces=replaces, parent=parent, groups=groups, paths=paths)
