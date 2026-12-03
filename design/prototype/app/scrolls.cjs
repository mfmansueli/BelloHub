// Does every screen of the built page that scrolls scroll to its end, in both modes?
// node scrolls.cjs <folder of the built page> [code ...]   (scripts/prototype.sh test builds it and runs this)
// For each screen: one wheel of 40 px moves it 40 px; wheels of 40 px and a drag of the finger reach the end; the last part
// is in sight there; the code in the address and the screen stay the same. A screen whose app has more below must scroll.
const http = require('http'), fs = require('fs'), path = require('path');
const { chromium } = require(path.join(__dirname, '../../../web/node_modules/playwright'));
const [dir, ...only] = process.argv.slice(2);
const WORKERS = 4;
// Screens of the app with more below that stay still here, and why.
const STILL = fs.existsSync(path.join(__dirname, 'still.json')) ? JSON.parse(fs.readFileSync(path.join(__dirname, 'still.json'), 'utf8')) : {};
const server = http.createServer((q, r) => {
  fs.readFile(path.join(dir, q.url === '/' ? 'index.html' : decodeURIComponent(q.url.split('?')[0])), (e, d) => {
    if (e) { r.writeHead(404); r.end(); return; }
    r.writeHead(200, { 'content-type': q.url.endsWith('.json') ? 'application/json' : 'text/html; charset=utf-8' });
    r.end(d);
  });
});

async function page(browser, mode, errors) {
  const context = await browser.newContext({ viewport: { width: 1440, height: 1000 }, hasTouch: true });
  const p = await context.newPage();
  p.on('pageerror', (e) => errors.push(e.message));
  await p.addInitScript(() => {
    const seen = window.seen = { address: 0 };
    const put = history.replaceState;
    history.replaceState = function (...a) { seen.address += 1; return put.apply(this, a); };
  });
  await p.goto('http://localhost:' + server.address().port + '/');
  await p.waitForSelector('.pl-layer');
  await p.evaluate((m) => document.querySelector('button[value=' + m + ']')?.click(), mode);   // no switch when nothing waits
  return { p, cdp: await context.newCDPSession(p) };
}
const state = (p) => p.evaluate(() => {
  const l = [...document.querySelectorAll('.pl-layer')].pop(), v = l.view;
  return { code: l.dataset.code, layers: document.querySelectorAll('.pl-layer').length, top: v ? v.scrollTop : 0, room: v && !l.still ? v.scrollHeight - v.clientHeight : 0, address: window.seen.address, hash: location.hash };
});
// Waits until what moves is still.
const settle = (p) => p.evaluate(() => new Promise((done) => {
  let last = -1, same = 0;
  const look = () => {
    const l = [...document.querySelectorAll('.pl-layer')], now = l.length + ':' + (l.at(-1).view?.scrollTop ?? 0);
    same = now === last ? same + 1 : 0;
    last = now;
    if (same > 6) done(); else requestAnimationFrame(look);
  };
  look();
}));
// The last part of the screen: is it in sight, with nothing over it?
const last = (p) => p.evaluate(() => {
  const l = [...document.querySelectorAll('.pl-layer')].pop(), v = l.view, box = v.getBoundingClientRect();
  const strip = v.querySelector('.pl-strip');
  if (!strip) {
    const kids = [...v.children].filter((n) => n.offsetParent && getComputedStyle(n).display !== 'none');
    const n = kids.sort((a, b) => a.getBoundingClientRect().bottom - b.getBoundingClientRect().bottom).pop();
    if (!n) return 'nothing drawn';
    const q = n.getBoundingClientRect();
    const bars = [...l.querySelectorAll('.bot,.tabs,.wbar,.url')].filter((b) => !v.contains(b)).map((b) => b.getBoundingClientRect().top);
    return q.bottom <= Math.min(box.bottom, ...bars) + 1 ? '' : 'its end is ' + Math.round(q.bottom - Math.min(box.bottom, ...bars)) + ' px under a bar';
  }
  if (Math.abs(strip.getBoundingClientRect().bottom - box.bottom) > 2) return 'the picture does not end at the bottom';
  const n = [...strip.querySelectorAll('.pl-hot')].sort((a, b) => a.offsetTop + a.offsetHeight - b.offsetTop - b.offsetHeight).pop();
  if (!n) return '';
  const q = n.getBoundingClientRect(), x = q.left + q.width / 2;
  for (const f of [.5, .25, .75, .1, .9]) if (document.elementFromPoint(x, q.top + q.height * f) === n) return '';
  return n.offsetTop < strip.offsetHeight - v.clientHeight ? '' : 'its last part, ' + n.getAttribute('aria-label') + ', cannot be touched at the end';
});

