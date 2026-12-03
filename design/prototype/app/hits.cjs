// Every tap area of every picture and of every drawn screen of the built page: is the screen there, and does a tap reach
// the area (scrolled into view)?
// node hits.cjs <folder of the built page>   (scripts/prototype.sh test builds it and runs this)
const http = require('http'), fs = require('fs'), path = require('path');
const { chromium } = require(path.join(__dirname, '../../../web/node_modules/playwright'));
const dir = process.argv[2];
const server = http.createServer((q, r) => {
  fs.readFile(path.join(dir, q.url === '/' ? 'index.html' : decodeURIComponent(q.url.split('?')[0])), (e, d) => {
    if (e) { r.writeHead(404); r.end(); return; }
    r.writeHead(200, { 'content-type': q.url.endsWith('.json') ? 'application/json' : 'text/html; charset=utf-8' });
    r.end(d);
  });
});
server.listen(0, async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1440, height: 1000 }, reducedMotion: 'reduce' });
  const errors = [], blocked = [], noPicture = [];
  p.on('pageerror', (e) => errors.push(e.message));
  await p.goto('http://localhost:' + server.address().port + '/');
  let areas = 0;
  const all = {};
  for (const [mode, part] of [['hoje', '.pl-hot'], ['propostas', '[data-to]']]) {
    await p.evaluate((m) => document.querySelector('button[value=' + m + ']')?.click(), mode);   // no switch when nothing waits
    all[mode] = await p.evaluate((m) => {
      const D = JSON.parse(document.getElementById('pl-data').textContent);
      return m === 'hoje' ? Object.keys(D.screens).filter((c) => D.screens[c].f) : Object.keys(D.boards);
    }, mode);
    for (const c of all[mode]) {
      await p.evaluate((code) => { location.hash = code; }, c);
      const shown = await p.waitForFunction((code) => {
        const l = [...document.querySelectorAll('.pl-layer')].pop();
        return l && l.dataset.code === code && [...l.querySelectorAll('img')].every((i) => i.complete && i.naturalWidth > 0) && l.childElementCount > 0;
      }, c, { timeout: 4000, polling: 50 }).then(() => true, () => false);
      if (!shown) { noPicture.push(c); continue; }
      const r = await p.evaluate((select) => {
        const l = [...document.querySelectorAll('.pl-layer')].pop(), box = l.getBoundingClientRect(), out = [];
        const all = [...l.querySelectorAll(select)].filter((e) => e.offsetParent !== null);
        for (const e of all) {
          let q = e.getBoundingClientRect();
          if (l.view?.contains(e) || q.top < box.top + 20 || q.bottom > box.bottom - 20) { e.scrollIntoView({ block: 'center', behavior: 'instant' }); q = e.getBoundingClientRect(); }
          let hit = false;
          for (const fx of [.5, .2, .8]) for (const fy of [.5, .2, .8]) {
            const there = document.elementFromPoint(q.left + q.width * fx, q.top + q.height * fy);
            if (there === e || (select !== '.pl-hot' && there && e.contains(there))) hit = true;
          }
          if (!hit) out.push(e.getAttribute('aria-label') || (e.dataset.to + ' ' + e.textContent.trim().slice(0, 30)));
        }
        return { n: all.length, out };
      }, part);
      areas += r.n;
      for (const x of r.out) blocked.push(c + ' ' + x);
    }
  }
  console.log(`${all.hoje.length} pictures and ${all.propostas.length} drawn screens, ${areas} tap areas, ${blocked.length} blocked, ${noPicture.length} with no picture, ${errors.length} errors`);
  for (const x of [...blocked, ...noPicture, ...errors].slice(0, 40)) console.log('  ' + x);
  await b.close();
  server.close();
  process.exit(blocked.length || noPicture.length || errors.length ? 1 : 0);
});
