// Walks the onboarding proposal in both languages, as a person would, and compares every row with data.json.
// node check.cjs <folder of the built page> [folder for the pictures]   (scripts/prototype.sh test runs it)
const http = require('http'), fs = require('fs'), path = require('path');
const { chromium } = require(path.join(__dirname, '../../../../../web/node_modules/playwright'));
const dir = process.argv[2], shots = process.argv[3];
const data = JSON.parse(fs.readFileSync(path.join(__dirname, 'data.json'), 'utf8'));
const VERSIONS = [['pt-BR', 'BR', 'US'], ['en', 'US', 'BR']], SCREEN = '.pl-layer:not([data-gone]) > lv-screen';
const STATES = ['15H', '15I', '15J', '15K', '15L', '15M', '15N'], MAIN = ['15A', '15B', '15C', '15D', '15E', '15F', '15G'];
const server = http.createServer((q, r) => fs.readFile(path.join(dir, q.url === '/' ? 'index.html' : decodeURIComponent(q.url.split('?')[0])), (e, d) => {
  r.writeHead(e ? 404 : 200, { 'content-type': q.url.endsWith('.json') ? 'application/json' : 'text/html; charset=utf-8' });
  r.end(e ? '' : d);
}));
const bad = [];
let done = 0;
const is = (what, got, want) => { done++; const a = JSON.stringify(got), b = JSON.stringify(want); if (a !== b) bad.push(`${what}: ${a}, expected ${b}`); };
const fold = (x) => x.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase().replace(/\s+/g, ' ').trim();
const ui = (key, l) => data.ui[key][l];
const inCountry = (key, l, c) => data.ui[key].template[l].replace('{country}', data.countryForms[c][l].name);
const first = (id, c) => data.preselect[id][c];
const twins = data.duplicates.same.map((x) => { const [, who, reads] = x.recommendation.match(/the (\w+) row reads "([^"]+)"/); return { ...x, who, reads, concept: data.professions.find((p) => p.id === who)[x.country].find((r) => r.name === x.name).concept }; });
// What each row is called when these professions are chosen together.
const called = (ids, c) => ids.flatMap((id) => data.professions.find((p) => p.id === id)[c].map((r) => twins.find((t) => t.country === c && t.who === id && t.concept === r.concept && t.professions.every((x) => ids.includes(x)))?.reads ?? r.name));
const chosen = (n, l) => (n === 1 ? data.ui.chosen.one?.[l] ?? ui('chosen', l) : ui('chosen', l)).replace('%d', n);

// Everything the eye would call cut or on top of something else, in the screen on top.
function look() {
  const el = [...document.querySelectorAll('.pl-phone lv-screen')].filter((n) => !n.closest('[data-gone]')).pop(), out = [], box = el.getBoundingClientRect(), k = box.width / 402;
  const shown = (n) => { const c = getComputedStyle(n); return c.visibility !== 'hidden' && c.display !== 'none' && n.getClientRects().length; };
  for (const n of el.querySelectorAll('*')) {
    if (n.closest('svg') || !shown(n) || n.closest('.lv-ck,.lv-sw')) continue;
    if (n.scrollWidth > n.clientWidth + 1 && n.clientWidth && getComputedStyle(n).display !== 'inline') out.push('cut across: ' + (n.className || n.nodeName) + ' "' + n.textContent.slice(0, 30) + '" ' + n.scrollWidth + '>' + n.clientWidth);
    if (n.scrollHeight > n.clientHeight + 2 && n.clientHeight && !n.matches('[data-scroll]') && ['hidden', 'clip'].includes(getComputedStyle(n).overflowY)) out.push('cut down: ' + n.className + ' ' + n.scrollHeight + '>' + n.clientHeight);
  }
  for (const part of el.querySelectorAll('.lv-scroll,.lv-bot,.lv-hd,.lv-sh,.lv-nav,.lv-toast')) {
    const pieces = [], walk = document.createTreeWalker(part, NodeFilter.SHOW_TEXT);
    while (walk.nextNode()) {
      const t = walk.currentNode, up = t.parentElement;
      if (!t.nodeValue.trim() || !shown(up)) continue;
      const r = document.createRange();
      r.selectNodeContents(t);
      for (const q of r.getClientRects()) {
        if (q.width < 1) continue;
        const fit = 4 * k, x = [q.left, q.right], y = [q.top + q.height * .18, q.bottom - q.height * .18];   // the letters, without the line's air
        if (x[0] < box.left + fit || x[1] > box.right - fit) out.push('outside the screen: "' + t.nodeValue.trim().slice(0, 30) + '"');
        const card = up.closest('button,.lv-row,.lv-card,.lv-toast')?.getBoundingClientRect();
        if (card && (x[0] < card.left - 1 || x[1] > card.right + 1 || y[0] < card.top - 1 || y[1] > card.bottom + 1)) out.push('outside its card: "' + t.nodeValue.trim().slice(0, 30) + '"');
        pieces.push({ x, y, t: t.nodeValue.trim().slice(0, 24), n: up });
      }
    }
    for (const s of part.querySelectorAll('svg,.lv-sw')) { if (!shown(s) || getComputedStyle(s).color === 'rgba(0, 0, 0, 0)' || getComputedStyle(s.parentElement).opacity === '0') continue; const q = s.getBoundingClientRect(); pieces.push({ x: [q.left, q.right], y: [q.top, q.bottom], t: 'icon', n: s }); }
    for (let i = 0; i < pieces.length; i++) for (let j = i + 1; j < pieces.length; j++) {
      const a = pieces[i], b = pieces[j];
      if (a.t === 'icon' && b.t === 'icon') continue;
      if (Math.min(a.x[1], b.x[1]) - Math.max(a.x[0], b.x[0]) > 1 && Math.min(a.y[1], b.y[1]) - Math.max(a.y[0], b.y[0]) > 1) out.push('on top of each other: "' + a.t + '" and "' + b.t + '"');
    }
  }
  for (const b of el.querySelectorAll('button[data-do],input')) {
    if (!shown(b) || b.matches('.lv-cover,.lv-mi')) continue;
    const q = b.getBoundingClientRect();
    if (q.width / k < 43.5 || q.height / k < 43.5) out.push('small target: ' + b.dataset.do + ' ' + Math.round(q.width / k) + 'x' + Math.round(q.height / k));
  }
  return [...new Set(out)];
}

server.listen(0, async () => {
  const b = await chromium.launch(), url = 'http://localhost:' + server.address().port + '/';
  const p = await b.newPage({ viewport: { width: 1440, height: 1180 }, deviceScaleFactor: 1, reducedMotion: 'reduce' });
  p.setDefaultTimeout(6000);
  p.on('pageerror', (e) => bad.push('error: ' + e.message));
  const open = async (code) => { await p.evaluate(() => { location.hash = 'EN-01'; }); await p.waitForFunction(() => [...document.querySelectorAll('.pl-layer')].pop()?.dataset.code === 'EN-01'); await p.evaluate((c) => { location.hash = c; }, code); await p.waitForFunction((c) => [...document.querySelectorAll('.pl-layer')].pop()?.dataset.code === c, code); };
  const at = () => p.evaluate(() => [...document.querySelectorAll('.pl-layer')].pop()?.dataset.code);
  const tap = async (sel) => { const n = p.locator(SCREEN).last().locator(sel).first(); await n.scrollIntoViewIfNeeded(); await n.click(); };
  const text = async (sel) => ((await p.locator(SCREEN).last().locator(sel).first().textContent()) ?? '').replace(/\u{a0}/gu, ' ').trim();
  const many = (sel) => p.locator(SCREEN).last().locator(sel).count();
  const off = () => p.locator(SCREEN).last().locator('[data-do=next]').isDisabled();
  const lang = async (l) => { const n = p.locator(`.lv-seg button[value="${l}"]`); if (await n.getAttribute('aria-pressed') !== 'true') await n.click(); };
  const again = () => p.click('.lv-again');
  const rows = () => p.evaluate((s) => [...[...document.querySelectorAll(s)].pop().querySelectorAll('.lv-row')].map((r) => ({ id: r.querySelector('[data-do=pick]').dataset.id, name: r.querySelector('b').textContent, min: r.querySelector('[data-min]').textContent.replace(/\u{a0}/gu, ' '), price: r.querySelector('[data-price]')?.textContent.replace(/\u{a0}/gu, ' ') ?? '', on: r.classList.contains('on'), pen: getComputedStyle(r.querySelector('.lv-pen')).visibility === 'visible', hers: Boolean(r.querySelector('em')), prof: r.closest('[data-prof]')?.dataset.prof ?? '' })), SCREEN);
  const fine = async (what) => { done++; for (const x of await p.evaluate(look)) bad.push(what + ' ' + x); };
  const shot = async (name) => { if (shots) { fs.mkdirSync(shots, { recursive: true }); await p.locator('.pl-phone').screenshot({ path: path.join(shots, name + '.png') }); } };
  const pick = async (id) => tap(`[data-do=prof][data-id="${id}"]`);
  const field = (key, value) => p.locator(SCREEN).last().locator(`[data-field=${key}]`).fill(value);
  const menu = async (which, value) => { await tap(`[data-do=${which}]`); await p.locator(`.lv-menu [data-id="${value}"]`).click(); is('menu closed', await p.locator('.lv-menu').count(), 0); };
  const minutes = (n) => n + ' min';

  await p.goto(url + '#15A');
  await p.waitForSelector(SCREEN);
  await p.waitForFunction(() => document.fonts.status === 'loaded');

  // The 18 lists: 9 professions, 2 countries, exactly 6 rows each, with the names and minutes of data.json.
  let total = 0, starts = 0;
  for (const [l, country] of VERSIONS) for (let i = 0; i < data.professions.length; i++) {
    const prof = data.professions[i], code = '15' + country + (i + 1);
    await open(code);
    const got = await rows(), n = first(prof.id, country).length;
    is(code + ' six rows', got.length, 6);
    is(code + ' names', got.map((r) => r.name), prof[country].map((r) => r.name));
    is(code + ' minutes', got.map((r) => r.min), prof[country].map((r) => minutes(r.minutes)));
    is(code + ' chosen at first', got.filter((r) => r.on).map((r) => r.id).sort(), [...first(prof.id, country)].sort());
    starts++;
    is(code + ' pencils only on chosen', got.map((r) => r.pen), got.map((r) => r.on));
    is(code + ' no section title', await many('.lv-sec'), 0);
    is(code + ' count', await text('.lv-count'), chosen(n, l));
    is(code + ' language', await p.locator('.lv-seg [aria-pressed=true]').getAttribute('value'), l);
    total += got.length;
    await fine(code);
    await shot('list-' + code);
  }
  is('rows in the 18 lists', total, 108);
  is('lists with the right ones chosen', starts, 18);

  for (const [l, country, other] of VERSIONS) {
    const name = (id) => data.professions.find((x) => x.id === id), E = name('esthetician'), w = l + ' ';
    const keeps = async (what) => is(w + what, (await rows()).map((r) => [r.name, r.on, r.min, r.price]), kept);
    let kept;
    await open('15A'); await lang(l); await again();
    is(w + 'starts again', await at(), '15A');
    await fine(w + '15A'); await shot(l + '-1-where');
    for (const m of ['clientHomes', 'both', 'studio']) { await tap(`[data-do=mode][data-id=${m}]`); is(w + m, await many(`[data-id=${m}].on`), 1); await fine(w + m); }
    await tap('[data-do=next]');
    is(w + 'what she does', await at(), '15C');
    is(w + 'nine professions', await many('[data-do=prof]'), 9);
    is(w + 'Continue off with none', await off(), true);
    await pick('esthetician');
    await fine(w + '15C'); await shot(l + '-2-what');
    await tap('[data-do=next]');
    is(w + 'services', await at(), '15D');
    is(w + 'title', await text('.lv-title'), ui('title', l));
    is(w + 'subtitle names the country', await text('.lv-sub'), inCountry('subtitle', l, country));
    // choose and unchoose
    const begin = first('esthetician', country);
    await tap('[data-do=pick] >> nth=3');
    is(w + 'chosen by a tap', (await rows())[3].on, true);
    is(w + 'count after one more', await text('.lv-count'), chosen(begin.length + 1, l));
    await tap('[data-do=pick] >> nth=3');
    is(w + 'unchosen by a tap', (await rows())[3].on, false);
    for (const c of begin) await tap(`[data-do=pick][data-id="${c}"]`);
    is(w + 'none: Continue off', await off(), true);
    is(w + 'none: the reason', await text('.lv-count'), ui('needOne', l));
    await fine(w + 'none'); await shot(l + '-3-none');
    await tap('[data-do=pick] >> nth=0');
    is(w + 'one is enough', [await off(), await text('.lv-count')], [false, chosen(1, l)]);
    // edit
    await tap('[data-do=pen] >> nth=0');
    is(w + 'edit sheet', [await at(), await text('.lv-sh span'), await text('[data-do=save]')], ['15E', ui('editTitle', l), ui('save', l)]);
    is(w + 'filled in', [await p.locator('[data-field=name]').inputValue(), await text('[data-do=minutes] .val')], [E[country][0].name, minutes(E[country][0].minutes)]);
    is(w + 'no restore before a change', await many('[data-do=restore]'), 0);
    await field('name', 'Aa Bb'); await field('price', l === 'en' ? '1,250.50' : '1.250,50'); await menu('minutes', 105); await menu('weeks', 6); await tap('[data-do=toggle] >> nth=0');
    is(w + 'restore after a change', await text('[data-do=restore]'), ui('restore', l));
    await fine(w + '15E'); await shot(l + '-4-edit');
    await field('price', 'abc1..2'); is(w + 'a price that is not one', await p.locator('[data-do=save]').isDisabled(), true);
    await field('price', ''); is(w + 'no price is fine', await p.locator('[data-do=save]').isDisabled(), false);
    await field('price', l === 'en' ? '1,250.50' : '1.250,50'); await field('name', '  '); is(w + 'no name', await p.locator('[data-do=save]').isDisabled(), true);
    await field('name', 'Aa Bb'); await tap('[data-do=save]');
    let one = (await rows())[0];
    is(w + 'edited row', [await at(), one.name, one.min, one.price, one.on], ['15D', 'Aa Bb', minutes(105), l === 'en' ? '$1,250.50' : 'R$ 1.250,50', true]);
    await shot(l + '-5-edited');
    await tap('[data-do=pen] >> nth=0'); await field('name', 'Zz'); await tap('[data-do=dismiss]');
    is(w + 'the X keeps nothing', (await rows())[0].name, 'Aa Bb');
    await tap('[data-do=pen] >> nth=0'); await tap('[data-do=restore]');
    is(w + 'restored fields', [await p.locator('[data-field=name]').inputValue(), await p.locator('[data-field=price]').inputValue(), await many('[data-do=restore]')], [E[country][0].name, '', 0]);
    await tap('[data-do=save]');
    one = (await rows())[0];
    is(w + 'restored row', [one.name, one.min, one.price, one.on], [E[country][0].name, minutes(E[country][0].minutes), '', true]);
    // her own
    await tap('[data-do=add]');
    is(w + 'new sheet', [await at(), await p.locator('[data-do=save]').isDisabled(), await many('[data-do=remove]')], ['15F', true, 0]);
    await fine(w + '15F'); await shot(l + '-6-new');
    await field('name', 'Cc Dd'); await menu('minutes', 45); await tap('[data-do=save]');
    one = (await rows())[0];
    is(w + 'her own on top', [one.name, one.min, one.on, one.hers, one.prof], ['Cc Dd', minutes(45), true, true, '']);
    is(w + 'her own says so', await text('.lv-row em'), ui('yours', l));
    await tap('[data-do=pen] >> nth=0');
    is(w + 'edit and delete in the sheet', [await text('.lv-sh span'), await text('[data-do=remove]')], [ui('editTitle', l), ui('remove', l)]);
    await shot(l + '-7-own');
    await field('name', 'Cc Ee'); await field('price', '80'); await tap('[data-do=save]');
    is(w + 'her own edited', (await rows())[0].name, 'Cc Ee');
    await tap('[data-do=pen] >> nth=0'); await tap('[data-do=remove]');
    is(w + 'deleted', [(await rows()).length, await many('.lv-toast')], [6, 1]);
    await tap('[data-do=undo]');
    is(w + 'undone', (await rows())[0].name, 'Cc Ee');
    await tap('[data-do=pick] >> nth=0'); is(w + 'her own unchosen', (await rows())[0].on, false); await tap('[data-do=pick] >> nth=0');
    await tap('[data-do=pen] >> nth=1'); await field('price', '200'); await tap('[data-do=save]');
    kept = (await rows()).map((r) => [r.name, r.on, r.min, r.price]);
    const n = kept.filter((r) => r[1]).length;
    is(w + 'count with her own', await text('.lv-count'), chosen(n, l));
    // there and back
    await tap('[data-do=back]'); is(w + 'back', [await at(), await many('.lv-tile.on')], ['15C', 1]);
    await tap('[data-do=back]'); is(w + 'back again', await at(), '15A');
    await tap('[data-do=next]'); await tap('[data-do=next]'); await keeps('kept after back and forward');
    await tap('[data-do=next]');
    is(w + 'ready', await at(), '15G');
    is(w + 'number on Ready', (await text('[data-do=toservices] .lv-tx span')).startsWith(String(n) + ' '), true);
    await fine(w + '15G'); await shot(l + '-8-ready');
    await tap('[data-do=toservices]'); is(w + 'Ready to services', await at(), '15D'); await keeps('kept after Ready');
    await tap('[data-do=next]'); await tap('[data-do=back]'); await keeps('kept after back from Ready');
    // more professions
    await tap('[data-do=back]'); await pick('hair'); await pick('barber'); await tap('[data-do=next]');
    let now = await rows();
    is(w + 'three section titles', await many('.lv-sec'), 3);
    is(w + 'six rows each', ['esthetician', 'hair', 'barber'].map((id) => now.filter((r) => r.prof === id).length), [6, 6, 6]);
    is(w + 'their names', now.filter((r) => r.prof).map((r) => r.name), called(['esthetician', 'hair', 'barber'], country));
    is(w + 'no row twice', new Set(now.map((r) => fold(r.name))).size, now.length);
    const twin = twins.find((x) => x.country === country && x.who === 'barber'), cut = async () => (await rows()).find((r) => r.id === twin.concept) ?? {};
    is(w + 'two cuts, two names', [(await cut()).name, now.find((r) => r.prof === 'hair' && r.name === twin.name)?.min, (await cut()).min], [twin.reads, minutes(twin.minutes.hair), minutes(twin.minutes.barber)]);
    await fine(w + 'three professions'); await shot(l + '-9-three');
    await tap('[data-do=back]'); await pick('hair'); is(w + 'its services went, with Undo', await many('.lv-toast [data-do=undo]'), 1);
    await tap('[data-do=undo]'); is(w + 'undo brings the profession back', await many('.lv-tile.on'), 3);
    await pick('hair'); await tap('[data-do=next]');
    is(w + 'barber alone has its own name', (await cut()).name, twin.name);
    await tap(`[data-do=pick][data-id="${twin.concept}"] + .lv-pen`); await field('price', '70'); await tap('[data-do=save]');
    await tap('[data-do=back]'); await pick('hair'); await tap('[data-do=next]');
    is(w + 'an edited twin is told apart too', [(await cut()).name, /70/.test((await cut()).price)], [twin.reads, true]);
    await tap(`[data-do=pick][data-id="${twin.concept}"] + .lv-pen`); await tap('[data-do=restore]'); await tap('[data-do=save]');
    await tap('[data-do=back]'); await pick('hair'); await pick('barber'); await tap('[data-do=next]'); await keeps('her rows after a profession goes');
    // the other country
    await tap('[data-do=back]'); await tap('[data-do=back]'); await tap('[data-do=country]');
    is(w + 'two countries', [await at(), await many('[data-do=land]')], ['15B', 2]);
    await fine(w + '15B'); await shot(l + '-10-country');
    await tap(`[data-do=land][data-id=${other}]`);
    await p.waitForFunction(() => [...document.querySelectorAll('.pl-layer')].pop()?.dataset.code === '15A');
    is(w + 'the notice says it', await text('.lv-toast span'), inCountry('countryChanged', l, other));
    await fine(w + 'notice'); await shot(l + '-11-notice');
    await tap('[data-do=next]'); await tap('[data-do=next]');
    now = await rows();
    const suggestions = now.filter((r) => r.prof), hers = now.filter((r) => !r.prof);
    is(w + 'the other list', suggestions.length, 6);
    const edited = E[country][0].concept, there = E[other].some((r) => r.concept === edited);
    const stays = (list) => ['Cc Ee', E[country][0].name].map((x) => { const r = list.find((y) => y.name === x); return r && [r.name, r.min, r.on]; });
    is(w + 'her rows stay, with name and minutes', stays(now), [['Cc Ee', minutes(45), true], [E[country][0].name, minutes(E[country][0].minutes), true]]);
    is(w + 'she had two prices', kept.filter((r) => r[3]).length, 2);
    is(w + 'no price in the other currency', now.filter((r) => r.price).length, 0);
    is(w + 'the other country begins as data.json says', suggestions.filter((r) => r.on && r.id !== edited).map((r) => r.id).sort(), first('esthetician', other).filter((c) => c !== edited).sort());
    await tap('[data-do=pen] >> nth=0');
    is(w + 'the sheet has no price either', await p.locator('[data-field=price]').inputValue(), '');
    await tap('[data-do=dismiss]');
    is(w + 'names of the other country', suggestions.filter((r) => E[other].some((x) => x.name === r.name)).length, there ? 5 : 6);
    is(w + 'subtitle of the other country', await text('.lv-sub'), inCountry('subtitle', l, other));
    await fine(w + 'other country'); await shot(l + '-12-other');
    await tap('[data-do=back]'); await tap('[data-do=back]'); await tap('[data-do=country]'); await tap(`[data-do=land][data-id=${country}]`);
    await p.waitForFunction(() => [...document.querySelectorAll('.pl-layer')].pop()?.dataset.code === '15A');
    await tap('[data-do=next]'); await tap('[data-do=next]');
    is(w + 'back in the first country: her row, still no price', [stays(await rows())[0], (await rows()).filter((r) => r.price).length], [['Cc Ee', minutes(45), true], 0]);
    // all nine, to the end
    await again(); await tap('[data-do=next]');
    for (const x of data.professions) await pick(x.id);
    await fine(w + 'nine chosen');
    await tap('[data-do=next]');
    now = await rows();
    const nine = data.professions.map((x) => x.id);
    is(w + 'nine lists, every name once', [now.map((r) => r.name), new Set(now.map((r) => fold(r.name))).size], [called(nine, country), 54]);
    is(w + 'nine lists, chosen', now.filter((r) => r.on).map((r) => r.id).sort(), nine.flatMap((id) => first(id, country)).sort());
    is(w + 'nine section titles', await many('.lv-sec'), 9);
    await fine(w + 'nine lists');
    const spot = await p.locator('.pl-phone').boundingBox();
    const place = () => p.evaluate((s) => { const e = [...document.querySelectorAll(s)].pop(), box = e.querySelector('.lv-scroll'), add = e.querySelector('[data-do=add]').getBoundingClientRect(), bar = e.querySelector('.lv-bot').getBoundingClientRect(), head = e.querySelector('.lv-hd').getBoundingClientRect(); return { top: Math.round(box.scrollTop), end: Math.abs(box.scrollTop + box.clientHeight - box.scrollHeight) < 2, add: add.bottom <= bar.top + 1, bar: Math.round(bar.top), head: Math.round(head.top) }; }, SCREEN);
    const before = await place();
    await p.mouse.move(spot.x + spot.width / 2, spot.y + spot.height / 2);
    for (let i = 0; i < 12; i++) await p.mouse.wheel(0, 600);
    await p.waitForFunction((s) => { const x = [...document.querySelectorAll(s)].pop().querySelector('.lv-scroll'); return Math.abs(x.scrollTop + x.clientHeight - x.scrollHeight) < 2; }, SCREEN);
    const end = await place();
    is(w + 'the wheel goes to the end', [end.end, end.add, end.bar, end.head], [true, true, before.bar, before.head]);
    await shot(l + '-13-end');
    const last = now[now.length - 1].name, from = [spot.x + spot.width / 2, spot.y + spot.height * .35];
    await p.mouse.move(...from); await p.mouse.down();
    for (let i = 1; i <= 8; i++) await p.mouse.move(from[0], from[1] + i * 25);
    await p.mouse.up();
    const dragged = await place();
    is(w + 'the mouse drags the list', [dragged.top < end.top - 100, (await rows()).map((r) => r.on), await at()], [true, now.map((r) => r.on), '15D']);
    await p.waitForTimeout(400);
    await tap(`.lv-row:last-child [data-do=pick] >> nth=-1`);
    is(w + 'the last row answers', (await rows()).find((r) => r.name === last).on, true);
    await again();
    is(w + 'starts again, empty', [await at(), await many('.lv-tile.on')], ['15A', 0]);
  }

  // Every screen and state, in both languages, light, dark and at the largest text.
  for (const [l] of VERSIONS) for (const code of [...MAIN, ...STATES]) for (const look2 of ['light', 'dark', 'big']) {
    await open(code); await lang(l);
    await p.evaluate((x) => window.Live.look(x === 'light' ? {} : { [x]: true }), look2);
    await fine(`${l} ${code} ${look2}`);
    if (look2 !== 'light' || STATES.includes(code)) await shot(`${l}-${code}-${look2}`);
    if (look2 === 'big' && code === '15E') { await tap('[data-do=minutes]'); await fine(`${l} menu big`); await shot(`${l}-menu-big`); await p.keyboard.press('Escape'); }
  }
  // The largest text, all nine lists of each language.
  for (const [l, country] of VERSIONS) for (let i = 1; i <= 9; i++) { await open('15' + country + i); await p.evaluate(() => window.Live.look({ big: true })); await fine(`${l} 15${country}${i} big`); await shot(`${l}-15${country}${i}-big`); }

  // Around it: the app of today, the other version of a list, the grid of all the screens.
  await open('15D'); await lang('pt-BR');
  await p.click('.pl-seg button[value=hoje]');
  is('today: the real picture', [await at(), await p.locator('.lv-bar').isVisible()], ['EN-12', false]);
  await p.click('.pl-seg button[value=propostas]');
  is('with the proposals', await at(), '15D');
  await open('15BR3'); await lang('en');
  is('the same list in English', await at(), '15US3');
  await lang('pt-BR');
  is('and back', await at(), '15BR3');
  await open('15A');
  await tap('[data-do=back]');
  is('back from the first screen', await at(), 'EN-05');
  await p.click('#pl-all-open');
  await p.locator('.pl-thumb[data-code="15D"]').scrollIntoViewIfNeeded();
  await p.waitForSelector('.pl-thumb[data-code="15D"] .lv-row');
  is('drawn in the grid', await p.locator('.pl-thumb[data-code="15D"] .lv-row').count(), 6);
  await p.click('#pl-all-close');
  await p.close();

  // With the movement on, by touch, on a phone.
  const t = await b.newPage({ viewport: { width: 390, height: 844 }, hasTouch: true, deviceScaleFactor: 2 });
  t.on('pageerror', (e) => bad.push('error: ' + e.message));
  await t.goto(url + '#15I');
  await t.waitForSelector(SCREEN + ' .lv-row');
  const top = () => t.evaluate((s) => [...document.querySelectorAll(s)].pop().querySelector('.lv-scroll').scrollTop, SCREEN);
  const ph = await t.locator('.pl-phone').boundingBox(), cdp = await t.context().newCDPSession(t);
  await cdp.send('Input.synthesizeScrollGesture', { x: Math.round(ph.x + ph.width / 2), y: Math.round(ph.y + ph.height * .6), yDistance: -250, gestureSourceType: 'touch', speed: 1600 });
  is('a finger scrolls the list', (await top()) > 100, true);
  const one = t.locator(SCREEN).last();
  await one.locator('.lv-row.on .lv-pen').first().tap();
  await t.waitForSelector(SCREEN + ' .lv-sheet [data-do=save]');
  await t.waitForTimeout(900);
  await t.locator(SCREEN).last().locator('[data-do=minutes]').tap();
  await t.waitForTimeout(700);
  is('the menu opens', await t.locator('.lv-menu').count(), 1);
  await t.locator('.lv-menu [data-id="60"]').tap();
  await t.waitForTimeout(500);
  is('the menu closes', await t.locator('.lv-menu').count(), 0);
  await t.locator(SCREEN).last().locator('[data-do=save]').tap();
  await t.waitForTimeout(900);
  is('the sheet goes down', [await t.locator('.pl-layer').count(), await t.evaluate(() => document.querySelector('.pl-layer').dataset.code)], [1, '15I']);
  await t.locator(SCREEN).last().locator('[data-do=next]').tap();
  await t.waitForTimeout(700);
  is('the step goes by', [await t.locator('.pl-layer').count(), await t.locator('.lv-ghost').count()], [1, 0]);
  if (shots) await t.screenshot({ path: path.join(shots, 'mobile.png') });

  console.log(`onboarding: ${done} checks, ${total} rows in 18 lists, ${bad.length} wrong`);
  for (const x of bad.slice(0, 60)) console.log('  ' + x);
  await b.close();
  server.close();
  process.exit(bad.length ? 1 : 0);
});