async function look(tab, code, mode, D, bad) {
  const { p, cdp } = tab, say = (t) => bad.push(mode + ' ' + code + ': ' + t);
  await p.evaluate((c) => { location.hash = c; }, code);
  const there = await p.waitForFunction((c) => {
    const l = [...document.querySelectorAll('.pl-layer')];
    return l.length === 1 && (l[0].dataset.code === c) && [...l[0].querySelectorAll('img')].every((i) => i.complete && i.naturalWidth);
  }, code, { timeout: 6000, polling: 30 }).then(() => true, () => false);
  if (!there) { say('did not open'); return 0; }
  await p.evaluate(() => { const v = [...document.querySelectorAll('.pl-layer')].pop().view; if (v) v.scrollTop = 0; });
  await settle(p);
  const rest = await state(p), q = await p.locator('.pl-layer').last().boundingBox();
  const needs = D.hot[code]?.more;
  if (rest.room <= 1) {
    if (needs && !STILL[code]) say('the app has more below and it does not scroll');
    await p.mouse.move(q.x + q.width / 2, q.y + q.height / 2);
    await p.mouse.wheel(0, 300);
    await settle(p);
    const now = await state(p);
    if (now.code !== rest.code || now.address !== rest.address) say('a wheel changed the screen');
    return 0;
  }
  if (needs && STILL[code]) say('is in still.json and scrolls');
  const at = await p.evaluate(() => { const b = [...document.querySelectorAll('.pl-layer')].pop().view.getBoundingClientRect(); return [b.x + b.width / 2, Math.max(b.y + b.height * .45, 0), b.height]; });
  await p.mouse.move(at[0], at[1]);
  await p.mouse.wheel(0, 40);
  await settle(p);
  const one = await state(p), want = Math.min(40, rest.room), s = D.s;
  if (![1, 1 / s].some((k) => Math.abs(one.top - Math.min(40 * k, rest.room)) < 2)) say('a wheel of 40 px moved it ' + one.top.toFixed(1) + ', not ' + want);
  for (let i = 0; i < Math.ceil(rest.room / 40) + 4; i++) await p.mouse.wheel(0, 40);
  await settle(p);
  const end = await state(p);
  if (end.top < end.room - 1.5) say('the wheel stopped at ' + Math.round(end.top) + ' of ' + Math.round(end.room));
  if (end.code !== rest.code || end.address !== rest.address || end.hash !== rest.hash || end.layers !== 1) say('the wheel changed the screen');
  else { const hidden = await last(p); if (hidden) say(hidden); }
  await p.evaluate(() => { const v = [...document.querySelectorAll('.pl-layer')].pop().view; if (v) v.scrollTop = 0; });
  await settle(p);
  const far = rest.room * 1.1 + 60;
  for (let left = far; left > 0; left -= 600) await cdp.send('Input.synthesizeScrollGesture', { x: at[0], y: at[1] + at[2] * .2, yDistance: -Math.min(600, left), gestureSourceType: 'touch', speed: 4000, preventFling: true });
  await settle(p);
  const drag = await state(p);
  if (drag.top < drag.room - 1.5) say('the finger stopped at ' + Math.round(drag.top) + ' of ' + Math.round(drag.room));
  if (drag.code !== rest.code || drag.address !== rest.address || drag.hash !== rest.hash || drag.layers !== 1) say('the finger changed the screen');
  return 1;
}

server.listen(0, async () => {
  const browser = await chromium.launch(), errors = [], bad = [], count = {};
  const first = await page(browser, 'hoje', errors);
  const D = await first.p.evaluate(() => {
    const d = JSON.parse(document.getElementById('pl-data').textContent);
    return { screens: Object.keys(d.screens).filter((c) => d.screens[c].f), boards: Object.keys(d.boards), replaces: d.replaces, parts: d.parts,
      hot: Object.fromEntries(Object.entries(d.hot).map(([c, h]) => [c, { more: h.more }])), s: Number(getComputedStyle(document.querySelector('.pl-stage')).getPropertyValue('--s')) };
  });
  await first.p.context().close();
  const lists = { hoje: D.screens, propostas: [...D.screens.filter((c) => !D.replaces[c]), ...D.boards] };
  for (const [mode, codes] of Object.entries(lists)) {
    const todo = codes.filter((c) => !only.length || only.includes(c));
    count[mode] = { all: todo.length, scroll: 0 };
    const tabs = await Promise.all(Array.from({ length: Math.min(WORKERS, Math.max(1, todo.length)) }, () => page(browser, mode, errors)));
    await Promise.all(tabs.map(async (tab) => {
      while (todo.length) {
        const code = todo.shift();
        const moved = await look(tab, code, mode, D, bad).catch((e) => { bad.push(mode + ' ' + code + ': ' + e.message.split('\n')[0]); return 0; });
        count[mode].scroll += moved;
      }
      await tab.p.context().close();
    }));
  }
  for (const c of Object.keys(STILL)) if (!D.hot[c]?.more) bad.push('still.json names ' + c + ', which has nothing below');
  for (const [mode, n] of Object.entries(count)) console.log(mode + ': ' + n.all + ' screens, ' + n.scroll + ' scroll to the end');
  console.log(bad.length + ' wrong, ' + errors.length + ' errors, ' + Object.keys(STILL).length + ' still on purpose');
  for (const x of [...bad.sort(), ...errors].slice(0, 80)) console.log('  ' + x);
  await browser.close();
  server.close();
  process.exit(bad.length || errors.length ? 1 : 0);
});
