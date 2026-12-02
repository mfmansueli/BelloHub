// Every tap area of every picture of the built page: is the picture there, and does a tap reach the area?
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
  await p.click('button[value=hoje]');
  const codes = await p.evaluate(() => {
    const D = JSON.parse(document.getElementById('pl-data').textContent);
    return Object.keys(D.screens).filter((c) => D.screens[c].f);
  });
  let areas = 0;
  for (const c of codes) {
    await p.evaluate((code) => { location.hash = code; }, c);
    const shown = await p.waitForFunction((code) => {
      const l = [...document.querySelectorAll('.pl-layer')].pop(), i = l && l.dataset.code === code && l.querySelector('img');
      return i && i.complete && i.naturalWidth > 0;
    }, c, { timeout: 4000, polling: 50 }).then(() => true, () => false);
    if (!shown) { noPicture.push(c); continue; }
    const r = await p.evaluate(() => {
      const l = [...document.querySelectorAll('.pl-layer')].pop(), box = l.getBoundingClientRect(), out = [], all = [...l.querySelectorAll('.pl-hot')];
      for (const e of all) {
        let q = e.getBoundingClientRect();
        if (l.view?.contains(e) || q.top < box.top + 20 || q.bottom > box.bottom - 20) { e.scrollIntoView({ block: 'center', behavior: 'instant' }); q = e.getBoundingClientRect(); }
        let hit = false;
        for (const fx of [.5, .2, .8]) for (const fy of [.5, .2, .8]) if (document.elementFromPoint(q.left + q.width * fx, q.top + q.height * fy) === e) hit = true;
        if (!hit) out.push(e.getAttribute('aria-label'));
      }
      return { n: all.length, out };
    });
    areas += r.n;
    for (const x of r.out) blocked.push(c + ' ' + x);
  }
  console.log(`${codes.length} pictures, ${areas} tap areas, ${blocked.length} blocked, ${noPicture.length} with no picture, ${errors.length} errors`);
  for (const x of [...blocked, ...noPicture, ...errors].slice(0, 40)) console.log('  ' + x);
  await b.close();
  server.close();
  process.exit(blocked.length || noPicture.length || errors.length ? 1 : 0);
});
