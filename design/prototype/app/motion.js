// The app's motion over the pictures and the drawings (docs/09-MOTION.md). It reads each picture in the browser (blocks,
// sheet, seal, hero, toast, switch), so a new picture moves with no list; motion.json holds only what cannot be read.
window.Motion = (() => {
  const W = 402, H = 874;                                // the iPhone's points
  const EASE = 'cubic-bezier(.22,1,.36,1)', SOFT = 'cubic-bezier(.30,1.25,.50,1)', IOS = 'cubic-bezier(.32,.72,0,1)';
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const SPRING = (() => {                                // the system's bounce, as the browser writes it
    const z = .74, w = 9, d = w * Math.sqrt(1 - z * z), rows = [];
    for (let i = 0; i <= 30; i++) { const t = i / 30; rows.push((1 - Math.exp(-z * w * t) * (Math.cos(d * t) + z * w / d * Math.sin(d * t))).toFixed(4)); }
    rows[30] = '1';
    const text = 'linear(' + rows.join(',') + ')';
    return window.CSS?.supports?.('animation-timing-function', text) ? text : SOFT;
  })();
  let P = null, D = null, J = {}, phone = null, note = null, run = null, hold = null, spot = null, gone = 0;
  const seenTabs = new Set(), anchors = new Map(), taken = new WeakMap();

  // ----- small tools -----
  const S = () => phone.clientWidth / W;
  const pt = (n) => 'calc(' + n + 'px*var(--s))';
  const div = (cls, x, y, w, h) => {
    const n = document.createElement('div');
    n.className = cls;
    if (w !== undefined) Object.assign(n.style, { left: pt(x), top: pt(y), width: pt(w), height: pt(h) });
    return n;
  };
  const canvas = (w, h) => Object.assign(document.createElement('canvas'), { width: Math.max(1, Math.round(w)), height: Math.max(1, Math.round(h)) });
  const place = (n, x, y, w, h) => { Object.assign(n.style, { position: 'absolute', left: pt(x), top: pt(y), width: pt(w), height: pt(h) }); return n; };
  const svg = (markup, cls) => { const n = document.createElement('div'); n.className = cls || ''; n.innerHTML = markup; return n; };
  const layers = () => [...phone.querySelectorAll(':scope > .pl-layer')];
  const top = () => layers().filter((l) => !l.dataset.gone).pop() ?? null;
  const pic = (layer) => layer?.querySelector(':scope > .pl-pic') ?? null;
  const image = (layer) => layer?.querySelector(':scope > .pl-pic > img') ?? null;
  const board = (layer) => layer?.querySelector(':scope > .phn') ?? null;
  const els = (code) => D.hot[code]?.els ?? [];
  // Longer than the phone: it scrolls by itself.
  const isLong = (layer) => { const s = D.screens[layer.dataset.code]; return board(layer) || !s?.r ? layer.scrollHeight > layer.clientHeight + 16 : s.r * layer.clientWidth > layer.clientHeight + 3; };
  const isWeb = (code) => /^WB-/.test(code) || Boolean(document.getElementById('b-' + code)?.content.querySelector('.phn.wb,.phn.wb2'));
  const root = (code) => { if (J.same?.[code]) return root(J.same[code]); for (let i = 0; i < 6; i++) { const of = (D.screens[code] ?? D.boards[code])?.of; if (!of || of === code) break; code = of; } return J.same?.[code] ? root(J.same[code]) : code; };
  const outside = (code) => els(code).find((e) => e.k === 'dismiss' && e.x <= 1 && e.y <= 1 && e.w >= W - 2);
  const sheetTop = (code) => { const o = outside(code); return o && o.h < 700 ? o.h : 0; };
  const isPop = (code) => J.how?.[code] === 'pop' || (outside(code)?.h ?? 0) >= 700;   // a menu, a small dialog, a short sheet
  const hasTabs = (code) => els(code).some((e) => e.k === 'tab');
  const hasBack = (code) => els(code).some((e) => e.k === 'back');
  const wait = (ms) => new Promise((ok) => setTimeout(ok, ms));
  const doc = () => J.follow !== 'code';                 // the motion document, or only what the Swift does today

  // ----- reading a picture, one point at a time -----
  const cache = new Map();
  function facts(code, img) {
    const file = D.screens[code]?.f;
    if (!file || !img || !img.complete || !img.naturalWidth) return null;
    let f = cache.get(file);
    if (f) { cache.delete(file); cache.set(file, f); return f; }
    const k = img.naturalWidth / W, full = img.naturalHeight / k, h = Math.min(Math.round(full), 1000);
    const c = canvas(W, h), x = c.getContext('2d', { willReadFrequently: true });
    x.imageSmoothingQuality = 'high';
    x.drawImage(img, 0, 0, img.naturalWidth, h * k, 0, 0, W, h);
    f = { code, img, k, h, full, px: x.getImageData(0, 0, W, h).data };
    cache.set(file, f);
    if (cache.size > 10) cache.delete(cache.keys().next().value);
    return f;
  }
  const of = (layer) => layer && D.screens[layer.dataset.code]?.f && !board(layer) ? facts(layer.dataset.code, image(layer)) : null;
  const at = (f, x, y) => {
    const i = (Math.min(f.h - 1, Math.max(0, Math.round(y))) * W + Math.min(W - 1, Math.max(0, Math.round(x)))) * 4;
    return [f.px[i], f.px[i + 1], f.px[i + 2]];
  };
  const far = (a, b) => Math.max(Math.abs(a[0] - b[0]), Math.abs(a[1] - b[1]), Math.abs(a[2] - b[2]));
  const light = (c) => .3 * c[0] + .59 * c[1] + .11 * c[2];
  const rgb = (c) => 'rgb(' + c.map(Math.round).join(',') + ')';
  const mix = (a, b, t) => [0, 1, 2].map((i) => a[i] + (b[i] - a[i]) * t);
  const mean = (f, x, y, w, h) => {
    const s = [0, 0, 0]; let n = 0;
    for (let j = y; j < y + h; j += 2) for (let i = x; i < x + w; i += 2) { const c = at(f, i, j); s[0] += c[0]; s[1] += c[1]; s[2] += c[2]; n++; }
    return s.map((v) => v / Math.max(1, n));
  };
  const edge = (f, y, side) => mean(f, side ? W - 3 : 1, y, 2, 1);

  // A row with nothing on it: the colour never jumps (a card's shadow grows little by little, its edge jumps).
  function bare(f, y) {
    let low = 255, high = 0;
    for (let x = 4; x < 396; x++) {
      const i = (y * W + x) * 4;
      for (let c = 0; c < 3; c++) if (Math.abs(f.px[i + c] - f.px[i + 8 + c]) > 6) return false;
      low = Math.min(low, f.px[i]); high = Math.max(high, f.px[i]);
    }
    return high - low < 56;
  }
  // The page with everything taken off it: the colours of the two ends, carried across.
  function plate(f, y, h, x = 0, w = W) {
    const c = canvas(w, h), g = c.getContext('2d'), out = g.createImageData(c.width, c.height);
    let a = null, b = null;
    const last = sheetTop(f.code) && !isWeb(f.code) ? 800 : f.h - 1;     // below that a sheet's round corners begin
    for (let j = 0; j < c.height; j++) {
      const yy = Math.min(last, f.h - 1, y + j), na = edge(f, yy, 0), nb = edge(f, yy, 1);
      if (!a || far(na, a) < 16) a = na;
      if (!b || far(nb, b) < 16) b = nb;
      for (let i = 0; i < c.width; i++) {
        const t = (x + i) / W, o = (j * c.width + i) * 4;
        for (let k = 0; k < 3; k++) out.data[o + k] = a[k] + (b[k] - a[k]) * t;
        out.data[o + 3] = 255;
      }
    }
    g.putImageData(out, 0, 0);
    return place(c, x, y, w, h);
  }
  // The same, for a small part in the middle of something: from its four sides.
  function patch(f, x, y, w, h) {
    x = Math.floor(x); y = Math.floor(y); w = Math.ceil(w); h = Math.ceil(h);
    const c = canvas(w, h), g = c.getContext('2d'), out = g.createImageData(w, h);
    const tops = [], lows = [];
    for (let i = 0; i < w; i++) { tops.push(at(f, x + i, y - 1)); lows.push(at(f, x + i, y + h)); }
    for (let j = 0; j < h; j++) {
      const l = at(f, x - 1, y + j), r = at(f, x + w, y + j), v = (j + 1) / (h + 1);
      for (let i = 0; i < w; i++) {
        const u = (i + 1) / (w + 1), o = (j * w + i) * 4;
        for (let k = 0; k < 3; k++) out.data[o + k] = (l[k] + (r[k] - l[k]) * u + tops[i][k] + (lows[i][k] - tops[i][k]) * v) / 2;
        out.data[o + 3] = 255;
      }
    }
    g.putImageData(out, 0, 0);
    return place(c, x, y, w, h);
  }
  function cut(f, x, y, w, h) {
    h = Math.min(h, f.full - y);
    const c = canvas(w * f.k, h * f.k);
    c.getContext('2d').drawImage(f.img, Math.round(x * f.k), Math.round(y * f.k), c.width, c.height, 0, 0, c.width, c.height);
    return place(c, x, y, w, h);
  }
  // Only the ink of a part (letters, icons), with its background made clear.
  function ink(f, x, y, w, h, ground) {
    const c = cut(f, x, y, w, h), g = c.getContext('2d'), d = g.getImageData(0, 0, c.width, c.height), p = d.data;
    let most = 0, color = [0, 0, 0];
    const back = ground ?? at(f, x + 1, y + 1);
    for (let i = 0; i < p.length; i += 4) { const v = far([p[i], p[i + 1], p[i + 2]], back); if (v > most) { most = v; color = [p[i], p[i + 1], p[i + 2]]; } }
    for (let i = 0; i < p.length; i += 4) {
      const v = far([p[i], p[i + 1], p[i + 2]], back);
      [p[i], p[i + 1], p[i + 2]] = color;
      p[i + 3] = most < 24 || v < 10 ? 0 : Math.min(255, v / most * 255);
    }
    g.putImageData(d, 0, 0);
    return c;
  }

  // ----- what is on a picture -----
  const noNav = (code) => (J.noNav ?? []).includes(root(code));
  const isTabRoot = (code) => D.tabs.includes(root(code));
  function navEnd(code) {
    const from = sheetTop(code);
    let y = from ? from + 18 : 54;
    for (const e of els(code)) if (e.k !== 'tab' && e !== outside(code) && e.h <= 60 && e.w < 220 && e.y >= from + 2 && e.y + e.h / 2 < from + (from ? 62 : 108)) y = Math.max(y, e.y + e.h + 6);
    if (noNav(code)) return from ? y : 54;
    return Math.max(y, from ? from + 18 : 108);
  }
  function barTop(code) {
    if (isTabRoot(code) || isWeb(code)) return 0;
    const tabs = hasTabs(code), low = tabs ? 792 : 830;
    const rows = els(code).filter((e) => e.k !== 'tab' && e !== outside(code) && e.y >= (tabs ? 700 : 690) && e.y + e.h <= (tabs ? 794 : H) && e.h >= 36 && (e.w >= 300 || (e.w >= 130 && e.y >= 715)));
    if (!rows.length) return 0;
    const wide = rows.filter((e) => e.w >= 300 || rows.some((o) => o !== e && Math.abs(o.y - e.y) < 3));
    if (!wide.length || Math.max(...wide.map((e) => e.y + e.h)) < low - 70) return 0;
    return Math.min(...wide.map((e) => (e.w >= 400 ? e.y + 12 : e.y))) - 12;
  }
  function blocks(f, y0, y1, code) {
    const busy = new Uint8Array(f.h + 1);
    y1 = Math.min(y1, f.h);
    for (let y = y0; y < y1; y++) busy[y] = bare(f, y) ? 0 : 1;
    for (const e of els(code)) if (e !== outside(code) && e.h < 220) for (let y = Math.max(y0, Math.floor(e.y)); y < Math.min(y1, e.y + e.h); y++) busy[y] = 1;
    const rows = [];
    for (let y = y0; y < y1; y++) {
      if (!busy[y]) continue;
      const last = rows[rows.length - 1];
      if (last && y - last[1] <= 9) last[1] = y; else rows.push([y, y]);
    }
    const kept = rows.filter((r) => r[1] - r[0] > 3);
    return kept.map((r, i) => [i ? Math.round((kept[i - 1][1] + r[0]) / 2) : y0, i < kept.length - 1 ? Math.round((r[1] + kept[i + 1][0]) / 2) : y1]);
  }
  const near = (c, t, d = 26) => far(c, t) < d;
  // A web page's seal stands at the left margin: rose, amber or sage, always 72 wide.
  function webSeal(f) {
    const x = 56, hits = [];
    for (let y = 44; y < 150; y++) {
      const bg = at(f, 12, y), fill = at(f, x - 26, y);
      if (far(fill, bg) < 6 || far(at(f, x + 26, y), fill) > 7 || far(at(f, x, y - 26), fill) > 7 || far(at(f, x, y + 26), fill) > 7) continue;
      if (far(at(f, x - 41, y), bg) > 5 || far(at(f, x + 41, y), bg) > 5 || far(at(f, x, y - 41), bg) > 8 || far(at(f, x, y + 41), bg) > 8) continue;
      let round = true;                                  // the whole ring of it, all around
      for (let a = 0; a < 24 && round; a++) {
        const u = Math.cos(a * Math.PI / 12), v = Math.sin(a * Math.PI / 12);
        round = far(at(f, x + 28 * u, y + 28 * v), fill) < 8 && far(at(f, x + 41 * u, y + 41 * v), bg) < 10;
      }
      if (round) hits.push(y);
    }
    if (!hits.length) return [];
    const y = hits[Math.floor(hits.length / 2)], fill = at(f, x - 26, y);
    let ink = fill;
    for (let j = y - 12; j < y + 12; j++) for (let i = x - 12; i < x + 12; i++) { const c = at(f, i, j); if (light(c) < light(ink)) ink = c; }
    return light(ink) < 130 ? [{ t: 'seal', x, y, d: 72, fill, line: at(f, x - 35, y), ink }] : [];
  }
  function seals(f) {
    if (f.seals) return f.seals;
    if (isWeb(f.code)) return (f.seals = webSeal(f));
    const hit = [], found = [];
    for (let y = 60; y < Math.min(f.h, 780); y += 2) for (let x = 10; x < W - 10; x += 2) if (near(at(f, x, y), [46, 143, 90], 34)) hit.push([x, y]);
    while (hit.length) {
      const seed = hit.pop(), box = [seed[0], seed[1], seed[0], seed[1]];
      let grew = true;
      while (grew) {
        grew = false;
        for (let i = hit.length - 1; i >= 0; i--) {
          const [x, y] = hit[i];
          if (x >= box[0] - 13 && x <= box[2] + 13 && y >= box[1] - 13 && y <= box[3] + 13) {
            hit.splice(i, 1); grew = true;
            box[0] = Math.min(box[0], x); box[1] = Math.min(box[1], y); box[2] = Math.max(box[2], x); box[3] = Math.max(box[3], y);
          }
        }
      }
      const w = box[2] - box[0] + 2, h = box[3] - box[1] + 2;
      if (w < 48 || w > 82 || Math.abs(w - h) > 5) continue;
      const cx = (box[0] + box[2]) / 2 + .5, cy = (box[1] + box[3]) / 2 + .5, inside = at(f, cx - w * .33, cy), corner = at(f, box[0] + 3, box[1] + 3);
      if (light(inside) > 205 && inside[1] > inside[0] + 4 && far(inside, corner) > 6) found.push({ t: 'seal', x: cx, y: cy, d: [56, 64, 72, 76].reduce((a, b) => (Math.abs(b - w) < Math.abs(a - w) ? b : a)), fill: inside, line: [46, 143, 90] });
    }
    return (f.seals = found.slice(0, 1));
  }
  function hero(f) {
    if (f.hero !== undefined) return f.hero;
    f.hero = null;
    let a = -1;
    for (let y = 60; y <= Math.min(f.h, 792); y++) {
      const dark = y < Math.min(f.h, 792) && light(at(f, 27, y)) < 80 && light(at(f, 375, y)) < 90 && light(at(f, 10, y)) > 120;
      if (dark && a < 0) a = y;
      if (!dark && a >= 0) {
        if (y - a > 60) {
          let t = a, b = y - 1;
          while (t > a - 34 && light(at(f, 201, t - 1)) < 110) t--;
          while (b < y + 34 && b < f.h - 1 && light(at(f, 201, b + 1)) < 110) b++;
          f.hero = { x: 20, y: t, w: 362, h: b - t + 1, cut: b >= 785 };
          break;
        }
        a = -1;
      }
    }
    return f.hero;
  }
  function toast(f) {
    if (f.toast !== undefined) return f.toast;
    f.toast = null;
    if (light(at(f, 8, 90)) < 60) return null;
    let a = -1, b = -1;
    for (let y = 54; y < 150; y++) {
      let n = 0, all = 0;
      for (let x = 34; x < 368; x += 4) { all++; if (light(at(f, x, y)) < 48) n++; }
      if (n / all > (a < 0 ? .85 : .3)) { if (a < 0) a = y; b = y; } else if (a >= 0) break;
    }
    if (a > 0 && b - a > 36 && b - a < 84) f.toast = { x: 20, y: a, w: 362, h: b - a + 1 };
    return f.toast;
  }
  function caret(f, code) {
    if (f.caret !== undefined) return f.caret;
    f.caret = null;
    for (const e of els(code)) {
      if (e.k !== 'field' || f.caret) continue;
      const back = at(f, e.x + e.w - 12, e.y + e.h / 2);
      const runAt = (x) => { let n = 0, best = 0, end = 0; for (let y = e.y - 4; y < Math.min(e.y + e.h + 4, f.h - 1); y++) { if (far(at(f, x, y), back) > 30) { n++; if (n > best) { best = n; end = y; } } else n = 0; } return [best, end]; };
      for (let x = e.x + 5; x < e.x + e.w - 14; x++) {
        const [n, end] = runAt(x);
        if (n < 17 || n > 44 || runAt(x - 3)[0] > 8) continue;
        f.caret = { x: x - 1, y: end - n + 1, w: 4, h: n, color: at(f, x, end - n / 2), back };
        break;
      }
    }
    return f.caret;
  }
  // The picture's colour of a switch says if it is on.
  function switches(f, code) {
    if (f.switches) return f.switches;
    const all = [];
    for (const e of els(code)) {
      if (e.k !== 'switch') continue;
      const s = { x: e.x + e.w - 61.5, y: e.y + (e.h - 28) / 2, w: 63, h: 28 };
      if (s.y + 28 > f.h || s.y < 0) continue;
      const many = all.length;
      for (const dx of [0, -2, 2]) {
        const l = at(f, s.x + dx + 8, s.y + 4.5), r = at(f, s.x + dx + 55, s.y + 4.5);
        const on = l[1] > l[0] + 40 && light(l) < 150, off = !on && light(r) > 150 && light(r) < 225 && far(r, [r[0], r[0], r[0]]) < 10;
        if (on || off) { all.push({ ...s, x: s.x + dx, on, el: e }); break; }
      }
      if (all.length > many) continue;
      for (const on of [true, false]) {                  // not in the middle of its row: look for its colour
        const b = [W, f.h, 0, 0];
        let n = 0;
        for (let y = Math.max(0, e.y); y < Math.min(f.h, e.y + e.h); y++) for (let x = e.x + e.w - 92; x < Math.min(W, e.x + e.w + 4); x++) {
          const c = at(f, x, y), hit = on ? c[1] > c[0] + 40 && light(c) < 150 : light(c) > 176 && light(c) < 200 && far(c, [c[0], c[0], c[0]]) < 6;
          if (hit) { n++; b[0] = Math.min(b[0], x); b[1] = Math.min(b[1], y); b[2] = Math.max(b[2], x); b[3] = Math.max(b[3], y); }
        }
        const w = b[2] - b[0] + 1, h = b[3] - b[1] + 1;
        if (n > 250 && w > 56 && w < 67 && h > 24 && h < 31) { all.push({ x: (b[0] + b[2] + 1) / 2 - 31.5, y: (b[1] + b[3] + 1) / 2 - 14, w: 63, h: 28, on, el: e }); break; }
      }
    }
    return (f.switches = all);
  }
  // Parts side by side that touch: a segmented control, and which one is white.
  function segments(f, code) {
    if (f.segments) return f.segments;
    const rows = [], groups = [];
    for (const e of els(code)) {
      if (e.k === 'tab' || e.k === 'menuItem' || e.h < 28 || e.h > 48 || e.w < 60) continue;
      const row = rows.find((r) => Math.abs(r[0].y - e.y) < 2 && Math.abs(r[0].h - e.h) < 2);
      if (row) row.push(e); else rows.push([e]);
    }
    for (const row of rows) {
      row.sort((a, b) => a.x - b.x);
      let part = [row[0]];
      const close = () => {
        if (part.length < 2) return;
        const y = part[0].y + part[0].h / 2;
        // the middle tone above and below the letters: around them JPEG is as bright as the thumb
        const clear = (e) => { const c = []; for (const dy of [-9, -8, 8, 9]) for (let x = e.x + 8; x < e.x + e.w - 8; x++) c.push(at(f, x, y + dy)); c.sort((p, q) => light(p) - light(q)); return c[c.length >> 1]; };
        const tone = part.map((e) => light(clear(e))), best = tone.indexOf(Math.max(...tone)), rest = tone.filter((_, i) => i !== best);
        if (tone[best] - Math.max(...rest) < 8 || Math.max(...rest) - Math.min(...rest) > 8) return;
        const on = part[best], white = clear(on), other = part[best ? 0 : 1], track = clear(other);
        const span = (x, c) => { let a = y, b = y; while (a > y - 24 && far(at(f, x, a - 1), c) < 9) a--; while (b < y + 24 && far(at(f, x, b + 1), c) < 9) b++; return [a, b + 1]; };
        // a column that crosses a letter stops short: the longest one is the height
        const tall = (e, c) => { let m = null; for (let x = e.x + 8; x < e.x + e.w - 8; x += 3) { const q = span(x, c); if (!m || q[1] - q[0] > m[1] - m[0]) m = q; } return m; };
        const u = tall(other, track), t = [u[0] + 2, u[1] - 2];      // the thumb is 2 pt inside its track
        groups.push({ cells: part, best, white, track, thumb: { x: on.x + 2, y: t[0], w: on.w - 4, h: t[1] - t[0] }, box: { x: part[0].x, y: u[0], w: part[part.length - 1].x + part[part.length - 1].w - part[0].x, h: u[1] - u[0] } });
      };
      for (const e of row.slice(1)) { const last = part[part.length - 1]; if (e.x - last.x - last.w < 3 && e.x - last.x - last.w > -8) part.push(e); else { close(); part = [e]; } }
      close();
    }
    return (f.segments = groups);
  }

  // ----- the pictures that will be needed next -----
  const kept = new Map();
  const ready = (img) => {
    if (!img) return Promise.resolve();
    if (img.complete && img.naturalWidth) return img.decode ? img.decode().catch(() => {}) : Promise.resolve();
    return new Promise((ok) => img.addEventListener('load', () => (img.decode ? img.decode().then(ok, ok) : ok()), { once: true }));
  };
  function soon(code) {
    if (!code || !D.screens[code]?.f || kept.has(code)) return;
    kept.set(code, P.picture(D.screens[code].f, ''));
    if (kept.size > 14) kept.delete(kept.keys().next().value);
  }
  const ahead = (code) => { soon(code); return facts(code, kept.get(code)); };

  // ----- one movement at a time -----
  const A = (r, n, frames, options) => { const a = n.animate(frames, { fill: 'both', ...options }); r.anims.push(a); return a; };
  const made = (r, n, where) => { r.made.push(n); (where ?? phone).insertBefore(n, where ? null : note); return n; };
  function settle(keep) {
    const r = run;
    if (!r) return;
    run = null;
    for (const a of r.anims) a.cancel();
    for (const n of r.made) n.remove();
    for (const l of layers()) if (l !== r.next && l !== keep) l.remove();
    r.next.classList.remove('mo-wait', 'mo-edge', 'mo-clip');
    for (const k of ['clipPath', 'transformOrigin', 'zIndex', 'pointerEvents']) r.next.style[k] = '';
    for (const fn of r.after) fn();
    if (spare && !keep) { spare.remove(); spare = null; }
  }
  const finish = (r, anim) => { const end = () => { if (run === r) settle(); }; anim.onfinish = end; setTimeout(end, 1600); };

  // ----- which movement -----
  const steps = (p, c) => (J.steps ?? []).find((row) => row.some((x) => x === root(p) || x === p) && row.some((x) => x === root(c) || x === c));
  const scrollOf = (p, c) => (D.screens[p]?.below === c || D.screens[c]?.above === p ? 1 : D.screens[p]?.above === c || D.screens[c]?.below === p ? -1 : 0);
  function isCover(code) {
    if ((J.covers ?? []).includes(code) || (J.covers ?? []).includes(root(code))) return true;
    if (hasBack(code) || hasTabs(code) || outside(code)) return false;
    return els(code).some((e) => e.x < 40 && e.y < 112 && e.y > 50 && e.w <= 90 && e.to === 'dismiss');
  }
  function kindOf(p, c, how) {                           // how c arrives over p
    if (how === 'tab') return 'tab';
    const said = J.pairs?.[p + '>' + c] ?? J.how?.[c];
    if (said) return said;
    const drawn = document.getElementById('b-' + c)?.content;
    if (isWeb(c)) return (D.hot[c] && outside(c)) || drawn?.querySelector('.phn > .sheet,.phn > .menu,.phn > .ask') ? 'websheet' : scrollOf(p, c) ? 'scroll' : 'fade';
    if (isWeb(p)) return drawn || how !== 'push' ? 'fade' : 'push';
    if (drawn) {
      const from = document.getElementById('b-' + p)?.content, sheet = drawn.querySelector('.phn > .sheet');
      if (how === 'replace' || (root(p) === root(c) && how === 'push')) return 'state';
      if (drawn.querySelector('.phn > .menu,.phn > .ask')) return 'pop';
      if (sheet) return from?.querySelector('.phn > .sheet') && how !== 'sheet' ? (how === 'push' ? 'sheetpush' : 'state') : 'sheet';
      if (how === 'push' && (from?.querySelector('.phn > .sheet') || sheetTop(p))) return 'reveal';
      if (how === 'push' && drawn.querySelector('.toast') && !from?.querySelector('.toast')) return 'return';   // done: back where she was, with the notice
      return how === 'sheet' ? 'cover' : how === 'menu' ? 'fade' : how === 'cover' ? 'cover' : 'push';
    }
    if (!D.screens[c]?.f) return 'push';
    if (isPop(c)) return 'pop';
    if (isPop(p)) return 'fade';
    if (how === 'replace' && scrollOf(p, c)) return 'scroll';
    if (steps(p, c)) return root(p) === root(c) ? 'state' : 'step';
    if (scrollOf(p, c)) return 'scroll';
    const oc = outside(c), op = D.hot[p] ? outside(p) : null;
    if (oc) {
      if (op && op.h === oc.h) return root(p) === root(c) ? 'state' : hasBack(c) ? 'sheetpush' : hasBack(p) && !hasBack(c) ? 'sheetpop' : p.slice(0, 2) === c.slice(0, 2) ? 'state' : 'sheet';
      return 'sheet';
    }
    if (op && op.h < 700) return 'reveal';
    if (root(p) === root(c)) return 'state';
    if (how === 'replace') return 'state';
    if (isCover(c)) return isCover(p) && root(p) === root(c) ? 'state' : 'cover';
    if (isCover(p) && hasTabs(c)) return 'uncover';
    return 'push';
  }

  function enter({ next, old, how, back }) {
    if (calm.matches || !next.animate) return false;
    const held = hold;
    hold = null;
    settle(next);
    old = layers().filter((l) => l !== next).pop() ?? null;
    const r = run = { next, old, time: performance.now(), anims: [], made: [], after: [], how, back, code: next.dataset.code, from: old?.dataset.code };
    const tap = spot && performance.now() - spot.time < 900 ? spot : null;
    if (tap && !back && r.code) anchors.set(r.code, tap);
    r.tap = back ? anchors.get(r.from) : tap;
    if (old) { next.classList.add('mo-wait'); old.style.pointerEvents = 'none'; }
    const img = image(next), loaded = ready(img), base = old && !held && !back && how !== 'tab' && how !== 'none' && isPop(r.from) ? beneath(r) : null;
    let late = true, close = !base;
    loaded.then(() => { late = false; });
    if (base) ready(image(base)).then(() => { close = true; });
    Promise.race([base ? Promise.all([loaded, ready(image(base))]) : loaded, wait(old ? 320 : 60)]).then(() => {
      if (run !== r) return;
      const menu = base && close ? r.old : null;         // a choice in a menu: the menu goes, then comes the screen
      if (menu) { delete base.dataset.gone; r.old = base; r.from = base.dataset.code; } else base?.remove();
      next.classList.remove('mo-wait');
      r.late = late && Boolean(img);
      if (r.late) skeleton(next, loaded);
      if (held) { swapIn(r, held, loaded); return; }
      r.kind = !old ? 'none' : how === 'none' ? 'none' : back ? kindOf(r.code, r.from, how) : kindOf(r.from, r.code, how);
      try { (go[r.kind] ?? go.push)(r); if (menu) closeMenu(r, menu); } catch (error) { console.warn('motion', r.kind, error); settle(); }
      if (r.slow) return;
      if (!r.late) dress(r); else loaded.then(() => { if (top() === next) dress(r, true); });
    });
    return true;
  }
  // The screen a menu was opened on. The menu leaves the way back too: going back never opens it again.
  function beneath(r) {
    const stack = P.stack(), i = stack.map((s) => P.shown(s.code)).lastIndexOf(r.from);
    if (i < 1 || i >= stack.length - 1) return null;
    const code = P.shown(stack[i - 1].code);
    if (!D.screens[code]?.f || D.boards[code]) return null;
    stack.splice(i, 1);
    const n = P.layer(code);
    n.dataset.gone = '1';
    n.style.pointerEvents = 'none';
    phone.insertBefore(n, r.old);
    return n;
  }
  function closeMenu(r, menu) {
    const all = layers(), over = ['push', 'cover', 'sheet', 'zoom', 'websheet'].includes(r.kind) && all.indexOf(r.next) > all.indexOf(r.old);
    phone.insertBefore(menu, over ? r.next : note);
    const q = bubbleOf(menu, r.old);
    if (q) shrink(r, menu, q, anchors.get(menu.dataset.code)); else A(r, menu, [{ opacity: 1 }, { opacity: 0 }], { duration: 160, easing: 'ease-in' });
  }
  function swapIn(r, held, loaded) {                     // the finger already did the movement
    r.next.classList.add('mo-wait');
    r.kind = held.kind;
    loaded.then(() => {
      if (run !== r) return;
      r.next.classList.remove('mo-wait');
      if (held.kind === 'page') { turned(r); dress(r); held.stage?.remove(); return; }
      dress(r);
      requestAnimationFrame(() => { held.stage?.remove(); if (run === r) settle(); });
    });
  }

  function turned(r) {                                   // a new day: its page is in place, its header changes
    const a = of(r.old), b = of(r.next), o = { duration: 300, easing: EASE };
    if (!a || !b) { settle(); return; }
    const y0 = J.pager?.[r.from]?.y ?? 276, head = made(r, div('mo-view', 0, 0, W, y0)), was = cut(a, 0, 0, W, y0);
    head.append(was);
    thumbs(r, a, b, o);
    finish(r, A(r, was, [{ opacity: 1 }, { opacity: 0 }], o));
  }

  // After the movement: what the screen itself does when it appears.
  function dress(r, late) {
    const { next, code } = r, f = of(next), fresh = !r.back && code !== r.from;
    const pair = D.replaces[r.from] === code || D.replaces[code] === r.from;
    const sameScreen = ['state', 'scroll', 'pop', 'page'].includes(r.kind);
    let arrives = fresh && !sameScreen && !late && !pair && !['reveal', 'uncover', 'return'].includes(r.kind);
    if (arrives && r.how === 'tab') { arrives = !seenTabs.has(code); }
    if (D.tabs.includes(code)) seenTabs.add(code);
    const timing = arrives ? arrive(next, f, code) : null;
    if (f) compare(next, code);
    if (f) effects(next, f, code, { fresh: fresh && !pair, timing, direct: r.how === 'none', from: r.from, kind: r.kind });
    else if (board(next)) boardEffects(next, { fresh, direct: r.how === 'none' });
    const s = D.screens[code];
    for (const c of [s?.below, s?.above, J.pager?.[code]?.next, J.pager?.[code]?.prev]) soon(c);
    const stack = P.stack();
    if (stack.length > 1) soon(P.shown(stack[stack.length - 2].code));
    const long = isLong(next);
    next.style.touchAction = long || board(next) ? 'pan-y' : 'none';
  }

  // ----- the movements -----
  const go = {
    none(r) { settle(); r.anims = []; },
    push(r) { slide(r, r.back); },
    return(r) { slide(r, !r.back); },
    uncover(r) { if (r.back) go.cover({ ...r, back: false }); else lower(r); },
    tab(r) { finish(r, A(r, r.next, [{ opacity: 0 }, { opacity: 1 }], { duration: 250, easing: 'ease-out' })); },
    fade(r) { finish(r, A(r, r.next, [{ opacity: 0 }, { opacity: 1 }], { duration: isWeb(r.code) ? 200 : 280, easing: isWeb(r.code) ? 'ease' : EASE })); },
    cover(r) {
      if (r.back) { lower(r); return; }
      const dim = made(r, div('mo-dim'));
      phone.insertBefore(dim, r.next);
      A(r, dim, [{ opacity: 0 }, { opacity: .1 }], { duration: 500, easing: IOS });
      finish(r, A(r, r.next, [{ transform: 'translateY(100%)' }, { transform: 'none' }], { duration: 500, easing: IOS }));
    },
    reveal(r) { if (r.back) sheetUp(r); else sheetDown(r); },
    sheet(r) { if (r.back) sheetDown(r); else sheetUp(r); },
    websheet(r) { if (r.back) sheetDown(r); else sheetUp(r); },
    sheetpop(r) { insideSheet(r, !r.back); },
    sheetpush(r) { insideSheet(r, r.back); },
    pop(r) { bubble(r); },
    zoom(r) { zoom(r); },
    flash(r) { go.fade(r); if (!r.back) flash(); },
    state(r, paged) { change(r, paged); },
    scroll(r) { scrollTo(r); },
    step(r) { stepTo(r); },
    working(r) { working(r); },
  };

  function slide(r, back) {
    const over = back ? r.old : r.next, under = back ? r.next : r.old;
    phone.insertBefore(under, over);
    over.classList.add('mo-edge');
    r.after.push(() => under.classList.remove('mo-edge'));
    const dim = made(r, div('mo-dim'));
    phone.insertBefore(dim, over);
    fixedBars(r);
    const o = { duration: back ? 440 : 500, easing: IOS };
    A(r, under, back ? [{ transform: 'translateX(-30%)' }, { transform: 'none' }] : [{ transform: 'none' }, { transform: 'translateX(-30%)' }], o);
    A(r, dim, [{ opacity: back ? .1 : 0 }, { opacity: back ? 0 : .1 }], o);
    finish(r, A(r, over, back ? [{ transform: 'none' }, { transform: 'translateX(100%)' }] : [{ transform: 'translateX(100%)' }, { transform: 'none' }], o));
  }
  // The clock and the tab bar do not travel with the pages.
  function fixedBars(r) {
    const a = of(r.old), b = of(r.next);
    if (!a || !b || isWeb(r.code) || isWeb(r.from) || sheetTop(r.code) || sheetTop(r.from)) return;
    const tabs = hasTabs(r.code) && hasTabs(r.from);
    for (const [layer, f] of [[r.old, a], [r.next, b]]) {
      const box = pic(layer), hots = box.querySelector('.pl-hot');
      const add = (n) => { n.classList.add('mo-x'); r.made.push(n); box.insertBefore(n, hots); };
      add(plate(f, 14, 38));
      if (tabs) add(plate(f, 786, 72, 16, 370));
    }
    made(r, div('mo-fix', 0, 0, W, H)).append(ink(b, 0, 14, W, 38, edge(b, 30, 0)));
    if (tabs) {
      const bar = div('mo-tabbar', 20, 791, 362, 62);
      const c = cut(b, 20, 791, 362, 62);
      c.style.left = c.style.top = 0;
      bar.append(c);
      r.made[r.made.length - 1].append(bar);
      r.tabs = true;
    }
  }
  function lower(r) {                                    // a cover goes down and shows what was under it
    phone.insertBefore(r.next, r.old);
    finish(r, A(r, r.old, [{ transform: 'none' }, { transform: 'translateY(100%)' }], { duration: 420, easing: IOS }));
  }

  // ----- sheets -----
  function sheetShape(layer, other) {
    const b = board(layer), code = layer.dataset.code;
    if (b) return null;
    const t = sheetTop(code);
    if (t) return { y: t, x: 0, b: 0, r: isWeb(code) ? 30 : 38 };
    const box = other ? difference(of(other), of(layer)) : null;
    return box ? { y: box.y, x: Math.max(0, Math.min(box.x, W - box.x - box.w)), b: Math.max(0, H - box.y - box.h), r: 38 } : { y: 0, x: 0, b: 0, r: 0 };
  }
  const clipOf = (q) => { const s = S(); return 'inset(' + q.y * s + 'px ' + q.x * s + 'px ' + q.b * s + 'px ' + q.x * s + 'px round ' + q.r * s + 'px ' + q.r * s + 'px ' + (q.b ? q.r * s + 'px ' + q.r * s + 'px' : '0 0') + ')'; };
  function dimOf(sheet, under, q) {
    const a = of(sheet), b = of(under);
    if (!a || !b || !q || q.y < 20) return .2;
    const y = Math.max(4, Math.min(56, q.y) - 46), la = light(mean(a, 150, y, 100, 10)), lb = light(mean(b, 150, y, 100, 10));
    return Math.max(.08, Math.min(.5, 1 - la / Math.max(20, lb)));
  }
  function sheetParts(r, sheet, under) {
    const b = board(sheet), web = isWeb(sheet.dataset.code), scrim = made(r, div('mo-dim' + (web ? ' mo-web' : '')));
    if (b) {
      const s = b.querySelector(':scope > .sheet');
      if (s) {
        scrim.style.background = getComputedStyle(b).backgroundColor;
        b.classList.add('mo-see');
        r.after.push(() => b.classList.remove('mo-see'));
        return { scrim, n: s, k: 1, up: '100%' };
      }
      return { scrim, n: sheet, k: .2, up: '100%' };
    }
    const q = r.shape ?? sheetShape(sheet, under);
    if (web) scrim.style.background = 'rgba(46,51,41,.38)';
    sheet.style.clipPath = clipOf(q);
    return { scrim, n: sheet, k: web ? 1 : dimOf(sheet, under, q), up: (H - q.y) * S() + 'px' };
  }
  function sheetUp(r) {
    const p = sheetParts(r, r.next, r.old), web = isWeb(r.code), o = web ? { duration: 460, easing: EASE } : { duration: 500, easing: IOS };
    phone.insertBefore(p.scrim, r.next);
    A(r, p.scrim, [{ opacity: 0 }, { opacity: p.k }], { duration: 280, easing: 'ease' });
    finish(r, A(r, p.n, [{ transform: 'translateY(' + p.up + ')' }, { transform: 'none' }], o));
  }
  function sheetDown(r) {
    phone.insertBefore(r.next, r.old);
    const p = sheetParts(r, r.old, r.next);
    phone.insertBefore(p.scrim, r.old);
    A(r, p.scrim, [{ opacity: p.k }, { opacity: 0 }], { duration: 320, easing: 'ease' });
    finish(r, A(r, p.n, [{ transform: 'none' }, { transform: 'translateY(' + p.up + ')' }], { duration: 400, easing: IOS }));
  }
  // A page pushed inside a sheet: the sheet stays, its page slides.
  function insideSheet(r, back) {
    const s = S(), y = sheetTop(r.code) || sheetTop(r.from);
    if (!y) {
      const a = board(r.old)?.querySelector(':scope > .sheet'), b = board(r.next)?.querySelector(':scope > .sheet');
      if (a && b) { for (const x of [a, b]) { x.style.overflow = 'hidden'; r.after.push(() => { x.style.overflow = ''; }); } boardSlide(r, a, b, back); return; }
      slide(r, back);
      return;
    }
    for (const l of [r.old, r.next]) l.style.clipPath = 'inset(' + y * s + 'px 0 0 0 round ' + 38 * s + 'px ' + 38 * s + 'px 0 0)';
    const still = made(r, div('mo-fix', 0, 0, W, y + 40)), f = of(r.next);
    if (f) still.append(cut(f, 0, 0, W, y + 40));
    phone.insertBefore(still, layers()[0]);
    const wrap = made(r, div('mo-fix mo-low', 0, 0, W, H));
    wrap.style.background = f ? rgb(at(f, W / 2, y + 12)) : 'transparent';
    wrap.style.clipPath = r.next.style.clipPath;
    phone.insertBefore(wrap, layers()[0]);
    const over = back ? r.old : r.next, under = back ? r.next : r.old, o = { duration: back ? 440 : 500, easing: IOS };
    phone.insertBefore(under, over);
    A(r, under, back ? [{ transform: 'translateX(-30%)', opacity: .6 }, { transform: 'none', opacity: 1 }] : [{ transform: 'none', opacity: 1 }, { transform: 'translateX(-30%)', opacity: .6 }], o);
    finish(r, A(r, over, back ? [{ transform: 'none' }, { transform: 'translateX(100%)' }] : [{ transform: 'translateX(100%)' }, { transform: 'none' }], o));
  }
  function boardSlide(r, a, b, back) {
    const parts = (n) => [...n.children].filter((c) => !c.classList.contains('grab'));
    const o = { duration: back ? 440 : 500, easing: IOS };
    for (const n of parts(a)) A(r, n, [{ translate: '0' }, { translate: back ? '402px 0' : '-120px 0', opacity: back ? 1 : 0 }], o);
    let last;
    for (const n of parts(b)) last = A(r, n, [{ translate: back ? '-120px 0' : '402px 0', opacity: back ? 0 : 1 }, { translate: '0', opacity: 1 }], o);
    if (last) finish(r, last); else settle();
  }

  // ----- menus, dialogs, alerts -----
  // The part of b that is not in a: the largest piece, in points.
  function difference(a, b) {
    if (!a || !b) return null;
    const key = a.code + '>' + b.code;
    if (taken.get(b)?.key === key) return taken.get(b).box;
    const C = 6, cols = Math.floor(W / C), rows = Math.floor(Math.min(a.h, b.h, H) / C), g = new Float32Array(cols * rows);
    const ratio = [];
    for (let j = 0; j < rows; j += 2) for (let i = 0; i < cols; i += 3) ratio.push((light(mean(b, i * C, j * C, C, C)) + 1) / (light(mean(a, i * C, j * C, C, C)) + 1));
    ratio.sort((x, y) => x - y);
    const k = ratio[Math.floor(ratio.length / 2)], shade = k < .96 ? k : 1;
    for (let j = 0; j < rows; j++) for (let i = 0; i < cols; i++) {
      let s = 0;
      for (let y = 1; y < C; y += 2) for (let x = 1; x < C; x += 2) s += far(at(a, i * C + x, j * C + y).map((v) => v * shade), at(b, i * C + x, j * C + y));
      g[j * cols + i] = s / 9 > 9 ? 1 : 0;
    }
    let best = null;
    const seen = new Uint8Array(g.length);
    for (let i = 0; i < g.length; i++) {
      if (!g[i] || seen[i]) continue;
      const todo = [i], box = [cols, rows, 0, 0];
      let n = 0;
      seen[i] = 1;
      while (todo.length) {
        const c = todo.pop(), x = c % cols, y = (c - x) / cols;
        n++;
        box[0] = Math.min(box[0], x); box[1] = Math.min(box[1], y); box[2] = Math.max(box[2], x); box[3] = Math.max(box[3], y);
        for (let dy = -2; dy <= 2; dy++) for (let dx = -2; dx <= 2; dx++) {
          const nx = x + dx, ny = y + dy, q = ny * cols + nx;
          if (nx >= 0 && ny >= 0 && nx < cols && ny < rows && g[q] && !seen[q]) { seen[q] = 1; todo.push(q); }
        }
      }
      if (!best || n > best.n) best = { n, x: box[0] * C, y: box[1] * C, w: (box[2] - box[0] + 1) * C, h: (box[3] - box[1] + 1) * C };
    }
    if (best) best.shade = shade;
    taken.set(b, { key, box: best });
    return best;
  }
  function bubbleOf(layer, other) {
    const code = layer.dataset.code, items = els(code).filter((e) => e.k === 'menuItem'), f = of(layer), box = difference(of(other), f);
    if (J.bubble?.[code]) { const [x, y, w, h] = J.bubble[code]; return { x, y, w, h, shade: box?.shade ?? 1 }; }
    if (items.length) {
      const x = Math.min(...items.map((e) => e.x)), y = Math.min(...items.map((e) => e.y));
      const b = { x: x - 4, y: y - 12, w: Math.max(...items.map((e) => e.x + e.w)) - x + 8, h: Math.max(...items.map((e) => e.y + e.h)) - y + 24, shade: box?.shade ?? 1 };
      if (box && box.w < 390 && box.h < 700 && box.x < b.x + 30) { b.w = Math.max(b.w, box.x + box.w - b.x); }
      return b;
    }
    if (!box || box.w * box.h > W * H * .72) return null;
    return box;
  }
  function bubble(r) {
    const back = r.back, over = back ? r.old : r.next, under = back ? r.next : r.old, s = S();
    const b = board(over);
    if (b) { boardBubble(r, b, back); return; }
    phone.insertBefore(under, over);
    const q = bubbleOf(over, under);
    if (!q) {
      const a = A(r, over, back ? [{ opacity: 1 }, { opacity: 0 }] : [{ opacity: 0 }, { opacity: 1 }], { duration: 220, easing: 'ease-out' });
      finish(r, a);
      return;
    }
    if (q.y + q.h > 846 && q.w > 340) {                  // a short sheet, not a bubble
      r.shape = { y: q.y, x: Math.max(0, Math.min(q.x, W - q.x - q.w)), b: Math.max(0, H - q.y - q.h), r: 38 };
      if (back) sheetDown(r); else sheetUp(r);
      return;
    }
    const dim = made(r, div('mo-dim'));
    phone.insertBefore(dim, over);
    if (q.shade < 1) A(r, dim, [{ opacity: back ? 1 - q.shade : 0 }, { opacity: back ? 0 : 1 - q.shade }], { duration: 260, easing: 'ease' });
    if (back) finish(r, shrink(r, over, q, r.tap));
    else {
      const alert = frame(over, q, r.tap), small = alert ? 1.14 : .22;
      A(r, over, [{ opacity: 0 }, { opacity: 1 }], { duration: 160, easing: 'ease-out' });
      finish(r, A(r, over, [{ transform: 'scale(' + small + ')' }, { transform: 'scale(1)' }], { duration: alert ? 340 : 520, easing: alert ? IOS : SPRING }));
    }
  }
  // Only the bubble is seen of its layer, and it grows from where the finger was (an alert, from its middle).
  function frame(over, q, t) {
    const s = S(), alert = q.shade < 1 && Math.abs(q.x + q.w / 2 - W / 2) < 14 && !els(over.dataset.code).some((e) => e.k === 'menuItem');
    const x = alert || !t ? q.x + q.w / 2 : Math.max(q.x - 10, Math.min(q.x + q.w + 10, t.x)), y = alert || !t ? q.y + q.h / 2 : Math.max(q.y - 10, Math.min(q.y + q.h + 10, t.y));
    over.style.clipPath = 'inset(' + q.y * s + 'px ' + (W - q.x - q.w) * s + 'px ' + Math.max(0, H - q.y - q.h) * s + 'px ' + q.x * s + 'px round ' + Math.min(30, q.h / 2) * s + 'px)';
    over.style.transformOrigin = x * s + 'px ' + y * s + 'px';
    return alert;
  }
  function shrink(r, over, q, t) {
    if (q.y + q.h > 846 && q.w > 340) {
      over.style.clipPath = clipOf({ y: q.y, x: Math.max(0, Math.min(q.x, W - q.x - q.w)), b: Math.max(0, H - q.y - q.h), r: 38 });
      return A(r, over, [{ transform: 'none' }, { transform: 'translateY(' + (H - q.y) * S() + 'px)' }], { duration: 360, easing: IOS });
    }
    const alert = frame(over, q, t);
    A(r, over, [{ opacity: 1 }, { opacity: 0 }], { duration: 200, delay: alert ? 0 : 60, easing: 'ease-in' });
    return A(r, over, [{ transform: 'scale(1)' }, { transform: 'scale(' + (alert ? .97 : .35) + ')' }], { duration: 260, easing: IOS });
  }
  function boardBubble(r, b, back) {
    phone.insertBefore(back ? r.next : r.old, back ? r.old : r.next);
    const box = b.querySelector(':scope > .menu,:scope > .ask'), dim = b.querySelector(':scope > .dim'), s = S();
    if (dim) A(r, dim, [{ opacity: back ? 1 : 0 }, { opacity: back ? 0 : 1 }], { duration: 240, easing: 'ease' });
    const q = box.getBoundingClientRect(), p = phone.getBoundingClientRect(), alert = box.classList.contains('alx'), t = alert ? null : r.tap;
    const x = t ? Math.max(0, Math.min(box.offsetWidth, t.x - (q.left - p.left) / s)) : box.offsetWidth / 2, y = t ? Math.max(0, Math.min(box.offsetHeight, t.y - (q.top - p.top) / s)) : box.offsetHeight / 2;
    box.style.transformOrigin = x + 'px ' + y + 'px';
    A(r, box, back ? [{ opacity: 1 }, { opacity: 0 }] : [{ opacity: 0 }, { opacity: 1 }], { duration: back ? 220 : 160, easing: 'ease-out' });
    finish(r, A(r, box, back ? [{ scale: 1 }, { scale: alert ? .97 : .35 }] : [{ scale: alert ? 1.14 : .22 }, { scale: 1 }], { duration: back ? 260 : alert ? 340 : 520, easing: back || alert ? IOS : SPRING }));
  }

  // ----- a photo that grows out of its small picture -----
  function zoom(r) {
    const back = r.back, over = back ? r.old : r.next, s = S(), z = J.zoom?.[over.dataset.code] ?? {};
    const t = z.from ?? (r.tap?.frame ? [r.tap.frame.x, r.tap.frame.y, r.tap.frame.w, r.tap.frame.h] : null);
    if (!t) { go.cover(r); return; }
    phone.insertBefore(back ? r.next : r.old, over);
    const [px, py, pw, ph] = z.photo ?? [0, 0, W, H], k = t[2] / pw, side = t[3] / k;
    const cy = py + ph / 2, dx = t[0] + t[2] / 2 - (px + pw / 2), dy = t[1] + t[3] / 2 - cy;
    const insetY = cy - side / 2, r0 = z.round ? pw / 2 : 18 / k;
    const small = { transform: 'translate(' + dx * s + 'px,' + dy * s + 'px) scale(' + k + ')', clipPath: 'inset(' + Math.max(0, insetY) * s + 'px ' + (W - px - pw) * s + 'px ' + Math.max(0, H - insetY - side) * s + 'px ' + px * s + 'px round ' + r0 * s + 'px)' };
    const large = { transform: 'none', clipPath: 'inset(0px 0px 0px 0px round ' + 40 * s + 'px)' };
    over.style.transformOrigin = (px + pw / 2) * s + 'px ' + cy * s + 'px';
    const dim = made(r, div('mo-dim'));
    phone.insertBefore(dim, over);
    A(r, dim, [{ opacity: back ? .25 : 0 }, { opacity: back ? 0 : .25 }], { duration: 360, easing: 'ease' });
    A(r, over, back ? [{ opacity: 1, offset: 0 }, { opacity: 1, offset: .7 }, { opacity: 0, offset: 1 }] : [{ opacity: 0 }, { opacity: 1, offset: .25 }, { opacity: 1 }], { duration: 440 });
    finish(r, A(r, over, back ? [large, small] : [small, large], { duration: back ? 420 : 480, easing: IOS }));
  }

  // ----- a change in place -----
  function rowsOf(f) {                                   // each row of points as 24 numbers
    if (f.rows) return f.rows;
    const n = 24, out = new Float32Array(f.h * n);
    for (let y = 0; y < f.h; y++) for (let b = 0; b < n; b++) {
      let s = 0, c = 0;
      for (let x = 4 + b * 16; x < 4 + (b + 1) * 16; x += 2) { const i = (y * W + x) * 4; s += f.px[i] * .3 + f.px[i + 1] * .59 + f.px[i + 2] * .11; c++; }
      out[y * n + b] = s / c;
    }
    const soft = new Float32Array(out.length);           // a part that moved by a third of a point must still be the same part
    for (let y = 0; y < f.h; y++) for (let b = 0; b < n; b++) {
      let s = 0;
      for (let d = -2; d <= 2; d++) s += out[Math.max(0, Math.min(f.h - 1, y + d)) * n + b] * (3 - Math.abs(d));
      soft[y * n + b] = s / 9;
    }
    return (f.rows = soft);
  }
  const rowGap = (a, ya, b, yb) => { let s = 0; for (let i = 0; i < 24; i++) s += Math.abs(a[ya * 24 + i] - b[yb * 24 + i]); return s / 24; };
  const rowInk = (a, y) => { let lo = 255, hi = 0; for (let i = 1; i < 23; i++) { const v = a[y * 24 + i]; lo = Math.min(lo, v); hi = Math.max(hi, v); } return hi - lo > 9; };
  const rowSame = (a, ya, b, yb) => { let s = 0; for (let i = 0; i < 24; i++) { const d = Math.abs(a[ya * 24 + i] - b[yb * 24 + i]); if (d > 26) return false; s += d; } return s < 170; };
  // What stayed at the top, and by how much what is under it moved.
  function moved(a, b, y0, y1) {
    const ra = rowsOf(a), rb = rowsOf(b);
    y1 = Math.min(y1, a.h, b.h) - (y1 < H ? 40 : 0);      // above a bar the system blurs what scrolls under it
    let p = y0;
    for (let q = y0; q < y0 + 16; q++) {                 // right under the bar a scrolled page can look a little different
      let e = q;
      while (e < y1 && rowSame(ra, e, rb, e)) e++;
      if (e - q > 24 || (q === y0 && e > y0)) p = Math.max(p, e);
    }
    if (p > y1 - 40) return null;
    let best = null;
    for (let dy = -(y1 - p - 50); dy <= y1 - p - 50; dy++) {
      if (Math.abs(dy) < 8) continue;
      let hits = 0, inked = 0, missed = 0;
      for (let y = y1 - 1 - Math.max(0, dy); y >= Math.max(p, p - dy); y--) {
        const same = rowSame(ra, y, rb, y + dy), has = rowInk(ra, y) || rowInk(rb, y + dy);
        if (!same && has && ++missed > 5) break;
        if (same) missed = 0;
        if (has && same) inked++;
        hits++;
      }
      if (inked >= 34 && (!best || inked > best.inked)) best = { dy, inked, hits };
    }
    if (!best) return null;
    const end = y1 - Math.max(0, best.dy), q = end - best.hits;      // in a: the tail is q..end
    if (Math.min(q, q + best.dy) - p > 90) return null;   // something came in or went out; a page where all is other only fades
    return { p, dy: best.dy, oldTail: q, newTail: q + best.dy, y1 };
  }
  function change(r, paged) {
    const a = of(r.old), b = of(r.next);
    if (!a || !b) { if (board(r.old) && board(r.next)) boardChange(r); else go.fade(r); return; }
    const stayed = sheetTop(r.code) === sheetTop(r.from);
    if (!stayed) { finish(r, A(r, r.next, [{ opacity: 0 }, { opacity: 1 }], { duration: 300, easing: EASE })); return; }
    const y0 = navEnd(r.code), low = barTop(r.code) && barTop(r.from) ? Math.min(barTop(r.code), barTop(r.from)) : hasTabs(r.code) ? 786 : H;
    const tall = isLong(r.old) || isLong(r.next);
    const ms = J.slow?.[r.code] ?? 300, o = { duration: ms, easing: EASE };
    const last = A(r, r.next, [{ opacity: 0 }, { opacity: 1 }], o);
    const other = thumbs(r, a, b, o);                    // another part of the control: all of the content is other
    const m = paged || tall || other ? null : moved(a, b, y0, low);
    if (m) {
      const stage = made(r, div('mo-view', 0, m.p, W, low - m.p), null);
      const put = (c, y) => { c.style.top = pt(y - m.p); stage.append(c); return c; };
      put(plate(b, m.p, low - m.p), m.p);
      const inH = Math.max(0, m.newTail - m.p), outH = Math.max(0, m.oldTail - m.p), from = (n) => Math.min(n, 60) * S();
      if (outH > 2) A(r, put(cut(a, 0, m.p, W, outH), m.p), [{ opacity: 1, transform: 'none' }, { opacity: 0, transform: 'translateY(' + -from(outH) + 'px)' }], o);
      if (inH > 2) A(r, put(cut(b, 0, m.p, W, inH), m.p), [{ opacity: 0, transform: 'translateY(' + -from(inH) + 'px)' }, { opacity: 1, transform: 'none' }], o);
      const tail = m.dy > 0 ? cut(a, 0, m.oldTail, W, low - m.oldTail) : cut(b, 0, m.newTail, W, low - m.newTail);
      if (m.dy > 0) A(r, put(tail, m.oldTail), [{ transform: 'none' }, { transform: 'translateY(' + m.dy * S() + 'px)' }], o);
      else A(r, put(tail, m.newTail), [{ transform: 'translateY(' + -m.dy * S() + 'px)' }, { transform: 'none' }], o);
    }
    if (!m) numbers(r, a, b, o);
    knobs(r, a, b);
    finish(r, last);
  }
  // The white part of a segmented control and the calendar's chosen day slide to their new place.
  function thumbs(r, a, b, o) {
    let slid = false;
    for (const g of segments(b, r.code)) {
      const was = segments(a, r.from).find((q) => Math.abs(q.box.y - g.box.y) < 3 && Math.abs(q.box.x - g.box.x) < 3 && Math.abs(q.box.w - g.box.w) < 4);
      if (!was || was.best === g.best) continue;
      slid = true;
      const box = made(r, div('mo-seg', g.box.x, g.box.y, g.box.w, g.box.h)), white = div('mo-thumb', g.thumb.x - g.box.x, g.thumb.y - g.box.y, g.thumb.w, g.thumb.h);
      box.style.background = rgb(g.track);
      white.style.background = rgb(g.white);
      box.append(white);
      g.cells.forEach((e, i) => { const c = ink(b, e.x + 4, g.box.y + 8, e.w - 8, g.box.h - 16, i === g.best ? g.white : g.track); c.style.left = pt(e.x + 4 - g.box.x); c.style.top = pt(8); box.append(c); });
      A(r, white, [{ transform: 'translateX(' + (was.thumb.x - g.thumb.x) * S() + 'px)' }, { transform: 'none' }], o);
    }
    const strip = J.strip?.[root(r.code)];
    if (!strip || root(r.from) !== root(r.code)) return slid;
    const days = (code) => els(code).filter((e) => e.k === 'button' && Math.abs(e.y - strip.y) < 4 && Math.abs(e.h - strip.h) < 4);
    const day = days(r.code), was = days(r.from).find((e) => e.s), now = day.find((e) => e.s);
    if (!was || !now || Math.abs(was.x - now.x) < 4) return slid;
    const cy = strip.cy, d = strip.d, back = at(b, now.x + 2, cy), fill = at(b, now.x + now.w / 2 - d / 2 + 5, cy + 2);
    const box = made(r, div('mo-view', day[0].x, cy - d / 2 - 1, day[day.length - 1].x + day[day.length - 1].w - day[0].x, d + 2));
    box.style.background = rgb(back);
    const ring = div('mo-ring', now.x + now.w / 2 - d / 2 - day[0].x, 1, d, d);
    ring.style.background = rgb(fill);
    box.append(ring);
    for (const e of day) { const w = 24, x = e.x + e.w / 2 - w / 2, c = ink(b, x, cy - 10, w, 20, e === now ? fill : back); c.style.left = pt(x - day[0].x); c.style.top = pt(d / 2 - 9); box.append(c); }
    A(r, ring, [{ transform: 'translateX(' + (was.x + was.w / 2 - now.x - now.w / 2) * S() + 'px)' }, { transform: 'none' }], o);
    return true;
  }
  // Numbers roll: the old one leaves upwards, the new one comes from below.
  function numbers(r, a, b, o) {
    for (const [x, y, w, h] of J.rolls?.[root(r.code)] ?? []) {
      if (root(r.from) !== root(r.code)) return;
      let off = 0;
      for (let j = y; j < y + h; j += 2) for (let i = x; i < x + w; i += 2) off = Math.max(off, far(at(a, i, j), at(b, i, j)));
      if (off < 40) continue;
      const box = made(r, div('mo-view', x, y, w, h)), ground = patch(b, x, y, w, h), put = (c) => { c.style.left = c.style.top = 0; box.append(c); return c; };
      put(ground);
      const q = h * .7 * S();
      A(r, put(ink(a, x, y, w, h, at(a, x, y))), [{ opacity: 1, transform: 'none' }, { opacity: 0, transform: 'translateY(' + -q + 'px)' }], o);
      A(r, put(ink(b, x, y, w, h, at(b, x, y))), [{ opacity: 0, transform: 'translateY(' + q + 'px)' }, { opacity: 1, transform: 'none' }], o);
    }
  }
  function boardChange(r) {
    const a = board(r.old), b = board(r.next), o = { duration: 300, easing: EASE }, list = (n) => [...n.querySelectorAll('.body > *, .wbody > *')];
    const before = new Map();
    for (const n of list(a)) { const t = n.className + n.textContent; if (!before.has(t)) before.set(t, n.getBoundingClientRect().top); }
    const s = S(), kids = list(b);
    let same = 0;
    for (const n of kids) if (before.has(n.className + n.textContent)) same++;
    const last = A(r, r.next, [{ opacity: 0 }, { opacity: 1 }], o);
    if (same > 1) for (const n of kids) {
      const t = before.get(n.className + n.textContent), dy = t === undefined ? -14 : (t - n.getBoundingClientRect().top) / s;
      if (Math.abs(dy) > 1 && Math.abs(dy) < 500) A(r, n, [{ translate: '0 ' + dy + 'px' }, { translate: '0' }], o);
    }
    for (const seg of b.querySelectorAll('.seg')) {
      const other = [...a.querySelectorAll('.seg')].find((x) => x.textContent === seg.textContent && x !== seg);
      const i = [...seg.children].findIndex((x) => x.classList.contains('on')), j = other ? [...other.children].findIndex((x) => x.classList.contains('on')) : -1;
      if (i < 0 || j < 0 || i === j) continue;
      const on = seg.children[i], was = seg.children[j], th = document.createElement('i');
      th.className = 'mo-bthumb';
      Object.assign(th.style, { left: on.offsetLeft + 'px', top: on.offsetTop + 'px', width: on.offsetWidth + 'px', height: on.offsetHeight + 'px' });
      seg.classList.add('mo-segon');
      seg.prepend(th);
      r.after.push(() => { th.remove(); seg.classList.remove('mo-segon'); });
      A(r, th, [{ translate: (was.offsetLeft - on.offsetLeft) + 'px 0' }, { translate: '0' }], o);
    }
    const bars = (n) => [...n.querySelectorAll('.prog i, .bar i')];
    bars(b).forEach((n) => { if (n.parentElement.classList.contains('bar')) A(r, n, [{ scale: '0 1', transformOrigin: '0 0' }, { scale: '1 1', transformOrigin: '0 0' }], { duration: 300, easing: EASE }); });
    finish(r, last);
  }

  // ----- scrolling between two parts of the same screen -----
  // How far b is below a: the rows of a, dy lower, are the first rows of b.
  function shift(a, b, y0, y1) {
    const key = a.code + '|' + b.code;
    if (b.shiftKey === key) return b.shift;
    const ra = rowsOf(a), rb = rowsOf(b);
    let best = null;
    y1 = Math.min(y1, a.h, b.h);
    for (let dy = 24; dy < y1 - y0 - 46; dy++) {
      let s = 0, n = 0;
      for (let y = y0 + 22; y < y1 - dy; y += 2) if (rowInk(ra, y + dy) || rowInk(rb, y)) { s += rowGap(ra, y + dy, rb, y); n++; if (n > 24 && s / n > 9) break; }
      if (n > 14 && s / n < 4.5 && (!best || s / n < best.v)) best = { dy, v: s / n };
    }
    b.shiftKey = key;
    return (b.shift = best ? best.dy : 0);
  }
  function scrollStage(a, b, codeA, codeB) {             // a is above, b below
    const y0 = Math.max(navEnd(codeA), navEnd(codeB)), bar = barTop(codeA) && barTop(codeB) ? Math.max(barTop(codeA), barTop(codeB)) : 0;
    const y1 = bar || (hasTabs(codeA) ? 786 : H), real = shift(a, b, y0, y1), dy = real || y1 - y0;
    const stage = div('mo-fix mo-stage', 0, 0, W, H), view = div('mo-view', 0, y0, W, y1 - y0), paper = div('mo-sheet', 0, 0, W, y1 - y0);
    const ground = plate(a, y0, y1 - y0);
    ground.style.top = 0;
    view.append(ground, paper);
    const first = cut(a, 0, y0, W, y1 - y0), rest = cut(b, 0, Math.max(y0, y1 - dy), W, Math.min(dy, y1 - y0));
    first.style.top = 0;
    rest.style.top = pt(y1 - y0);
    if (!real) rest.style.maskImage = 'linear-gradient(transparent,#000 ' + pt(30) + ')';   // the bar's blur of that picture
    paper.append(first, rest);
    const bars = [];
    for (const [y, h] of [[0, y0], [y1, H - y1]]) {
      if (h < 2) continue;
      const one = cut(a, 0, y, W, h), two = cut(b, 0, y, W, h);
      two.style.opacity = 0;
      stage.append(one, two);
      bars.push(two);
    }
    stage.append(view);
    return { stage, dy, move(p) { paper.style.transform = 'translateY(' + -p * S() + 'px)'; for (const n of bars) n.style.opacity = Math.max(0, Math.min(1, p / Math.min(dy, 60))); }, paper, bars };
  }
  function scrollTo(r) {
    const down = r.back ? scrollOf(r.code, r.from) < 0 : scrollOf(r.from, r.code) > 0;
    const a = of(down ? r.old : r.next), b = of(down ? r.next : r.old);
    if (!a || !b) { go.fade(r); return; }
    if (isWeb(r.code)) { finish(r, A(r, r.next, [{ opacity: 0, transform: 'translateY(' + (down ? 60 : -60) * S() + 'px)' }, { opacity: 1, transform: 'none' }], { duration: 320, easing: EASE })); return; }
    const q = scrollStage(a, b, down ? r.from : r.code, down ? r.code : r.from);
    made(r, q.stage);
    const from = down ? 0 : q.dy, to = down ? q.dy : 0, o = { duration: 480, easing: IOS };
    for (const n of q.bars) A(r, n, [{ opacity: down ? 0 : 1 }, { opacity: down ? 1 : 0 }], { duration: 260 });
    finish(r, A(r, q.paper, [{ transform: 'translateY(' + -from * S() + 'px)' }, { transform: 'translateY(' + -to * S() + 'px)' }], o));
  }

  // ----- the setup's steps: the page slides under a bar that stays -----
  function stepTo(r) {
    const a = of(r.old), b = of(r.next);
    if (!a || !b) { slide(r, r.back); return; }
    const row = steps(r.from, r.code), place2 = (c) => row.findIndex((x) => x === c || x === root(c)), way = place2(r.code) > place2(r.from) ? 1 : -1;
    const y0 = J.stepTop ?? 120, s = S(), o = { duration: 280, easing: EASE };
    const ground = made(r, div('mo-fix', 0, 0, W, H));
    ground.append(plate(b, 0, H));
    phone.insertBefore(ground, layers()[0]);
    for (const l of [r.old, r.next]) l.style.clipPath = 'inset(' + y0 * s + 'px 0 0 0)';
    const head = made(r, div('mo-fix', 0, 0, W, y0)), two = cut(b, 0, 0, W, y0);
    head.append(cut(a, 0, 0, W, y0), two);
    A(r, two, [{ opacity: 0 }, { opacity: 1 }], o);
    A(r, r.old, [{ transform: 'none', opacity: 1 }, { transform: 'translateX(' + -way * 100 + '%)', opacity: 0 }], o);
    finish(r, A(r, r.next, [{ transform: 'translateX(' + way * 100 + '%)', opacity: 0 }, { transform: 'none', opacity: 1 }], o));
  }
  function working(r) {                                  // the import's veil and wheel, then its result
    if (r.back) { go.fade(r); return; }
    r.next.classList.add('mo-wait');
    const veil = made(r, div('mo-veil', 0, sheetTop(r.from), W, H)), card = div('mo-card');
    card.append(wheel(37));
    veil.append(card);
    A(r, veil, [{ opacity: 0 }, { opacity: 1 }], { duration: 280, easing: EASE });
    setTimeout(() => {
      if (run !== r) return;
      r.next.classList.remove('mo-wait');
      A(r, veil, [{ opacity: 1 }, { opacity: 0 }], { duration: 280, easing: EASE });
      finish(r, A(r, r.next, [{ opacity: 0 }, { opacity: 1 }], { duration: 280, easing: EASE }));
      r.kind = 'push';
      dress(r);
    }, 1100);
    r.slow = true;
  }
  const wheel = (size) => { const n = svg('<svg viewBox="0 0 24 24">' + [...Array(8)].map((_, i) => '<rect x="11" y="2.2" width="2" height="5.4" rx="1" opacity="' + (.2 + i * .1) + '" transform="rotate(' + i * 45 + ' 12 12)"/>').join('') + '</svg>', 'mo-wheel'); n.style.width = n.style.height = pt(size); return n; };

  // ----- arrival: the blocks rise -----
  const RISE = (s) => [{ opacity: 0, transform: 'translateY(' + 14 * s + 'px)' }, { opacity: 1, transform: 'none' }];
  function arrive(layer, f, code) {
    const b = board(layer);
    if (b) { boardArrive(b); return null; }
    if (!f || (J.noArrive ?? []).some((x) => x === code || x === root(code))) return null;
    if (!doc() && !isWeb(code) && !(J.arrive ?? []).some((x) => x === code || x === root(code))) return null;
    if (light(mean(f, 150, 120, 100, 40)) < 60 || light(mean(f, 2, 300, 4, 200)) < 60) return null;   // the camera and the photo viewers
    const web = isWeb(code), y0 = web ? sheetTop(code) : navEnd(code), bar = web ? 0 : barTop(code), tabs = hasTabs(code), y1 = Math.min(bar || H, f.h);
    const rows = blocks(f, y0, y1, code);
    if (rows.length < 2 && !bar) return null;
    const box = div('mo', 0, 0, W, Math.min(f.full, H)), s = S(), anims = [];
    box.append(plate(f, y0, Math.min(f.h, H) - y0));
    if (sheetTop(code) && !web) box.style.clipPath = 'inset(0 round 0 0 ' + 56 * s + 'px ' + 56 * s + 'px)';
    rows.forEach(([a, z], i) => {
      const c = cut(f, 0, a, W, z - a);
      box.append(c);
      anims.push(c.animate(RISE(s), { duration: 560, delay: i < 9 ? i * 40 : 360, easing: EASE, fill: 'both' }));
    });
    if (bar) { const c = cut(f, 0, bar, W, H - bar); box.append(c); anims.push(c.animate(RISE(s), { duration: 500, delay: 180, easing: EASE, fill: 'both' })); }
    if (tabs) {
      const t = div('mo-tabbar', 20, 791, 362, 62), c = cut(f, 20, 791, 362, 62), r = run;
      c.style.left = c.style.top = 0;
      t.append(c);
      box.append(t);
      if (r?.tabs) { t.style.visibility = 'hidden'; r.after.push(() => { t.style.visibility = ''; }); }   // one tab bar at a time
    }
    pic(layer).insertBefore(box, pic(layer).querySelector('.pl-hot'));
    const off = () => box.remove();
    Promise.all(anims.map((a) => a.finished.catch(() => {}))).then(off);
    setTimeout(off, 1500);
    return (y) => { const i = rows.findIndex(([a, z]) => y >= a && y < z); return i < 0 ? (bar && y >= bar ? 180 : 0) : i < 9 ? i * 40 : 360; };
  }
  function boardArrive(b) {
    const body = b.querySelector(':scope .body, :scope .wbody');
    if (!body || b.querySelector(':scope > .menu,:scope > .ask')) return;
    let i = 0;
    for (const n of body.children) {
      const bar = n.classList.contains('bot');
      n.animate([{ opacity: 0, translate: '0 14px' }, { opacity: 1, translate: '0' }], { duration: bar ? 500 : 560, delay: bar ? 180 : i < 9 ? i * 40 : 360, easing: EASE, fill: 'backwards' });
      if (!bar) i++;
    }
    for (const n of b.querySelectorAll(':scope > .bot, :scope > .sheet > .bot, :scope > .wbar')) n.animate([{ opacity: 0, translate: '0 14px' }, { opacity: 1, translate: '0' }], { duration: 500, delay: 180, easing: EASE, fill: 'backwards' });
  }

  // ----- what a screen does when it appears -----
  function effects(layer, f, code, how) {
    const box = pic(layer), list = [...(J.fx?.[code] ?? [])], skip = J.skip?.[code] ?? [];
    let fx = box.querySelector(':scope > .mo-fx');
    fx?.remove();
    fx = div('mo-fx', 0, 0, W, Math.min(f.full, H));
    box.insertBefore(fx, box.querySelector('.pl-hot'));
    const put = (n, y) => {                              // an effect rises with the block it stands on
      fx.append(n);
      if (how.timing) n.animate(RISE(S()), { duration: 560, delay: how.timing(y), easing: EASE, fill: 'backwards' });
      return n;
    };
    const had = D.screens[how.from]?.f ? cache.get(D.screens[how.from].f) : null;
    if (!skip.includes('seal') && how.fresh && how.kind !== 'pop') for (const q of seals(f)) if (!(had?.seals ?? []).some((x) => Math.abs(x.y - q.y) < 4)) list.push(q);
    const h = skip.includes('hero') || (D.screens[how.from]?.f && how.kind === 'pop') ? null : heroKind(code);
    if (h && hero(f)) list.push({ t: 'hero', ...hero(f), ...h });
    const shine = els(code).find((e) => e.w > 300 && /^Continuar com/.test(e.label) && /^(MA-5|MA-6|CL-10)/.test(code));
    if (shine) list.push({ t: 'shine', x: shine.x, y: shine.y, w: shine.w, h: shine.h });
    const ping = toast(f);
    if (ping && !skip.includes('toast')) list.push({ t: 'toast', ...ping, old: Boolean(had && toast(had)) });
    const bar = caret(f, code);
    if (bar) list.push({ t: 'caret', ...bar });
    for (const q of list) { try { make[q.t]?.({ q, f, code, layer, put, how }); } catch (error) { console.warn('motion fx', code, q.t, error); } }
  }
  const heroKind = (code) => {
    const rows = J.heroes ?? {}, row = rows[code] ?? rows[root(code)] ?? null;
    return row && (doc() || !row.doc) ? row : null;
  };
  const check = (d, stroke, width) => '<svg viewBox="0 0 24 24" style="width:' + d + ';height:' + d + '"><path d="M5 12.5 L9.5 17 L19 7.5" pathLength="1" fill="none" stroke="' + stroke + '" stroke-width="' + width + '" stroke-linecap="round" stroke-linejoin="round"/></svg>';
  const draw = (path, duration, delay) => { path.style.strokeDasharray = '1 2'; path.animate([{ strokeDashoffset: 1, opacity: 0 }, { strokeDashoffset: .97, opacity: 1, offset: .03 }, { strokeDashoffset: 0, opacity: 1 }], { duration, delay, easing: EASE, fill: 'both' }); };
  const make = {
    seal({ q, f, put, code }) {
      const d = q.d, web = isWeb(code), x = q.x - d / 2, y = q.y - d / 2, n = put(div('mo-seal', x - 4, y - 4, d + 8, d + 8), q.y);
      const under = patch(f, x - 4, y - 4, d + 8, d + 8);
      under.style.left = under.style.top = 0;
      const disc = div('mo-disc', 4, 4, d, d), ring = div('mo-disc mo-line', 4, 4, d, d);
      disc.style.background = rgb(q.fill);
      for (const c of [disc, ring]) c.style.borderColor = rgb(q.line);
      n.append(under, ring, disc);
      const tick = svg(check('50%', q.ink ? rgb(q.ink) : '#1D6638', 2.2), 'mo-tick');
      disc.append(tick);
      const path = tick.querySelector('path');
      if (web) disc.animate([{ opacity: 0, transform: 'scale(.45)', easing: SOFT }, { opacity: 1, transform: 'scale(1.09)', offset: .58, easing: SOFT }, { opacity: 1, transform: 'none' }], { duration: 620, delay: 100, fill: 'both' });
      else disc.animate([{ opacity: 0, transform: 'scale(.45)' }, { opacity: 1, offset: .35 }, { opacity: 1, transform: 'none' }], { duration: 620, delay: 100, easing: SOFT, fill: 'both' });
      draw(path, 500, 380);
      ring.animate([{ opacity: .55, transform: 'scale(.9)' }, { opacity: 0, transform: 'scale(1.7)' }], { duration: 1100, delay: 450, easing: EASE, fill: 'both' });
      setTimeout(() => n.remove(), 1800);
    },
    check({ q, f, put, how }) {
      if (!how.fresh) return;
      const n = put(div('mo-seal', q.x, q.y, q.w, q.h), q.y), under = patch(f, q.x, q.y, q.w, q.h);
      under.style.left = under.style.top = 0;
      const tick = svg(check('100%', q.color ?? '#1D6638', 2.4), 'mo-tick');
      n.append(under, tick);
      draw(tick.querySelector('path'), 500, 0);
      setTimeout(() => n.remove(), 1100);
    },
    ring({ q, f, put, how }) {
      if (!how.fresh || how.kind === 'state') return;
      const d = q.d, n = put(div('mo-seal', q.x - d / 2, q.y - d / 2, d, d), q.y), under = patch(f, q.x - d / 2 - 4, q.y - d / 2 - 4, d + 8, d + 8), R = 38, L = 2 * Math.PI * R;
      under.style.left = under.style.top = pt(-4);
      under.style.borderRadius = '50%';                  // only the ring's own disc: a square would show while its card fades in
      const id = 'mo-g' + (gone++);
      const face = svg('<svg viewBox="0 0 83 83"><defs><linearGradient id="' + id + '" x1="1" x2="0" y1="0" y2="0"><stop stop-color="#FF8A5C"/><stop offset="1" stop-color="#FFB48A"/></linearGradient></defs><circle cx="41.5" cy="41.5" r="38" fill="none" stroke="#3A3A3A" stroke-width="7"/><circle class="arc" cx="41.5" cy="41.5" r="38" fill="none" stroke="url(#' + id + ')" stroke-width="7" stroke-linecap="round" transform="rotate(-90 41.5 41.5)" stroke-dasharray="' + L + '"/></svg><b>0</b><small></small>', 'mo-ringface');
      n.append(under, face);
      face.querySelector('small').textContent = q.label ?? '';
      const part = q.n / q.of, number = face.querySelector('b'), start = performance.now() + 200;
      face.querySelector('.arc').animate([{ strokeDashoffset: L }, { strokeDashoffset: L * (1 - part) }], { duration: 900, delay: 200, easing: EASE, fill: 'both' });
      const curve = (t) => 1 - Math.pow(1 - t, 4);
      const tick = () => { if (!n.isConnected) return; const t = Math.max(0, Math.min(1, (performance.now() - start) / 900)); number.textContent = String(Math.round(q.n * curve(t))); if (t < 1) requestAnimationFrame(tick); };
      tick();
      setTimeout(() => n.remove(), 1500);
    },
    hero({ q, put, how, layer }) {
      const n = put(div('mo-hero', q.x, q.y, q.w, q.cut ? q.h + 40 : q.h), q.y + 20);
      if (q.cut) n.style.clipPath = 'inset(0 0 ' + pt(40) + ' 0)';
      heroMoves(n, q.sheen !== false && how.fresh && how.kind !== 'state', layer);
    },
    shine({ q, put }) {
      const n = put(div('mo-shine', q.x, q.y, q.w, q.h), q.y + 10), band = div('mo-band'), s = S();
      n.append(band);
      const rot = ' rotate(15deg)';
      band.animate([{ transform: 'translateX(' + -110 * s + 'px)' + rot, offset: 0 }, { transform: 'translateX(' + (q.w + 40) * s + 'px)' + rot, offset: .8 / 3.6 }, { transform: 'translateX(' + (q.w + 40) * s + 'px)' + rot, offset: 1 }], { duration: 3600, delay: 1200, iterations: 16, fill: 'both' });
    },
    dot({ q, put, how }) {
      if (!how.fresh || (q.doc && !doc())) return;
      const n = put(div('mo-dot', q.x - 4, q.y - 4, 8, 8), q.y);
      n.style.borderColor = q.color ?? '#FF5A1F';
      n.animate([{ opacity: .6, transform: 'scale(1)' }, { opacity: 0, transform: 'scale(3)' }], { duration: 2500, iterations: 2, easing: 'ease-out', fill: 'both' });
    },
    pulse({ q, f, put }) {
      const n = put(cut(f, q.x - q.d / 2, q.y - q.d / 2, q.d, q.d), q.y);
      n.style.borderRadius = '50%';
      n.animate([{ transform: 'scale(1)' }, { transform: 'scale(1.04)' }], { duration: 2600, iterations: Infinity, direction: 'alternate', easing: 'ease-in-out' });
    },
    spin({ q, f, put }) {
      const n = put(div('mo-seal', q.x, q.y, q.w, q.w), q.y), under = patch(f, q.x, q.y, q.w, q.w);
      under.style.left = under.style.top = 0;
      n.append(under, wheel(q.w));
    },
    caret({ q, f, put }) {
      const n = put(patch(f, q.x - 1, q.y - 1, q.w + 2, q.h + 2), q.y);
      n.animate([{ opacity: 0 }, { opacity: 0, offset: .5 }, { opacity: 1, offset: .56 }, { opacity: 1, offset: .94 }, { opacity: 0 }], { duration: 1060, iterations: Infinity });
    },
    toast({ q, f, code, layer, put, how }) {
      if (how.direct || how.timing === undefined) return;
      const y = Math.max(0, q.y - 8), h = q.h + 34, n = put(div('mo-toast', 0, y, W, h), y);
      const under = plate(f, y, h), base = root(code), page = base !== code ? ahead(base) : null;
      under.style.left = under.style.top = 0;
      n.append(under);
      const strip = (b) => { const t = Math.min(h, navEnd(base) - y); if (t > 10) { const c = cut(b, 0, y, W, t); c.style.top = 0; n.insertBefore(c, n.children[1] ?? null); } };
      if (page) strip(page); else if (base !== code && kept.get(base)) ready(kept.get(base)).then(() => { const b = ahead(base); if (b && n.isConnected) strip(b); });
      const pill = div('mo-pill', q.x, q.y - y, q.w, q.h), body = cut(f, q.x, q.y, q.w, q.h);
      body.style.left = body.style.top = 0;
      pill.style.borderRadius = pt(Math.min(22, q.h / 2));
      pill.append(body);
      n.append(pill);
      // the disc and its sign
      let cx = 0;
      for (let x = 30; x < 80 && !cx; x++) { const c = at(f, x, q.y + q.h / 2); if (Math.max(...c) - Math.min(...c) > 60) cx = x + 13; }
      const still = how.old || q.old;
      if (!still) pill.animate([{ opacity: 0, transform: 'translateY(' + -8 * S() + 'px)' }, { opacity: 1, transform: 'none' }], { duration: 280, easing: EASE, fill: 'both' });
      if (cx && !still) {
        const d = 26, cy = q.y + q.h / 2, color = at(f, cx - 10, cy), hide = div('mo-disc', cx - d / 2 - 1 - q.x, cy - d / 2 - 1 - q.y, d + 2, d + 2), disc = div('mo-disc', cx - d / 2 - q.x, cy - d / 2 - q.y, d, d);
        for (const c of [hide, disc]) c.style.border = '0';
        hide.style.background = rgb(at(f, cx, q.y + 4));
        disc.style.background = rgb(color);
        pill.append(hide, disc);
        const good = color[1] > color[0] + 30, tick = svg(good ? check('70%', '#141414', 2.4) : '', 'mo-tick');
        if (good) { disc.append(tick); draw(tick.querySelector('path'), 300, 200); } else { const c = cut(f, cx - d / 2, cy - d / 2, d, d); c.style.left = c.style.top = 0; c.style.borderRadius = '50%'; disc.append(c); c.animate([{ rotate: '0deg' }, { rotate: '-12deg' }, { rotate: '9deg' }, { rotate: '-4deg' }, { rotate: '0deg' }], { duration: 400, delay: 200 }); }
        disc.animate([{ transform: 'scale(.5)' }, { transform: 'scale(1)' }], { duration: 320, delay: 50, easing: good ? SOFT : EASE, fill: 'both' });
        setTimeout(() => { hide.remove(); disc.remove(); }, 900);
      }
      setTimeout(() => { if (n.isConnected) pill.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 200, easing: 'ease-out', fill: 'both' }); }, 4000);
    },
  };
  function heroMoves(n, sheen, layer) {
    const w = n.offsetWidth, h = n.offsetHeight, side = Math.max(w, h);
    const glow = (cls, size, x, y, color) => { const g = div('mo-glow ' + cls); Object.assign(g.style, { width: size + 'px', height: size + 'px', left: x - size / 2 + 'px', top: y - size / 2 + 'px', background: 'radial-gradient(closest-side,' + color + ',transparent)' }); n.append(g); return g; };
    const rose = glow('', side * .9, w * .86, h * .12, 'rgba(255,90,31,.15)'), sage = glow('', side * .9, w * .1, h * .95, 'rgba(255,180,138,.07)'), mist = glow('', side * .8, w / 2, h / 2, 'rgba(255,90,31,.16)');
    const all = [], lap = (g, frames, duration, easing = 'ease-in-out') => all.push(g.animate(frames, { duration, iterations: Infinity, easing, direction: 'alternate', fill: 'both' }));
    const move = (x, y, k) => ({ transform: 'translate(' + w * x + 'px,' + h * y + 'px) scale(' + k + ')' });
    lap(rose, [move(-.06, -.05, 1), move(.06, .05, 1.12)], 14000);
    lap(sage, [move(.06, .05, 1.12), move(-.06, -.05, 1)], 14000);
    // the mist: 19 s across, 13 s up and down, 9 s in and out
    const path = [];
    for (let i = 0; i <= 60; i++) { const t = i; path.push({ ...move(.28 * Math.sin(t * 2 * Math.PI / 19), .22 * Math.sin(t * 2 * Math.PI / 13 + 1.1), 1 + .12 * Math.sin(t * 2 * Math.PI / 9)), easing: 'linear' }); }
    all.push(mist.animate(path, { duration: 60000, fill: 'both' }));
    setTimeout(() => { for (const a of all) if (n.isConnected) a.pause(); }, 60000);
    if (sheen) {
      const b = div('mo-sheen');
      n.append(b);
      b.style.width = w * .34 + 'px';
      b.animate([{ transform: 'translateX(' + -w * .5 + 'px) rotate(-18deg)' }, { transform: 'translateX(' + w * 1.2 + 'px) rotate(-18deg)' }], { duration: 1500, delay: 550, easing: 'ease-in-out', fill: 'both' });
    }
  }
  function boardEffects(layer, how) {
    const b = board(layer);
    for (const n of b.querySelectorAll('.hero')) {
      if (n.querySelector('.mo-hero')) continue;
      const box = div('mo-hero');
      n.classList.add('mo-heroed');
      n.append(box);
      heroMoves(box, how.fresh, layer);
    }
    if (how.fresh) for (const n of b.querySelectorAll('.okc')) {
      n.animate([{ opacity: 0, scale: .45 }, { opacity: 1, offset: .35 }, { opacity: 1, scale: 1 }], { duration: 620, delay: 100, easing: SOFT, fill: 'backwards' });
      const use = n.querySelector('svg');
      if (use) { use.style.strokeDasharray = 60; use.animate([{ strokeDashoffset: 60, opacity: 0 }, { opacity: 1, offset: .03 }, { strokeDashoffset: 0, opacity: 1 }], { duration: 500, delay: 380, easing: EASE, fill: 'both' }).onfinish = () => { use.style.strokeDasharray = ''; }; }
      const ring = document.createElement('i');
      ring.className = 'mo-okring';
      n.classList.add('mo-okc');
      n.append(ring);
      ring.animate([{ opacity: .55, transform: 'scale(.9)' }, { opacity: 0, transform: 'scale(1.7)' }], { duration: 1100, delay: 450, easing: EASE, fill: 'both' }).onfinish = () => ring.remove();
    }
    if (!how.direct) for (const n of b.querySelectorAll('.toast')) {
      n.animate([{ opacity: 0, translate: '0 -8px' }, { opacity: 1, translate: '0 0' }], { duration: 280, easing: EASE, fill: 'backwards' });
      const g = n.querySelector('svg');
      g?.animate([{ scale: .5 }, { scale: 1 }], { duration: 320, delay: 50, easing: SOFT, fill: 'backwards' });
      setTimeout(() => { if (n.isConnected) n.animate([{ opacity: 1 }, { opacity: 0, visibility: 'hidden' }], { duration: 200, easing: 'ease-out', fill: 'forwards' }); }, 4000);
    }
  }

  // ----- waiting for a picture -----
  function skeleton(layer, loaded) {
    const box = pic(layer);
    if (!box || box.querySelector('.mo-skel')) return;
    const n = div('mo-skel', 0, 0, W, H);
    for (const [y, h] of [[132, 88], [244, 120], [388, 90]]) n.append(div('mo-bone', 20, y, 362, h));
    box.insertBefore(n, box.querySelector('.pl-hot'));
    loaded.then(() => { const a = n.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 280, easing: EASE, fill: 'both' }); a.onfinish = () => n.remove(); });
  }

  // ----- the answer to a press -----
  let pressed = null;
  function press(target, x, y) {
    release();
    const s = S(), hot = target.closest('.pl-hot'), layer = target.closest('.pl-layer');
    if (!layer) return;
    if (!hot) {
      const n = target.closest('[data-to],[data-toggle]');
      if (n && board(layer) && !n.closest('.tabs')) { n.classList.add('mo-down'); pressed = { n }; }
      return;
    }
    const code = layer.dataset.code, f = of(layer), e = els(code).find((q) => Math.abs(hot.offsetLeft / s - q.x) < 1.5 && Math.abs(hot.offsetTop / s - q.y) < 1.5 && Math.abs(hot.offsetWidth / s - q.w) < 1.5 && Math.abs(hot.offsetHeight / s - q.h) < 1.5);
    if (!f || !e || ['tab', 'field', 'segment', 'switch', 'other'].includes(e.k) || e.off || e === outside(code) || e.w * e.h > W * H * .4) return;
    let q = { x: e.x, y: e.y, w: e.w, h: e.h };
    if (q.w >= 400 && q.h > 90) q = { x: 20, y: q.y + 16, w: 362, h: 52 };
    q.x = Math.max(0, q.x); q.w = Math.min(q.w, W - q.x); q.h = Math.min(q.h, f.full - q.y);
    if (q.h < 12 || q.y + q.h > f.h) return;
    const glass = q.h <= 56 && q.w <= 96 && q.y < 132 && !isWeb(code), row = !glass && q.w >= 300 && far(at(f, q.x + 2, q.y + 2), at(f, q.x + q.w / 2, q.y + 5)) < 12;
    const k = glass ? 1.07 : row ? .985 : .97, box = div('mo-press', 0, 0, W, f.full);
    const c = cut(f, q.x, q.y, q.w, q.h);
    c.style.transformOrigin = '50% 50%';
    if (!glass) box.append(patch(f, q.x - 2, q.y - 1, Math.min(q.w + 4, W - q.x), q.h + 2));
    else c.style.borderRadius = pt(q.h / 2);
    box.append(c);
    hot.parentElement.insertBefore(box, hot.parentElement.querySelector('.pl-hot'));
    const a = c.animate([{ transform: 'none', filter: 'brightness(1)' }, { transform: 'scale(' + k + ')', filter: 'brightness(' + (glass ? 1.02 : .975) + ')' }], { duration: 240, easing: EASE, fill: 'both' });
    pressed = { box, c, k, a, glass };
  }
  function release() {
    const p = pressed;
    pressed = null;
    if (!p) return;
    if (p.n) { setTimeout(() => p.n.classList.remove('mo-down'), 60); return; }
    const t = Math.max(0, 90 - (p.a.currentTime ?? 0));   // a short tap still shows
    setTimeout(() => {
      const now = getComputedStyle(p.c).transform;
      p.a.cancel();
      p.c.animate([{ transform: now === 'none' ? 'scale(' + p.k + ')' : now }, { transform: 'none' }], { duration: 240, easing: p.glass ? SPRING : EASE }).onfinish = () => p.box.remove();
      setTimeout(() => p.box.remove(), 700);
    }, t);
  }

  // ----- switches and fields -----
  function knob(f, q, on) {
    const n = div('mo-switch' + (on ? ' mo-on' : ''), q.x - 1, q.y - 1, q.w + 2, q.h + 2), under = patch(f, q.x - 2, q.y - 2, q.w + 4, q.h + 4);
    under.style.left = under.style.top = pt(-1);
    const body = div('mo-track', 1, 1, 63, 28);
    body.append(div('mo-knob', 2, 2, 38, 24));
    n.append(under, body);
    return n;
  }
  function flipSwitch(layer, hot) {
    const f = of(layer), code = layer.dataset.code, s = S();
    if (!f) return;
    const x = hot.offsetLeft / s, y = hot.offsetTop / s;
    const q = switches(f, code).find((w) => (Math.abs(w.el.x - x) < 2 && Math.abs(w.el.y - y) < 2)) ?? switches(f, code).find((w) => w.y + 14 > y && w.y + 14 < y + hot.offsetHeight / s);
    if (!q) return;
    const box = pic(layer), key = Math.round(q.y);
    let n = [...box.querySelectorAll('.mo-switch')].find((w) => Math.abs(Number(w.dataset.y) - key) < 6);
    if (!n) { n = knob(f, q, q.on); n.dataset.y = key; box.insertBefore(n, box.querySelector('.pl-hot')); n.offsetWidth; }
    n.classList.toggle('mo-on');
    return true;
  }
  function knobs(r, a, b) {                              // the picture changed because a switch did
    for (const q of switches(b, r.code)) {
      const was = switches(a, r.from).find((w) => Math.abs(w.y - q.y) < 3 && Math.abs(w.x - q.x) < 4);
      if (!was || was.on === q.on) continue;
      const n = made(r, knob(b, q, was.on));
      n.offsetWidth;
      requestAnimationFrame(() => n.classList.toggle('mo-on', q.on));
    }
  }
  function focus(layer, hot) {
    phone.querySelector('.mo-focus')?.remove();
    const f = of(layer), e = els(layer.dataset.code).find((q) => Math.abs(hot.offsetLeft / S() - q.x) < 1.5 && Math.abs(hot.offsetTop / S() - q.y) < 1.5);
    if (!f || !e || e.k !== 'field' || e.y + e.h > f.h) return;
    const web = isWeb(layer.dataset.code), mid = e.h > 60 ? e.y + 24 : e.y + e.h / 2, back = at(f, e.x + e.w - 9, mid);
    let a = 0, z = 0, dark = 255;
    for (let x = e.x + 6; x < e.x + e.w - 8; x++) for (let y = mid - 9; y < mid + 9; y++) { const c = at(f, x, y); if (far(c, back) > 60) { if (!a) a = x; if (x - z < 26 || !z) z = x; dark = Math.min(dark, light(c)); } }
    const typed = a && dark < 70, x = typed ? z + 2 : a ? a - 2 : e.x + 14;
    const boxed = e.h >= 40 && far(at(f, e.x + e.w / 2, e.y + 1), at(f, e.x + e.w / 2, e.y - 4)) > 8;
    const n = div('mo-focus' + (boxed ? ' mo-box' : ''), e.x, e.y, e.w, e.h), bar = div('mo-caret', x - e.x, mid - e.y - 10, 2, 20);
    n.style.borderRadius = pt(e.h < 46 ? e.h / 2 : 14);
    if (web) n.classList.add('mo-web');
    n.append(bar);
    pic(layer).insertBefore(n, pic(layer).querySelector('.pl-hot'));
    return true;
  }
  function flash() {
    const n = div('mo-flash');
    phone.insertBefore(n, note);
    n.animate([{ opacity: .2 }, { opacity: 0 }], { duration: 120, easing: 'ease-out', fill: 'both' }).onfinish = () => n.remove();
  }

  // ----- fingers and the mouse -----
  let g = null, spare = null, block = 0, lastWheel = null;
  const point = (e) => { const q = phone.getBoundingClientRect(), s = q.width / W; return [(e.clientX - q.left) / s, (e.clientY - q.top) / s]; };
  function under() {                                     // the screen below this one, ready to be seen
    const stack = P.stack();
    if (stack.length < 2) return null;
    return P.shown(stack[stack.length - 2].code);
  }
  function startGesture(e) {
    if (calm.matches || run || e.button > 0) return;
    const layer = top();
    if (!layer || !layer.contains(e.target)) return;
    const [x, y] = point(e), range = e.target.closest?.('.mo-grip');
    g = { id: e.pointerId, x, y, lx: x, ly: y, t: performance.now(), layer, code: layer.dataset.code, kind: range ? 'grip' : null, range, moves: [] };
    if (range) range.mo.start(x);
  }
  function decide(dx, dy) {
    const { layer, code } = g, j = J.pager?.[code], across = Math.abs(dx) > Math.abs(dy) * 1.2, long = isLong(layer), web = isWeb(code);
    const s = D.screens[code], kind = kindNow();
    if (across) {
      if (j && g.y > j.y && g.y < 780 && g.x > 26) { const to = dx < 0 ? j.next : j.prev; return { kind: 'page', to, f: to ? ahead(to) : null }; }
      if (dx > 0 && g.x < 30 && under() && ['push', 'sheetpush', 'step', 'uncover'].includes(kind)) return { kind: 'pop' };
      return { kind: 'no' };
    }
    const t = sheetTop(code) || (board(layer)?.querySelector(':scope > .sheet') ? sheetY(layer) : 0);
    if (dy > 0 && t && under() && (g.y < t + 90 || !s?.above) && !(long && layer.scrollTop > 2)) return { kind: 'sheet', t };
    if (web || board(layer) || long) return { kind: 'no' };
    if (dy < 0 && s?.below && D.screens[s.below]?.f) return { kind: 'scroll', to: s.below, down: true };
    if (dy > 0 && s?.above && D.screens[s.above]?.f) return { kind: 'scroll', to: s.above, down: false };
    if (dy > 0 && !t && !outside(code)) return { kind: 'pull', wheel: (J.refresh ?? []).includes(root(code)) };
    if (dy < 0 && !t && !outside(code)) return { kind: 'pull', wheel: false };
    return { kind: 'no' };
  }
  const sheetY = (layer) => { const n = board(layer).querySelector(':scope > .sheet'); return n ? n.offsetTop : 0; };
  function kindNow() {                                   // how the screen on top got here
    const stack = P.stack(), last = stack[stack.length - 1], below = under();
    return below ? kindOf(below, P.shown(last.code), last.how) : 'none';
  }
  function moveGesture(e) {
    if (!g || e.pointerId !== g.id) return;
    const [x, y] = point(e), dx = x - g.x, dy = y - g.y;
    g.moves.push([performance.now(), x, y]);
    if (g.moves.length > 6) g.moves.shift();
    g.lx = x; g.ly = y;
    if (g.kind === 'grip') { g.range.mo.move(x); block = performance.now(); return; }
    if (!g.kind) {
      if (Math.hypot(dx, dy) < 9) return;
      release();
      Object.assign(g, decide(dx, dy));
      if (g.kind === 'no') { if (e.pointerType === 'mouse') block = performance.now(); return; }
      if (!begin()) { g.kind = 'no'; return; }
      try { phone.setPointerCapture(g.id); } catch {}
    }
    if (g.kind === 'no') { if (e.pointerType === 'mouse') block = performance.now(); return; }
    block = performance.now();
    drag(dx, dy);
  }
  function begin() {
    const { layer, code } = g;
    if (g.kind === 'pop' || g.kind === 'sheet') {
      const c = under();
      spare = P.layer(c);
      spare.dataset.gone = '1';
      phone.insertBefore(spare, layer);
      g.dim = div('mo-dim');
      phone.insertBefore(g.dim, layer);
      if (g.kind === 'pop') {
        const q = g, keep = spare;
        layer.classList.add('mo-edge');
        q.made = [];
        ready(image(keep)).then(() => { if (keep.isConnected && q.layer.isConnected && !q.over) fixedBars({ old: q.layer, next: keep, code: keep.dataset.code, from: q.code, made: q.made }); });
      }
      else if (board(layer)) { g.dim.style.background = getComputedStyle(board(layer)).backgroundColor; board(layer).classList.add('mo-see'); g.n = board(layer).querySelector(':scope > .sheet'); } else layer.style.clipPath = clipOf(sheetShape(layer));
      return true;
    }
    const f = of(layer);
    if (!f) return false;
    if (g.kind === 'scroll') {
      const b = ahead(g.to);
      if (!b) return false;
      const q = scrollStage(g.down ? f : b, g.down ? b : f, g.down ? code : g.to, g.down ? g.to : code);
      phone.insertBefore(q.stage, note);
      g.q = q; g.p = g.down ? 0 : q.dy;
      q.move(g.p);
      return true;
    }
    if (g.kind === 'page') {
      const y0 = J.pager[code].y, stage = div('mo-view', 0, y0, W, 786 - y0), paper = div('mo-sheet', 0, 0, W, 786 - y0);
      const ground = plate(f, y0, 786 - y0), one = cut(f, 0, y0, W, 786 - y0);
      ground.style.top = one.style.top = 0;
      paper.append(one);
      if (g.f) { const two = cut(g.f, 0, y0, W, 786 - y0); two.style.top = 0; two.style.left = pt(g.to === J.pager[code].next ? W : -W); paper.append(two); }
      stage.append(ground, paper);
      phone.insertBefore(stage, note);
      const bar = div('mo-tabbar', 20, 791, 362, 62);
      g.stage = stage; g.paper = paper;
      return true;
    }
    if (g.kind === 'pull') {
      const y0 = navEnd(code), bar = barTop(code), y1 = bar || (hasTabs(code) ? 786 : H), stage = div('mo-view', 0, y0, W, y1 - y0), paper = cut(f, 0, y0, W, y1 - y0), ground = plate(f, y0, y1 - y0);
      ground.style.top = paper.style.top = 0;
      stage.append(ground);
      if (g.wheel) { g.spin = wheel(26); g.spin.classList.add('mo-still'); stage.append(g.spin); }
      stage.append(paper);
      phone.insertBefore(stage, note);
      g.stage = stage; g.paper = paper;
      return true;
    }
    return false;
  }
  const rubber = (d) => Math.sign(d) * (1 - 1 / (Math.abs(d) * .55 / 300 + 1)) * 300;
  function drag(dx, dy) {
    const s = S();
    if (g.kind === 'pop') {
      g.d = Math.max(0, dx);
      g.layer.style.transform = 'translateX(' + g.d * s + 'px)';
      spare.style.transform = 'translateX(' + (-.3 * (W - g.d)) * s + 'px)';
      g.dim.style.opacity = .1 * (1 - g.d / W);
    } else if (g.kind === 'sheet') {
      g.d = dy > 0 ? dy : rubber(dy) * .3;
      if (g.n) g.n.style.transform = 'translateY(' + g.d + 'px)'; else g.layer.style.transform = 'translateY(' + g.d * s + 'px)';
      g.dim.style.opacity = (g.n ? 1 : .2) * (1 - Math.max(0, g.d) / (H - g.t));
    } else if (g.kind === 'scroll') {
      let p = (g.down ? 0 : g.q.dy) - dy;
      if (p < 0) p = rubber(p); else if (p > g.q.dy) p = g.q.dy + rubber(p - g.q.dy);
      g.p = p;
      g.q.move(p);
    } else if (g.kind === 'page') {
      g.d = g.f ? dx : rubber(dx);
      g.paper.style.transform = 'translateX(' + g.d * s + 'px)';
    } else if (g.kind === 'pull') {
      g.d = rubber(dy);
      g.paper.style.transform = 'translateY(' + g.d * s + 'px)';
      if (g.spin) { g.spin.style.opacity = Math.max(0, Math.min(1, (g.d - 14) / 40)); g.spin.style.transform = 'translateX(-50%) scale(' + Math.min(1, .5 + g.d / 120) + ') rotate(' + g.d * 2 + 'deg)'; }
    }
  }
  function speed() {
    const m = g.moves;
    if (m.length < 2) return [0, 0];
    const a = m[0], b = m[m.length - 1], t = Math.max(1, b[0] - a[0]);
    return performance.now() - b[0] > 90 ? [0, 0] : [(b[1] - a[1]) / t, (b[2] - a[2]) / t];
  }
  function endGesture(e) {
    if (!g || (e && e.pointerId !== g.id)) return;
    const q = g, [vx, vy] = speed(), s = S();
    g = null;
    if (!q.kind || q.kind === 'no') return;
    if (q.kind === 'grip') { q.range.mo.end(); return; }
    block = performance.now();
    const done = (anims, then) => Promise.all(anims.map((a) => a.finished.catch(() => {}))).then(then);
    const to = (n, frame, ms = 300, easing = IOS) => n.animate([{ transform: n.style.transform || 'none' }, frame], { duration: ms, easing, fill: 'both' });
    const clean = () => {
      q.over = true;
      for (const n of q.made ?? []) n.remove();
      q.dim?.remove();
      q.layer.style.transform = q.layer.style.clipPath = '';
      q.layer.classList.remove('mo-edge');
      if (q.n) { q.n.style.transform = ''; board(q.layer)?.classList.remove('mo-see'); }
    };
    if (q.kind === 'pop' || q.kind === 'sheet') {
      const pop = q.kind === 'pop', whole = pop ? W : H - q.t, ok = pop ? q.d > W * .4 || vx > .5 : q.d > 130 || vy > .6, n = q.n ?? q.layer, k = q.n ? 1 : s;
      const a = [to(n, { transform: pop ? 'translateX(' + (ok ? W * s : 0) + 'px)' : 'translateY(' + (ok ? whole * k : 0) + 'px)' }, 280)];
      if (pop) a.push(to(spare, { transform: ok ? 'none' : 'translateX(' + -.3 * W * s + 'px)' }, 280));
      a.push(q.dim.animate([{ opacity: q.dim.style.opacity }, { opacity: ok ? 0 : pop ? .1 : q.n ? 1 : .2 }], { duration: 280, fill: 'both' }));
      done(a, () => {
        if (!ok) { for (const x of a) x.cancel(); clean(); spare?.remove(); spare = null; return; }
        const keep = spare;
        spare = null;
        keep.style.transform = '';
        hold = { kind: 'done' };
        q.layer.style.visibility = 'hidden';
        q.over = true;
        P.go(pop ? 'back' : 'dismiss');
        q.dim?.remove();
        for (const n of q.made ?? []) n.remove();
      });
    } else if (q.kind === 'scroll') {
      const dy = q.q.dy, ok = q.down ? q.p > dy * .3 || vy < -.4 : q.p < dy * .7 || vy > .4, end = (q.down ? ok : !ok) ? dy : 0;
      const a = [to(q.q.paper, { transform: 'translateY(' + -end * s + 'px)' }, 380)];
      for (const n of q.q.bars) a.push(n.animate([{ opacity: n.style.opacity }, { opacity: end ? 1 : 0 }], { duration: 240, fill: 'both' }));
      done(a, () => { if (!ok) { q.q.stage.remove(); return; } hold = { kind: 'scroll', stage: q.q.stage }; P.swap(q.to); setTimeout(() => q.q.stage.remove(), 900); });
    } else if (q.kind === 'page') {
      const ok = q.f && (Math.abs(q.d) > W * .3 || Math.abs(vx) > .45) && Math.sign(q.d) === (q.to === J.pager[q.code].next ? -1 : 1);
      done([to(q.paper, { transform: 'translateX(' + (ok ? Math.sign(q.d) * W * s : 0) + 'px)' }, 300)], () => { if (!ok) { q.stage.remove(); return; } hold = { kind: 'page', stage: q.stage }; P.swap(q.to); setTimeout(() => q.stage.remove(), 900); });
    } else if (q.kind === 'pull') {
      const wheelOn = q.spin && q.d > 58;
      if (wheelOn) {
        q.spin.classList.remove('mo-still');
        q.spin.style.transform = 'translateX(-50%)';
        done([to(q.paper, { transform: 'translateY(' + 54 * s + 'px)' }, 220)], () => wait(850).then(() => { const b = q.paper.animate([{ transform: 'translateY(' + 54 * s + 'px)' }, { transform: 'none' }], { duration: 380, easing: IOS, fill: 'both' }); q.spin.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 200, fill: 'both' }); done([b], () => q.stage.remove()); }));
      } else done([to(q.paper, { transform: 'none' }, 420, IOS)], () => q.stage.remove());
      setTimeout(() => q.stage.remove(), 2600);
    }
  }
  function onWheel(e) {
    if (calm.matches) return;
    const layer = top();
    if (!layer || run || (g && g.kind !== 'scroll')) return;
    const code = layer.dataset.code, s = D.screens[code], s2 = S();
    const free = !lastWheel || performance.now() - lastWheel > 260;
    lastWheel = performance.now();
    if (Math.abs(e.deltaX) > Math.abs(e.deltaY) * 1.4 && J.pager?.[code]) {
      const to = e.deltaX > 0 ? J.pager[code].next : J.pager[code].prev, f = to && ahead(to);
      if (!free || Math.abs(e.deltaX) < 6 || !f) return;
      g = { id: -2, x: 200, y: 500, layer, code, kind: 'page', to, f, moves: [], d: 0 };
      if (!begin()) { g = null; return; }
      g.d = e.deltaX > 0 ? -W * .5 : W * .5;
      endGesture();
      return;
    }
    if (g) {                                             // the wheel is moving the two parts
      const q = g;
      q.p = Math.max(0, Math.min(q.q.dy, q.p + e.deltaY / s2));
      q.q.move(q.p);
      clearTimeout(q.idle);
      const end = q.down ? q.p >= q.q.dy - 1 : q.p <= 1;
      const back = q.down ? q.p <= 0 : q.p >= q.q.dy;
      if (end) { q.moves = []; endGesture(); } else q.idle = setTimeout(() => { if (g === q) endGesture(); }, back ? 60 : 150);
      return;
    }
    if (!s) return;
    if (isLong(layer) || isWeb(code)) {  // a long picture scrolls by itself; past its end comes the other part
      const end = layer.scrollTop + layer.clientHeight >= layer.scrollHeight - 2;
      if (free && e.deltaY > 12 && end && s.below) P.swap(s.below);
      if (free && e.deltaY < -12 && layer.scrollTop <= 1 && s.above) P.swap(s.above);
      return;
    }
    const down = e.deltaY > 2 && s.below, up = e.deltaY < -2 && s.above, to = down ? s.below : up ? s.above : null;
    if (!to || !free || !ahead(to)) return;
    g = { id: -1, x: 200, y: 500, layer, code, kind: 'scroll', to, down: Boolean(down), moves: [] };
    if (!begin()) { g = null; return; }
    const q = g;
    q.p = Math.max(0, Math.min(q.q.dy, q.p + e.deltaY / s2));
    q.q.move(q.p);
    q.idle = setTimeout(() => { if (g === q) endGesture(); }, 150);
  }

  // ----- before and after: the line follows the finger, and settles on an end or on the middle when it is near -----
  function compare(layer, code) {
    const q = J.compare?.[code], box = pic(layer);
    box?.querySelector('.mo-compare')?.remove();
    if (!q || !D.screens[q.before[0]]?.f || !D.screens[q.after[0]]?.f) return;
    const codes = [...new Set([q.before[0], q.after[0]])];
    codes.forEach(soon);
    Promise.all(codes.map((c) => (c === code ? ready(image(layer)) : ready(kept.get(c))))).then(() => {
      const from = (c) => (c === code ? of(layer) : ahead(c));
      if (!layer.isConnected || box.querySelector('.mo-compare')) return;
      const [x, y, w, h] = q.box, n = div('mo-compare', x, y, w, h), fit = (c) => { c.style.left = c.style.top = 0; c.style.width = pt(w); c.style.height = pt(h); return c; };
      const after = fit(cut(from(q.after[0]), ...q.after[1])), before = fit(cut(from(q.before[0]), ...q.before[1])), line = div('mo-line2');
      n.append(after, before, ...(q.track ? [] : [line]));
      box.insertBefore(n, box.querySelector('.pl-hot'));
      const [gx, gy, gw, gh] = q.track ?? q.box, grip = div('mo-grip', gx, gy, gw, gh);
      const bar = div('mo-cbar'), fill = div('mo-cfill'), knob = div('mo-cknob');   // the app's own slider, drawn over the pictured one
      if (q.track) { grip.classList.add('mo-ctrack'); bar.append(fill); grip.append(bar, knob); }
      box.append(grip);
      let part = .5;
      const set = (p, ms) => {
        part = Math.max(0, Math.min(1, p));
        for (const k of [before, line]) k.style.transition = ms ? 'clip-path ' + ms + 'ms ' + EASE + ',left ' + ms + 'ms ' + EASE : 'none';
        before.style.clipPath = 'inset(0 ' + (1 - part) * 100 + '% 0 0)';
        line.style.left = part * 100 + '%';
        fill.style.width = knob.style.left = part * 100 + '%';
      };
      set(.5);
      grip.mo = { start: (px) => set((px - gx) / gw), move: (px) => set((px - gx) / gw), end: () => set(part <= .06 ? 0 : part >= .94 ? 1 : Math.abs(part - .5) <= .04 ? .5 : part, 300) };
    });
  }

  function start(api) {
    P = api;
    ({ D, phone, note } = api);
    J = D.motion ?? {};
    phone.addEventListener('pointerdown', (e) => {
      if (e.button > 0) return;
      const [x, y] = point(e), hot = e.target.closest?.('.pl-hot,[data-to]');
      let frame = null;
      if (hot) { const q = hot.getBoundingClientRect(), p = phone.getBoundingClientRect(), s = S(); frame = { x: (q.left - p.left) / s, y: (q.top - p.top) / s, w: q.width / s, h: q.height / s }; }
      spot = { x, y, frame, time: performance.now() };
      if (!calm.matches) press(e.target, x, y);
      startGesture(e);
    });
    phone.addEventListener('pointermove', moveGesture);
    for (const kind of ['pointerup', 'pointercancel']) phone.addEventListener(kind, (e) => { release(); endGesture(e); });
    phone.addEventListener('lostpointercapture', (e) => { if (e.target === phone) endGesture(e); });   // a touch first belongs to the button under it
    addEventListener('pointerup', () => release());
    addEventListener('blur', () => { release(); if (g) endGesture(); });
    phone.addEventListener('click', (e) => {             // the end of a drag is not a tap
      if (performance.now() - block < 250) { e.stopImmediatePropagation(); e.preventDefault(); return; }
      if (run && e.isTrusted && !run.next.contains(e.target)) {   // a tap while the new screen is still coming: it is there at once
        e.stopImmediatePropagation();
        if (performance.now() - run.time < 180) return;           // the second half of a double click
        settle();
        document.elementFromPoint(e.clientX, e.clientY)?.closest('.pl-hot,.pl-layer [data-to],.pl-layer [data-toggle]')?.click();
        return;
      }
      if (spot) spot.time = performance.now();
      phone.querySelector('.mo-focus')?.remove();
      const hot = e.target.closest?.('.pl-hot'), layer = hot?.closest('.pl-layer');
      if (!hot || calm.matches) return;
      const s = S(), e2 = els(layer.dataset.code).find((q) => Math.abs(hot.offsetLeft / s - q.x) < 1.5 && Math.abs(hot.offsetTop / s - q.y) < 1.5 && Math.abs(hot.offsetWidth / s - q.w) < 1.5);
      let answered = false;
      if (e2?.k === 'switch' && !e2.to) answered = flipSwitch(layer, hot);
      if (e2?.k === 'field' && !e2.to) answered = focus(layer, hot);
      if (answered && !e2.does) e.stopImmediatePropagation();   // the part itself answered
    }, true);
    phone.addEventListener('wheel', onWheel, { passive: true });
  }
  return { enter, start, on: () => !calm.matches, look: { data: () => D, facts, of, blocks, seals, hero, toast, caret, switches, segments, kindOf, difference, navEnd, barTop, shift, moved, top, cache } };
})();
