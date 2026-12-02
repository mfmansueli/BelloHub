// The onboarding as a working flow inside the prototype's phone: where, what, her services, the sheet, ready.
// Every word comes from flow.py (data.json and the app's own files); none is written here, except outside the phone.
window.Live = (() => {
  const L = JSON.parse(document.getElementById('lv-data').textContent);
  const PROF = Object.fromEntries(L.professions.map((p) => [p.id, p]));
  const LAND = Object.fromEntries(L.countries.map((c) => [c.code, c]));
  const EASE = 'cubic-bezier(.22,1,.36,1)', SPRING = 'cubic-bezier(.30,1.25,.50,1)';
  const STEPS = ['place', 'profession', 'services', 'ready'], CODE = Object.fromEntries(Object.entries(L.screens).map(([c, s]) => [s, c]));
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const esc = (x) => String(x).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
  const fold = (x) => x.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase().replace(/\s+/g, ' ').trim();
  const screenOf = (code) => L.states[code]?.screen ?? L.screens[code];
  let api = null, lang = 'pt-BR', bar = null, last = [], timer = 0, dragged = 0, count = 0;

  // ----- words -----
  const fill = (text, ...args) => { let i = 0; return text.replace(/%(?:(\d)\$)?(?:lld|@|d)/g, (_, n) => args[n ? n - 1 : i++]); };
  const plural = (forms, n) => (typeof forms === 'string' ? forms : n === 1 ? forms.one : forms.other);
  const T = (s, key, ...args) => fill(plural(L.text[s.lang][key], args[0]), ...args);
  const U = (s, key) => L.ui[key][s.lang];
  const landName = (code, l) => new Intl.DisplayNames([l], { type: 'region' }).of(code);
  const inCountry = (s, key) => L.ui[key].template[s.lang].replace('{country}', L.lands[s.country][s.lang]);
  const unit = (s, n, u) => new Intl.NumberFormat(s.lang, { style: 'unit', unit: u, unitDisplay: 'short' }).format(n);
  const mins = (s, n) => unit(s, n, 'minute');
  const weeks = (s, n) => (n ? unit(s, n, 'week') : T(s, 'choice.none'));
  const money = (s, n) => new Intl.NumberFormat(s.lang, { style: 'currency', currency: LAND[s.country].currency }).format(n);
  const chosenText = (s, n) => fill(n === 1 ? L.ui.chosen.one?.[s.lang] ?? U(s, 'chosen') : U(s, 'chosen'), n);
  function price(s, text) {                              // a typed price: a number, null (empty) or NaN (not a price)
    const clean = text.replace(/[^\d.,-]/g, '');
    if (!text.trim()) return null;
    const plain = s.lang === 'en' ? clean.replace(/,/g, '') : clean.replace(/\./g, '').replace(',', '.');
    return /^\d+(\.\d{0,2})?$/.test(plain) ? Number(plain) : NaN;
  }

  // ----- what she has so far, one for each language -----
  const start = (l) => ({ lang: l, country: L.countries.find((c) => c.lang === l).code, mode: 'studio', area: '', profs: [], picked: new Set(), edits: [], own: [], dark: false, big: false, scroll: {}, toast: null, draft: null });
  const all = Object.fromEntries(['pt-BR', 'en'].map((l) => [l, start(l)]));
  const now = () => all[lang];
  const base = (p, country, row) => ({ name: row.name, category: p.category[country], price: null, minutes: row.minutes, weeks: p.weeks, photos: p.photos, aftercare: true });

  /** Her professions' suggestions. A name two of them share is told apart (twins); any other text is one row. */
  function sections(s) {
    const seen = new Map();
    return s.profs.map((id) => {
      const items = [];
      for (let row of PROF[id].lists[s.country]) {
        const twin = L.twins.find((x) => x.country === s.country && x.who === id && fold(x.name) === fold(row.name) && x.professions.every((y) => s.profs.includes(y)));
        if (twin) row = { ...row, name: twin.reads };
        const first = seen.get(fold(row.name));
        if (first) { first.concepts.push(row.concept); continue; }
        const item = { concepts: [row.concept], base: base(PROF[id], s.country, row) };
        seen.set(fold(row.name), item);
        items.push(item);
      }
      return { prof: PROF[id], items };
    });
  }
  const editOf = (s, item) => s.edits.find((e) => item.concepts.some((c) => e.concepts.includes(c)));
  const isOn = (s, item) => editOf(s, item)?.on ?? item.concepts.some((c) => s.picked.has(c));
  const valuesOf = (s, item) => editOf(s, item)?.values ?? item.base;
  const same = (a, b) => ['name', 'category', 'price', 'minutes', 'weeks', 'photos', 'aftercare'].every((k) => (a[k] ?? '') === (b[k] ?? ''));
  /** Edited suggestions that are no longer in the list (other country, profession taken off): they stay, as hers. */
  function kept(s) { const here = new Set(sections(s).flatMap((x) => x.items.flatMap((i) => i.concepts))); return s.edits.filter((e) => !e.concepts.some((c) => here.has(c))); }
  const total = (s) => s.own.filter((o) => o.on).length + kept(s).filter((e) => e.on).length + sections(s).flatMap((x) => x.items).filter((i) => isOn(s, i)).length;
  const snap = (s) => ({ profs: [...s.profs], picked: new Set(s.picked), edits: s.edits.map((e) => ({ ...e, values: { ...e.values } })), own: s.own.map((o) => ({ ...o, values: { ...o.values } })) });
  /** A row she edited without renaming it takes the name its suggestion has now. */
  function rename(s) { for (const item of sections(s).flatMap((x) => x.items)) { const e = editOf(s, item); if (e && !e.named) e.values.name = item.base.name; } }
  function addProf(s, id) { s.profs.push(id); for (const c of PROF[id].pre[s.country]) s.picked.add(c); rename(s); }
  function dropProf(s, id) {
    const before = snap(s), was = total(s);
    s.profs = s.profs.filter((x) => x !== id);
    rename(s);
    const here = new Set(sections(s).flatMap((x) => x.items.flatMap((i) => i.concepts)));
    s.picked = new Set([...s.picked].filter((c) => here.has(c)));
    if (total(s) < was) toast(s, T(s, 'toast.onboarding.servicesTakenOff'), () => Object.assign(s, before));
  }
  function setCountry(s, code) {
    if (code === s.country) return;
    s.country = code;
    for (const x of [...s.own, ...s.edits]) x.values.price = null;      // a price in one currency is not a price in the other
    for (const e of s.edits) e.named = true;                            // her rows keep the names she has seen
    if (!s.profs.length) return;
    s.picked = new Set(s.profs.flatMap((id) => PROF[id].pre[code]));
    for (const item of sections(s).flatMap((x) => x.items)) {            // without its price it may be the suggestion again
      const e = editOf(s, item);
      if (!e || !same(e.values, item.base)) continue;
      s.edits = s.edits.filter((x) => x !== e);
      for (const c of item.concepts) if (e.on) s.picked.add(c); else s.picked.delete(c);
    }
    s.scroll = {};
    toast(s, inCountry(s, 'countryChanged'));
  }
  const fromItem = (item, s) => ({ kind: 'edit', concepts: item.concepts, base: item.base, values: { ...valuesOf(s, item) } });
  const newDraft = () => ({ kind: 'new', base: null, values: { name: '', category: '', price: null, minutes: L.draft.minutes, weeks: L.draft.weeks, photos: true, aftercare: true } });
  function store(s, d, values) {                         // Save in the sheet
    if (d.kind === 'new') { s.own.unshift({ id: 'own' + ++count, on: true, values }); s.scroll.services = 0; return; }
    if (d.own) { s.own.find((o) => o.id === d.own).values = values; return; }
    const edit = s.edits.find((e) => e.concepts.some((c) => d.concepts.includes(c)));
    if (!d.gone && same(values, d.base)) {
      if (edit?.on) for (const c of d.concepts) s.picked.add(c);
      s.edits = s.edits.filter((e) => e !== edit);
    } else if (edit) Object.assign(edit, { values, named: edit.named || d.gone || values.name !== d.base.name });
    else s.edits.push({ id: 'e' + ++count, concepts: d.concepts, on: true, values, named: values.name !== d.base.name });
  }
  function remove(s, d) {
    const before = snap(s);
    if (d.own) s.own = s.own.filter((o) => o.id !== d.own); else s.edits = s.edits.filter((e) => !e.concepts.some((c) => d.concepts.includes(c)));
    toast(s, T(s, 'toast.onboarding.serviceRemoved'), () => Object.assign(s, before));
  }
  const firstOn = (s) => { const items = sections(s).flatMap((x) => x.items); return items.find((i) => isOn(s, i)) ?? items[0]; };

  /** The ready-made states of the list of screens. */
  function state(code, l) {
    const p = L.states[code], s = start(p.lang ?? l);
    s.dark = Boolean(p.dark);
    s.big = Boolean(p.big);
    for (const id of p.profs) addProf(s, id);
    if (p.kind === 'none') s.picked.clear();
    if (p.kind === 'edited' || p.kind === 'country') {
      const item = firstOn(s), more = L.minutes.find((m) => m > item.base.minutes);
      store(s, fromItem(item, s), { ...item.base, minutes: more, price: 150 });
    }
    if (p.kind === 'own' || p.kind === 'country') {
      const p2 = PROF.massage, row = p2.lists[s.country][0];
      store(s, newDraft(), { ...newDraft().values, name: row.name, category: p2.category[s.country], minutes: row.minutes, price: 120 });
    }
    if (p.kind === 'country') { setCountry(s, L.countries.find((c) => c.code !== s.country).code); s.toast.stays = true; }
    return s;
  }
  function sample(code) {                                // a small picture in the grid of all the screens
    const s = L.states[code] ? state(code, 'pt-BR') : start('pt-BR');
    if (!s.profs.length && !['15A', '15B'].includes(code)) addProf(s, L.professions[0].id);
    if (screenOf(code) === 'edit') s.draft = fromItem(firstOn(s), s);
    if (screenOf(code) === 'new') s.draft = newDraft();
    return s;
  }

  // ----- drawing -----
  const I = (name) => L.icons[name];
  const act = (what, id) => ` data-do="${what}"${id === undefined ? '' : ` data-id="${esc(id)}"`}`;
  const btn = (cls, what, inner, more = '') => `<button type="button" class="${cls}"${act(what)}${more}>${inner}</button>`;
  const status = '<div class="lv-st" aria-hidden="true"><span>22:51</span><svg width="96" height="18" viewBox="0 0 84 16" fill="currentColor"><g opacity=".3"><circle cx="4" cy="9" r="2.200"/><circle cx="10.500" cy="9" r="2.200"/><circle cx="17" cy="9" r="2.200"/><circle cx="23.500" cy="9" r="2.200"/></g><path d="M41.500 2.500c3 0 5.800 1.100 7.900 3.100l-1.500 1.600a9.300 9.300 0 00-12.800 0l-1.500-1.600a11.400 11.400 0 017.900-3.100zm0 4c2 0 3.800.8 5.100 2l-1.500 1.600a5.200 5.200 0 00-7.200 0l-1.500-1.600a7.400 7.400 0 015.100-2zm0 4c1 0 1.800.4 2.400 1l-2.400 2.500-2.400-2.500c.6-.6 1.400-1 2.400-1z"/><rect x="56.500" y="2.500" width="23" height="12" rx="3.800" fill="none" stroke="currentColor" opacity=".4"/><rect x="58" y="4" width="20" height="9" rx="2.500"/><path d="M81 6.500v4c.9-.3 1.500-1.100 1.500-2s-.6-1.700-1.500-2z" opacity=".5"/></svg></div>';
  const check = (ring) => `<span class="lv-ck${ring ? ' ring' : ''}" aria-hidden="true">${I('check')}</span>`;

  function step(s, n, title, sub, body, foot) {
    const steps = n ? `<div class="lv-pr" role="img" aria-label="${esc(T(s, 'common.stepProgress', n, 4))}">${[1, 2, 3, 4].map((i) => `<i class="${i <= n ? 'on' : ''}"></i>`).join('')}</div>` : '';
    const seal = n ? '' : `<div class="lv-okc" aria-hidden="true">${I('seal')}</div>`;
    return `${status}<div class="lv-hd">${btn('lv-round', 'back', I('back'), ` aria-label="${esc(T(s, 'common.back'))}"`)}${steps}</div>
      <div class="lv-main"><div class="lv-scroll" data-scroll><div>${seal}<h3 class="lv-title">${esc(title).replace(/(Bello) (Hub)/, '$1&nbsp;$2')}</h3><p class="lv-sub">${esc(sub)}</p></div>${body}</div>${foot}</div>`;
  }
  const foot = (text, off, line) => `<div class="lv-bot${line ? ' cnt' : ''}">${line ?? ''}${btn('lv-btn pri', 'next', esc(text), off ? ' disabled' : '')}</div>`;

  const draw = {
    place(s) {
      const land = btn('lv-link', 'country', `<b>${esc(T(s, 'onb.workplace.country'))}</b><em>${esc(landName(s.country, s.lang))}</em>${I('forward')}`);
      const modes = [['studio', 'shop'], ['clientHomes', 'car'], ['both', 'swap']].map(([m, icon]) => `<button type="button" role="radio" aria-checked="${s.mode === m}" class="lv-choice${s.mode === m ? ' on' : ''}"${act('mode', m)} data-k="${m}"><span class="lv-ic" aria-hidden="true">${I(icon)}</span><span class="lv-tx"><b>${esc(T(s, 'workplaceMode.' + m))}</b><span>${esc(T(s, 'workplaceMode.' + m + '.detail'))}</span></span>${check()}</button>`).join('');
      const address = s.mode === 'clientHomes' ? '' : `<div data-k="address"><p class="lv-lab">${esc(T(s, 'workplace.address.optional'))}</p>${btn('lv-box', 'address', `${I('search')}<span>${esc(T(s, 'workplace.address.search'))}</span>`)}<p class="lv-note">${I('lock')}<span>${esc(T(s, 'workplace.address.note'))}</span></p></div>`;
      const area = s.mode === 'studio' ? '' : `<div data-k="area"><label class="lv-lab" style="display:block" for="lv-area">${esc(T(s, 'workplace.area.optional'))}</label><input id="lv-area" class="lv-box" data-do="field" data-field="area" maxlength="80" autocomplete="off" value="${esc(s.area)}" placeholder="${esc(T(s, 'workplace.area.prompt'))}"><p class="lv-note">${I('carsmall')}<span>${esc(T(s, 'workplace.area.travel', L.travel))}</span></p></div>`;
      return step(s, 2, T(s, 'onb.workplace.title'), T(s, 'onb.workplace.subtitle'), `<div class="lv-list w16"><div class="lv-card">${land}</div><div class="lv-list" role="radiogroup">${modes}</div>${address}${area}</div>`, foot(T(s, 'onb.continue')));
    },
    profession(s) {
      const tiles = L.professions.map((p) => `<button type="button" role="checkbox" aria-checked="${s.profs.includes(p.id)}" class="lv-tile${s.profs.includes(p.id) ? ' on' : ''}"${act('prof', p.id)} data-k="${p.id}"><span><i aria-hidden="true">${I('p-' + p.id)}</i>${check()}</span><b>${esc(p.name[s.lang]).replace(/ [/]/g, '&nbsp;/')}</b></button>`).join('');
      return step(s, 3, T(s, 'onb.profession.title'), T(s, 'onb.profession.subtitle'), `<div class="lv-grid">${tiles}</div>`, foot(T(s, 'onb.continue'), !s.profs.length));
    },
    services(s) {
      const row = (key, what, id, on, v, hers) => {
        const sub = [hers && `<em>${esc(U(s, 'yours'))}</em>`, v.price !== null && `<span data-price>${esc(money(s, v.price))}</span>`, `<span data-min>${esc(mins(s, v.minutes))}</span>`].filter(Boolean).join('<i class="sep"> · </i>');
        return `<div class="lv-row${on ? ' on' : ''}" data-k="${esc(key)}"><button type="button" role="checkbox" aria-checked="${on}" class="lv-pick"${act('pick', id)} data-what="${what}">${check(true)}<span class="lv-tx"><b>${esc(v.name)}</b><span class="lv-meta">${sub}</span></span></button><button type="button" class="lv-pen"${act('pen', id)} data-what="${what}" aria-label="${esc(U(s, 'edit') + ', ' + v.name)}"${on ? '' : ' tabindex="-1" aria-hidden="true"'}>${I('pen')}</button></div>`;
      };
      const mine = [...s.own.map((o) => row(o.id, 'own', o.id, o.on, o.values, true)), ...kept(s).map((e) => row(e.id, 'kept', e.id, e.on, e.values, true))];
      const parts = sections(s), many = parts.filter((x) => x.items.length).length > 1 || s.profs.length > 1;
      const n = total(s), line = `<p class="lv-count${n ? '' : ' warn'}" role="status">${esc(n ? chosenText(s, n) : U(s, 'needOne'))}</p>`;
      const body = (mine.length ? `<div class="lv-list" data-k="mine">${mine.join('')}</div>` : '') + parts.map(({ prof, items }) => (items.length ? `<section data-k="${prof.id}" data-prof="${prof.id}">${many ? `<h4 class="lv-sec">${esc(prof.name[s.lang])}</h4>` : ''}<div class="lv-list">${items.map((i) => row(i.concepts[0], 'item', i.concepts[0], isOn(s, i), valuesOf(s, i))).join('')}</div></section>` : '')).join('') + btn('lv-btn sec', 'add', I('plus') + `<span>${esc(U(s, 'addOwn'))}</span>`, ' data-k="add"') + (s.big ? line : '');
      return step(s, 4, U(s, 'title'), inCountry(s, 'subtitle'), body, foot(T(s, 'onb.continue'), !n, s.big ? '' : line));
    },
    ready(s) {
      const homes = s.mode === 'clientHomes', name = fold(T(s, 'onb.about.namePrompt')).replace(/ /g, '-'), n = total(s);
      const day = (d) => new Intl.DateTimeFormat(s.lang, { weekday: 'short', timeZone: 'UTC' }).format(new Date(Date.UTC(2026, 10, d))), hour = (h) => new Intl.DateTimeFormat(s.lang, { hour: s.lang === 'en' ? 'numeric' : '2-digit', minute: '2-digit', timeZone: 'UTC', hour12: s.lang === 'en' }).format(new Date(Date.UTC(2026, 10, 2, h)));
      const row = (what, icon, title, value, chip, done) => {
        const inner = `<span class="lv-ic" aria-hidden="true">${I(icon)}</span><span class="lv-tx"><b>${esc(title)}</b>${value}${chip}</span>${done ? I('done') : ''}${what ? `<span class="fw" aria-hidden="true">${I('forward')}</span>` : ''}`;
        return what ? btn('lv-rd', what, inner) : `<div class="lv-rd">${inner}</div>`;
      };
      const text = (x, q) => `<span${q ? ' class="q"' : ''}>${esc(x)}</span>`, chip = (x, w) => `<span class="lv-chip${w ? ' w' : ''}"><i></i>${esc(x)}</span>`;
      const rows = row('link', 'chain', T(s, 'readiness.link'), text(L.host + '/' + name), '', true)
        + row('toplace', homes ? 'carrow' : 'pin', T(s, 'readiness.place'), text(T(s, 'readiness.place.hint.' + s.mode), true), chip(T(s, 'checklist.optional')), false)
        + row('toservices', 'cut', T(s, 'readiness.services'), text(T(s, 'readiness.services.count', n)), '', true)
        + row('', 'clock', T(s, 'readiness.hours'), text(fill(T(s, 'availability.summary.days', day(2), day(6))) + ' · ' + hour(9) + '–' + hour(18)) + text(T(s, 'readiness.hours.suggested'), true), chip(T(s, 'checklist.check'), true), false)
        + row('towhats', 'chat', T(s, 'clientWhatsApp.title'), text(LAND[s.country].phone), '', true);
      return step(s, 0, T(s, 'onb.ready.title'), T(s, 'onb.ready.almost'), `<div class="lv-card lv-rows">${rows}</div>`, foot(T(s, 'onb.ready.go')));
    },
    country(s) {
      const rows = L.countries.map((c) => `<button type="button" role="radio" aria-checked="${c.code === s.country}" class="lv-opt${c.code === s.country ? ' on' : ''}"${act('land', c.code)}><span class="lv-tx"><b>${esc(landName(c.code, s.lang))}</b><span>${esc(c.native)} · ${c.currency}</span></span>${c.code === s.country ? I('check') : ''}</button>`).join('');
      return `${status}<div class="lv-nav">${btn('lv-round', 'back', I('back'), ` aria-label="${esc(T(s, 'common.back'))}"`)}<span>${esc(T(s, 'onb.workplace.country'))}</span></div><div class="lv-main" style="top:112px"><div class="lv-scroll" data-scroll style="padding:16px"><div class="lv-card" role="radiogroup">${rows}</div></div></div>`;
    },
    sheet(s) {
      const d = s.draft, v = d.values, isNew = d.kind === 'new', typed = d.typed ?? (v.price === null ? '' : money(s, v.price)), bad = Number.isNaN(price(s, typed));
      const field = (key, label, value, more) => `<label class="lv-fr"><span>${esc(label)}</span>${more ? `<input class="lv-f end${bad ? ' bad' : ''}" data-do="field" data-field="${key}" autocomplete="off" value="${esc(value)}"${more}>` : `<textarea class="lv-f" rows="1" data-do="field" data-field="${key}" autocomplete="off">${esc(value)}</textarea>`}</label>`;
      const toggle = (key, title, hint) => `<button type="button" role="switch" aria-checked="${v[key]}" class="lv-tog${v[key] ? ' on' : ''}"${act('toggle', key)}><span class="lv-tx"><b>${esc(title)}</b><span>${esc(hint)}</span></span><span class="lv-sw"></span></button>`;
      const changed = d.base && !d.gone && !same({ ...v, price: price(s, typed) }, d.base);
      const off = !v.name.trim() || bad;
      const tail = changed ? btn('lv-btn sec', 'restore', esc(U(s, 'restore')), ' data-k="restore"') : d.own || d.gone ? btn('lv-btn sec des', 'remove', esc(U(s, 'remove')), ' data-k="remove"') : '';
      return `<div class="lv-sh"><span>${esc(isNew ? T(s, 'onb.service.title') : U(s, 'editTitle'))}</span>${btn('lv-round', 'dismiss', I('x'), ` aria-label="${esc(T(s, isNew ? 'common.cancel' : 'common.close'))}"`)}</div>
        <div class="lv-main"><div class="lv-scroll" data-scroll>
        <div class="lv-card">${field('name', T(s, 'onb.service.name'), v.name)}${field('category', T(s, 'onb.service.category'), v.category)}${field('price', T(s, 'onb.service.price'), typed, ` inputmode="decimal" placeholder="${esc(T(s, 'onb.service.pricePrompt'))}"`)}${btn('lv-menurow fr', 'minutes', `<b><span>${esc(T(s, 'onb.service.duration'))}</span><span class="val">${esc(mins(s, v.minutes))}</span></b>${I('updown')}`)}</div>
        <div><div class="lv-card">${btn('lv-menurow', 'weeks', `<b>${esc(T(s, 'onb.service.followUp'))}</b><em>${esc(weeks(s, v.weeks))}</em>${I('updown')}`)}</div><p class="lv-note">${esc(T(s, 'onb.service.followUpHint'))}</p></div>
        <div class="lv-card">${toggle('photos', T(s, 'onb.service.photos'), T(s, 'onb.service.photosHint'))}${toggle('aftercare', T(s, 'onb.service.aftercare'), T(s, 'onb.service.aftercareHint'))}</div>${tail}
        </div><div class="lv-bot">${btn('lv-btn pri', 'save', esc(isNew ? T(s, 'onb.service.add') : U(s, 'save')), off ? ' disabled' : '')}</div></div>`;
    },
  };
  draw.edit = draw.new = draw.sheet;

  // Changes only what is different, so a check, a switch or a field in use moves by itself.
  function morph(from, to) {
    for (const a of [...from.attributes]) if (!to.hasAttribute(a.name) && a.name !== 'style') from.removeAttribute(a.name);
    for (const a of to.attributes) if (from.getAttribute(a.name) !== a.value) from.setAttribute(a.name, a.value);
    if (from.nodeName === 'INPUT' || from.nodeName === 'TEXTAREA') { if (from !== document.activeElement && from.value !== to.value) from.value = to.value; return; }
    const keyed = new Map([...from.children].filter((n) => n.dataset?.k).map((n) => [n.dataset.k, n]));
    let at = from.firstChild;
    for (const n of [...to.childNodes]) {
      let old = n.dataset?.k ? keyed.get(n.dataset.k) : at;
      if (old && old !== at) from.insertBefore(old, at);
      if (old && old.nodeName === n.nodeName && (old.dataset?.k ?? '') === (n.dataset?.k ?? '')) {
        at = old.nextSibling;
        if (n.nodeType === 3) { if (old.nodeValue !== n.nodeValue) old.nodeValue = n.nodeValue; } else if (n.nodeName === 'svg') { if (old.outerHTML !== n.outerHTML) old.replaceWith(n); } else morph(old, n);
      } else from.insertBefore(n, at);
    }
    while (at) { const gone = at; at = at.nextSibling; gone.remove(); }
  }
  function render(el) {
    const s = el.s, kind = screenOf(el.dataset.code), view = el.view;
    el.lang = s.lang;
    for (const [name, on] of [['dark', s.dark], ['big', s.big]]) el.classList.toggle(name, on);
    const next = view.cloneNode(false);
    next.innerHTML = draw[kind](s);
    if (view.firstChild) morph(view, next); else view.replaceChildren(...next.childNodes);
    for (const f of view.querySelectorAll('textarea')) { f.style.height = 'auto'; f.style.height = f.scrollHeight + 'px'; }   // a long name wraps, it is never cut
  }
  const screens = () => [...document.querySelectorAll('.pl-phone lv-screen')];
  const top = () => screens().filter((n) => !n.closest('[data-gone]')).pop();
  const again = () => { for (const n of screens()) render(n); };

  // ----- the notice at the top, as in the app -----
  function toast(s, text, undo) { s.toast = { text, undo, id: ++count }; }
  function showToast(el, calmly) {
    const t = el.s.toast, over = el.over;
    const old = over.querySelector('.lv-toast');
    if (old?.dataset.id === String(t?.id)) return;
    old?.remove();
    if (!t) return;
    const box = document.createElement('div');
    box.className = 'lv-toast';
    box.setAttribute('role', 'status');
    box.dataset.do = 'toast';
    box.dataset.id = t.id;
    box.innerHTML = `<i aria-hidden="true">${I('toast')}</i><span>${esc(t.text)}</span>${t.undo ? `<button type="button" data-do="undo"><b>${esc(T(el.s, 'toast.action.undo'))}</b></button>` : ''}`;
    over.append(box);
    t.seen = true;
    if (!calmly && !calm.matches) box.animate([{ opacity: 0, transform: 'translateY(-24px) scale(.96)' }, { opacity: 1, transform: 'none' }], { duration: 420, easing: SPRING });
    if (!el.closest('.pl-phone') || t.stays) return;
    clearTimeout(timer);
    timer = setTimeout(() => hideToast(el.s), 4000);
  }
  function hideToast(s) {
    clearTimeout(timer);
    s.toast = null;
    for (const box of document.querySelectorAll('.pl-phone .lv-toast')) {
      if (calm.matches) { box.remove(); continue; }
      box.style.pointerEvents = 'none';
      box.animate([{ opacity: 1, transform: 'none' }, { opacity: 0, transform: 'translateY(-16px)' }], { duration: 220, easing: 'ease-in', fill: 'forwards' }).onfinish = () => box.remove();
    }
  }

  // ----- the menus -----
  function openMenu(el, from, rows, chosen, pick) {
    closeMenu(el, true);
    const root = el.getBoundingClientRect(), k = root.width / 402, r = from.getBoundingClientRect(), big = el.classList.contains('big');
    const cover = document.createElement('button');
    Object.assign(cover, { type: 'button', className: 'lv-cover' });
    cover.setAttribute('aria-label', T(el.s, 'common.close'));
    cover.dataset.do = 'uncover';
    const menu = document.createElement('div');
    menu.className = 'lv-menu';
    menu.setAttribute('role', 'menu');
    menu.dataset.scroll = '';
    menu.innerHTML = rows.map(([value, text]) => `<button type="button" role="menuitemradio" aria-checked="${value === chosen}" class="lv-mi"${act('choose', value ?? '')}><i aria-hidden="true">${value === chosen ? I('checkmenu') : ''}</i><span>${esc(text)}</span></button>`).join('');
    el.over.append(cover, menu);
    const w = big ? 330 : 250, h = Math.min(menu.scrollHeight, big ? 640 : 520), y = Math.max(70, Math.min((r.top - root.top) / k, 874 - 20 - h)), x = from.dataset.do === 'minutes' ? 382 - 16 - w : 326 - w;
    Object.assign(menu.style, { left: Math.max(20, x) + 'px', top: y + 'px', height: h + 'px' });
    const at = menu.querySelector('[aria-checked=true]');
    if (at && at.offsetTop + at.offsetHeight > h) menu.scrollTop = at.offsetTop - h / 2;
    menu.style.transformOrigin = '75% ' + Math.max(0, (r.top - root.top) / k + 28 - y) + 'px';
    el.menu = { menu, cover, pick, rows };
    if (!calm.matches) menu.animate([{ transform: 'scale(.22)', opacity: 0 }, { opacity: 1, offset: .3 }, { transform: 'none', opacity: 1 }], { duration: 520, easing: SPRING });
    at?.focus({ preventScroll: true });
  }
  function closeMenu(el, quick) {
    const m = el.menu;
    if (!m) return;
    el.menu = null;
    m.cover.remove();
    if (quick || calm.matches) { m.menu.remove(); return; }
    m.menu.style.pointerEvents = 'none';
    m.menu.animate([{ transform: 'none', opacity: 1 }, { transform: 'scale(.35)', opacity: 0 }], { duration: 260, easing: 'ease-in', fill: 'forwards' }).onfinish = () => m.menu.remove();
  }

  // ----- what each tap does -----
  const onlyPicture = (s, code, how) => { if (s.lang === 'pt-BR') api.go(code, how); else api.tell('Esta foto existe só em português.'); };
  const toStep = (screen) => { const there = [...api.stack()].reverse().find((e) => screenOf(api.shown(e.code)) === screen); api.go(there ? there.code : CODE[screen], 'none'); };
  const find = (s, what, id) => (what === 'own' ? s.own.find((o) => o.id === id) : what === 'kept' ? s.edits.find((e) => e.id === id) : sections(s).flatMap((x) => x.items).find((i) => i.concepts[0] === id));
  const doing = {
    back() { api.go('back'); },
    next(s, el) { const i = STEPS.indexOf(screenOf(el.dataset.code)); if (i === 3) api.go('tab:0'); else toStep(STEPS[i + 1]); },
    country() { api.go(CODE.country, 'push'); },
    land(s, el, b) { setCountry(s, b.dataset.id); render(el); setTimeout(() => api.go('back'), calm.matches ? 0 : 140); },
    mode(s, el, b) {
      s.mode = b.dataset.id;
      render(el);
      for (const n of el.querySelectorAll('[data-k=address],[data-k=area]')) if (!n.seen) { n.seen = true; if (!calm.matches) n.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 280, easing: EASE }); }
    },
    address(s) { onlyPicture(s, 'MA-18', 'sheet'); },
    prof(s, el, b) { if (s.profs.includes(b.dataset.id)) dropProf(s, b.dataset.id); else addProf(s, b.dataset.id); s.scroll.services = 0; render(el); showToast(el); },
    pick(s, el, b) {
      const item = find(s, b.dataset.what, b.dataset.id);
      if (b.dataset.what !== 'item') item.on = !item.on;
      else {
        const edit = editOf(s, item), on = !isOn(s, item);
        if (edit) edit.on = on;
        for (const c of item.concepts) if (on) s.picked.add(c); else s.picked.delete(c);
      }
      render(el);
    },
    pen(s, el, b) {
      const item = find(s, b.dataset.what, b.dataset.id);
      s.draft = b.dataset.what === 'item' ? fromItem(item, s) : b.dataset.what === 'own' ? { kind: 'edit', own: item.id, values: { ...item.values } } : { kind: 'edit', gone: true, concepts: item.concepts, values: { ...item.values } };
      s.ask = true;
      api.go(CODE.edit, 'sheet');
    },
    add(s) { s.draft = newDraft(); s.ask = true; api.go(CODE.new, 'sheet'); },
    dismiss() { api.go('dismiss'); },
    minutes(s, el, b) { const own = s.draft.values.minutes, list = [...new Set([...L.minutes, own])].sort((x, y) => x - y); openMenu(el, b, list.map((m) => [m, mins(s, m)]), own, (m) => { s.draft.values.minutes = m; }); },
    weeks(s, el, b) { const own = s.draft.values.weeks, list = [...new Set([...L.weeks, ...(own ? [own] : [])])].sort((x, y) => x - y); openMenu(el, b, [[null, weeks(s, null)], ...list.map((w) => [w, weeks(s, w)])], own ?? null, (w) => { s.draft.values.weeks = w; }); },
    choose(s, el, b) { const m = el.menu, i = [...m.menu.children].indexOf(b); m.pick(m.rows[i][0]); closeMenu(el); render(el); },
    uncover(s, el) { closeMenu(el); },
    toggle(s, el, b) { s.draft.values[b.dataset.id] = !s.draft.values[b.dataset.id]; render(el); },
    restore(s, el) { s.draft.values = { ...s.draft.base }; s.draft.typed = undefined; document.activeElement?.blur?.(); render(el); },
    save(s) { const d = s.draft; store(s, d, { ...d.values, name: d.values.name.trim(), category: d.values.category.trim(), price: d.typed === undefined ? d.values.price : price(s, d.typed) }); api.go('dismiss'); },
    remove(s) { remove(s, s.draft); api.go('dismiss'); },
    toast(s) { hideToast(s); },
    undo(s) { s.toast?.undo?.(); hideToast(s); again(); },
    link(s) { onlyPicture(s, 'EN-15'); },
    toplace() { toStep('place'); },
    toservices() { toStep('services'); },
    towhats(s) { onlyPicture(s, 'EN-05', 'none'); },
    field() {},
  };

  // ----- scrolling with the mouse, as with a finger -----
  function dragScroll(el, e) {
    const box = e.target.closest('[data-scroll]');
    if (!box) return;
    if (box.scrollTop > 0 || el.menu) e.stopPropagation();    // the sheet only goes down from the top of its list
    if (e.pointerType !== 'mouse' || e.button || e.target.closest('input,textarea')) return;
    cancelAnimationFrame(box.glide);
    const k = el.getBoundingClientRect().width / 402, y0 = e.clientY, at = box.scrollTop;
    let moving = false, trail = [];
    const move = (m) => {
      const dy = (m.clientY - y0) / k;
      if (!moving && Math.abs(dy) < 6) return;
      if (!moving && box.scrollHeight <= box.clientHeight) return;
      moving = true;
      box.scrollTop = at - dy;
      trail.push([performance.now(), m.clientY]);
      trail = trail.slice(-5);
    };
    const up = () => {
      removeEventListener('pointermove', move, true);
      removeEventListener('pointerup', up, true);
      removeEventListener('pointercancel', up, true);
      if (!moving) return;
      dragged = performance.now();
      const a = trail[0], b = trail[trail.length - 1];
      let v = performance.now() - b[0] > 80 ? 0 : (a[1] - b[1]) / k / Math.max(1, b[0] - a[0]), t = performance.now();
      const glide = (n) => { const dt = n - t; t = n; box.scrollTop += v * dt; v *= .996 ** dt; if (Math.abs(v) > .02) box.glide = requestAnimationFrame(glide); };
      box.glide = requestAnimationFrame(glide);
    };
    addEventListener('pointermove', move, true);
    addEventListener('pointerup', up, true);
    addEventListener('pointercancel', up, true);
  }

  // ----- one screen -----
  class Screen extends HTMLElement {
    connectedCallback() {
      if (this.view) { render(this); return; }
      const code = this.dataset.code, kind = screenOf(code), inPhone = Boolean(this.closest('.pl-phone'));
      const move = inPhone ? enter(code, this) : 0;
      this.s = inPhone ? now() : sample(code);
      this.view = this.querySelector(':scope>.sheet') ?? this.appendChild(Object.assign(document.createElement('div'), { className: 'lv-view' }));
      if (this.view.classList.contains('sheet')) this.insertAdjacentHTML('afterbegin', status);
      this.over = this.appendChild(Object.assign(document.createElement('div'), { className: 'lv-over' }));
      render(this);
      if (move === 'back' && this.s.toast && !calm.matches) setTimeout(() => { if (this.isConnected) showToast(this); }, 380); else showToast(this, this.s.toast?.seen);   // after the sheet or the list has gone
      const box = this.view.querySelector('[data-scroll]');
      if (box && this.s.scroll[kind]) box.scrollTop = this.s.scroll[kind];
      if (!inPhone) return;
      if (move === 1 || move === -1) slide(this, move);
      this.addEventListener('scroll', (e) => { if (e.target === box) this.s.scroll[kind] = box.scrollTop; }, true);
      this.addEventListener('pointerdown', (e) => dragScroll(this, e));
      this.addEventListener('click', (e) => { if (performance.now() - dragged < 250) { e.stopPropagation(); e.preventDefault(); } }, true);
      this.addEventListener('click', (e) => {
        const b = e.target.closest('[data-do]');
        if (!b) { if (e.target.closest('label')) e.stopPropagation(); return; }
        e.stopPropagation();
        doing[b.dataset.do](this.s, this, b);
      });
      this.addEventListener('keydown', (e) => { if (e.key === 'Escape' && this.menu) { e.stopPropagation(); closeMenu(this); } if (e.key === 'Enter' && e.target.matches('input,textarea')) { e.preventDefault(); e.target.blur(); } });
      this.addEventListener('input', (e) => {
        const key = e.target.dataset.field, s = this.s;
        if (key === 'area') { s.area = e.target.value; return; }
        if (key === 'price') s.draft.typed = e.target.value; else s.draft.values[key] = e.target.value.replace(/\n/g, ' ');
        render(this);
      });
      this.addEventListener('focusin', (e) => { if (e.target.dataset.field === 'price') { const n = price(this.s, e.target.value); if (n) { e.target.value = String(n).replace('.', this.s.lang === 'en' ? '.' : ','); } } });
      this.addEventListener('focusout', (e) => {
        if (e.target.dataset.field !== 'price' || !this.s.draft) return;
        const n = price(this.s, e.target.value);
        if (!Number.isNaN(n)) { this.s.draft.values.price = n; this.s.draft.typed = undefined; e.target.value = n === null ? '' : money(this.s, n); render(this); }
      });
    }
  }

  /** A screen arrives in the phone. Gives 1 or -1 when it is the next or the last step of the setup. */
  function enter(code, el) {
    const stack = api.stack(), entry = stack[stack.length - 1], kind = screenOf(code);
    if (api.shown(entry.code) !== code) return 0;        // only a look at what is under a sheet
    const opened = !entry.live && !stack[stack.length - 2]?.live, fresh = !entry.live;
    let move = 0;
    if (last.length && stack.length === last.length + 1 && stack[stack.length - 2] === last[last.length - 1] && entry.how === 'none') move = 1;
    if (last.length > stack.length && last[stack.length - 1] === entry) move = last.slice(stack.length).some((e) => e.how === 'none') ? -1 : 'back';
    if (el.closest('.pl-phone').querySelector('.pl-layer[data-gone]')) move = 0;        // the finger already moved it
    last = [...stack];
    for (const e of stack) e.live = true;
    if (fresh && L.states[code]) load(code);
    const s = now();
    if (fresh && opened && !L.states[code]) { s.dark = s.big = false; s.toast = null; }
    if (move === 1 || move === -1) s.scroll = {};
    if (!s.profs.length && ['services', 'edit', 'new', 'ready'].includes(kind) && !L.states[code]) addProf(s, L.professions[0].id);
    if (kind === 'services') s.draft = null;
    if ((kind === 'edit' || kind === 'new') && !s.ask && (fresh || !s.draft)) s.draft = kind === 'new' ? newDraft() : fromItem(firstOn(s), s);
    s.ask = false;
    return move;
  }
  function load(code) {
    const s = state(code, lang);
    lang = s.lang;
    all[lang] = s;
    paint();
  }
  // The setup's own movement (the app's motion.stepTo): the header stays, the step goes by.
  function slide(el, way) {
    const olds = [...document.querySelectorAll('.pl-phone .pl-layer:not([data-gone])')].filter((l) => !l.contains(el)), old = olds.pop()?.querySelector('lv-screen .lv-main'), main = el.view.querySelector('.lv-main');
    if (calm.matches || !main || !old) return;
    const ghost = old.cloneNode(true), at = old.querySelector('[data-scroll]')?.scrollTop ?? 0, o = { duration: 280, easing: EASE };
    ghost.classList.add('lv-ghost');
    ghost.setAttribute('aria-hidden', 'true');
    ghost.inert = true;
    el.over.prepend(ghost);
    ghost.querySelector('[data-scroll]').scrollTop = at;
    ghost.animate([{ transform: 'none', opacity: 1 }, { transform: `translateX(${-100 * way}%)`, opacity: 0 }], { ...o, fill: 'forwards' }).onfinish = () => ghost.remove();
    main.animate([{ transform: `translateX(${100 * way}%)`, opacity: 0 }, { transform: 'none', opacity: 1 }], o);
    const bars = [...el.view.querySelectorAll('.lv-pr i.on')].pop();
    if (way > 0) bars?.animate([{ backgroundColor: getComputedStyle(el).getPropertyValue('--hl') }, {}], { duration: 280, easing: EASE });
  }

  // ----- outside the phone: the two versions, and starting again -----
  const NAMES = { 'pt-BR': 'Português · Brasil', en: 'English · United States' };
  function paint() { for (const b of bar?.querySelectorAll('button') ?? []) b.setAttribute('aria-pressed', String(b.value === lang)); }
  function change(to) {
    if (to === lang) return;
    const stack = api.stack(), entry = stack[stack.length - 1], code = api.shown(entry.code), kind = screenOf(code);
    if (L.pairs[code]) { lang = to; api.open(L.pairs[code]); return; }
    const from = now();
    lang = to;
    if (L.states[code]) load(code);
    else {
      const s = now();
      if (!s.profs.length) for (const id of from.profs) addProf(s, id);
      if (!s.profs.length && kind !== 'place' && kind !== 'country' && kind !== 'profession') addProf(s, L.professions[0].id);
      Object.assign(s, { dark: from.dark, big: from.big, toast: null, scroll: {} });
      if (kind === 'edit') s.draft = fromItem(firstOn(s), s);
      if (kind === 'new') s.draft = newDraft();
    }
    paint();
    for (const el of screens()) { closeMenu(el, true); el.s = now(); el.view.replaceChildren(); render(el); showToast(el, true); }
  }
  function restart() {
    const stack = api.stack(), code = api.shown(stack[stack.length - 1].code);
    if (L.states[code]) { load(code); for (const el of screens()) { el.s = now(); el.view.replaceChildren(); render(el); showToast(el, true); } return; }
    all[lang] = start(lang);
    last = [];
    api.open(CODE.place);
  }
  function outside() {
    const stack = api.stack(), on = Boolean(stack.length && screenOf(api.shown(stack[stack.length - 1].code)));
    bar.hidden = !on;
    if (on && !api.under.querySelector('.lv-again')) {
      const b = Object.assign(document.createElement('button'), { type: 'button', className: 'pl-btn lv-again', textContent: 'Começar de novo' });
      b.addEventListener('click', restart);
      api.under.querySelector('.pl-btn')?.after(b);
    }
    fit();
  }
  function fit() {                                       // the phone gives the switch its room
    if (bar.hidden) { api.phone.style.removeProperty('--s'); return; }
    const stage = api.phone.parentElement, small = innerWidth <= 760, room = stage.clientHeight - (small ? 120 : 96) - bar.offsetHeight - 14, wide = stage.clientWidth - (small ? 28 : 40);
    api.phone.style.setProperty('--s', Math.max(.42, Math.min(1.05, room / 892, wide / 420)).toFixed(4));
  }
  function begin(given) {
    api = given;
    bar = Object.assign(document.createElement('div'), { className: 'lv-bar', hidden: true });
    bar.innerHTML = '<div class="lv-seg" role="group" aria-label="Versão">' + Object.entries(NAMES).map(([l, n]) => `<button type="button" value="${l}" aria-pressed="${l === lang}">${n}</button>`).join('') + '</div>';
    bar.addEventListener('click', (e) => { const b = e.target.closest('button'); if (b) change(b.value); });
    api.phone.before(bar);
    new MutationObserver(outside).observe(api.under, { childList: true });
    addEventListener('resize', fit);
    customElements.define('lv-screen', Screen);
  }
  return { start: begin, look: (flags) => { Object.assign(now(), flags); again(); } };
})();
