// Bello Hub icon animation. Every frame is a pure function of time, so the page and the video files match.
// Story: each visit is a dot on the line; the client who comes back closes the letter.
(function () {
  const N = 1024, ORANGE = '#E84A10', IVORY = '#FDF8EE';
  const clamp = (x) => Math.max(0, Math.min(1, x));
  const span = (t, a, b) => clamp((t - a) / (b - a));
  const inOut = (x) => x < 0.5 ? 4 * x * x * x : 1 - Math.pow(-2 * x + 2, 3) / 2;
  const out = (x) => 1 - Math.pow(1 - x, 4);
  const back = (x) => { const c = 1.4; return 1 + (c + 1) * Math.pow(x - 1, 3) + c * Math.pow(x - 1, 2); };
  // The letter's centre line: down the stem, round the foot, up the bowl and back to the stem.
  const P = [[374, 152], [358, 226], [362, 330], [363, 440], [362, 550], [359, 650], [360, 735], [378, 802], [426, 850], [500, 871], [576, 871], [648, 844], [702, 786], [732, 706], [740, 618], [726, 530], [684, 454], [622, 415], [560, 409], [504, 425], [462, 454], [432, 474], [402, 484]];
  const pts = [];
  for (let i = 0; i < P.length - 1; i++) {
    const a = P[Math.max(0, i - 1)], b = P[i], c = P[i + 1], d = P[Math.min(P.length - 1, i + 2)];
    for (let k = 0; k < 16; k++) {
      const t = k / 16, t2 = t * t, t3 = t2 * t;
      pts.push([0, 1].map((j) => 0.5 * (2 * b[j] + (c[j] - a[j]) * t + (2 * a[j] - 5 * b[j] + 4 * c[j] - d[j]) * t2 + (3 * b[j] - a[j] - 3 * c[j] + d[j]) * t3)));
    }
  }
  pts.push(P[P.length - 1]);
  const len = [0];
  for (let i = 1; i < pts.length; i++) len.push(len[i - 1] + Math.hypot(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]));
  const total = len[len.length - 1];
  function at(f) { const L = clamp(f) * total; let i = 1; while (i < len.length - 1 && len[i] < L) i++; const u = (L - len[i - 1]) / (len[i] - len[i - 1] || 1); return [pts[i - 1][0] + (pts[i][0] - pts[i - 1][0]) * u, pts[i - 1][1] + (pts[i][1] - pts[i - 1][1]) * u]; }
  function trace(g, f) { const L = clamp(f) * total; g.beginPath(); g.moveTo(pts[0][0], pts[0][1]); for (let i = 1; i < pts.length && len[i] <= L; i++) g.lineTo(pts[i][0], pts[i][1]); const e = at(f); g.lineTo(e[0], e[1]); }
  const STEM = (() => { let i = 0; while (pts[i][1] < 800) i++; return len[i] / total; })();
  const VISITS = [0.15, 0.5, 0.86].map((v) => v * STEM);
  // The iOS icon outline (continuous corner).
  function squircle(g, s) { const r = 0.2237 * s * 1.18, k = 0.36; g.beginPath(); g.moveTo(r, 0); g.lineTo(s - r, 0); g.bezierCurveTo(s - r * k, 0, s, r * k, s, r); g.lineTo(s, s - r); g.bezierCurveTo(s, s - r * k, s - r * k, s, s - r, s); g.lineTo(r, s); g.bezierCurveTo(r * k, s, 0, s - r * k, 0, s - r); g.lineTo(0, r); g.bezierCurveTo(0, r * k, r * k, 0, r, 0); g.closePath(); }
  const layer = () => { const c = document.createElement('canvas'); c.width = c.height = N; return c; };
  const A = layer(), B = layer();

  const FULL = { length: 3.6, start: [0.12, 1.78], drop: [0.1, 0.42], line: [0.4, 1.6], grow: [1.5, 2.02], relief: [1.78, 2.34], orange: [1.86, 2.5], settle: [2.2, 2.75] };
  const SHORT = { length: 1.5, start: [-0.14, 0.5], drop: [-2, -1], line: [-0.34, 0.34], grow: [0.26, 0.56], relief: [0.44, 0.78], orange: [0.46, 0.86], settle: [0.66, 1.0] };

  function mist(g, W, H, t, k, light) {
    const m = Math.max(W, H), list = [['#B23A12', 0.18, 0.2, 0.5, 0], ['#5A2E9C', 0.82, 0.3, 0.45, 1.7], ['#7E2465', 0.3, 0.82, 0.4, 3.1], ['#0E5A5C', 0.78, 0.8, 0.45, 4.4]];
    for (const [c, x, y, a, p] of list) {
      const cx = W * (x + 0.1 * Math.sin(t * 0.55 + p)), cy = H * (y + 0.08 * Math.cos(t * 0.5 + p)), r = m * 0.34;
      const q = g.createRadialGradient(cx, cy, 0, cx, cy, r); const alpha = Math.round(a * k * 150).toString(16).padStart(2, '0');
      q.addColorStop(0, c + alpha); q.addColorStop(1, c + '00'); g.globalCompositeOperation = light ? 'source-over' : 'screen'; g.fillStyle = q; g.fillRect(0, 0, W, H);
    }
    g.globalCompositeOperation = 'source-over';
  }

  const soft = (x) => 0.5 - 0.5 * Math.cos(Math.PI * clamp(x));
  // The rounded starts. The shape is drawn, softened and cut at half, so drops melt into each other without corners.
  // The sheet covers more than the icon (LO to LO + SIZE), because drops arrive from outside.
  const LO = -420, SIZE = 1864;
  const spring = (x) => x <= 0 ? 0 : x >= 1 ? 1 : 1 - Math.exp(-6 * x) * Math.cos(9 * x) * (1 - x);
  const rgb = (h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16));
  const MID = pts.findIndex((q) => q[1] >= 800);
  function blob(a, i0, i1, place, radius) {
    let o = null;
    for (let i = i0; i <= i1; i++) {
      const [x, y] = place(i), r = Math.max(0.5, radius(i)); a.beginPath(); a.arc(x, y, r, 0, 7); a.fill();
      if (o) { a.lineWidth = r + o[2]; a.beginPath(); a.moveTo(o[0], o[1]); a.lineTo(x, y); a.stroke(); }
      o = [x, y, r];
    }
  }
  const disc = (a, x, y, rx, ry) => { if (rx > 0) { a.beginPath(); a.ellipse(x, y, rx, Math.max(0.1, ry == null ? rx : ry), 0, 0, 7); a.fill(); } };
  // A drop of radius r at (cx, cy) that opens into the letter as k goes from 0 to 1 (a little over 1 is the bounce).
  function open(a, w, k, cx, cy, r, plump) {
    const m = 0.06 + 0.94 * k, q = clamp(k);
    blob(a, 0, pts.length - 1, (i) => [cx + (pts[i][0] - cx) * m, cy + (pts[i][1] - cy) * m], (i) => (r + (w[i] * 0.97 - r) * q) * (1 + plump));
  }
  // Each start draws its shape for a moment p (0 to 1) and says how soft the melting is.
  const STARTS = {
    // A. One drop is born, plumps up and opens into the letter.
    drop(a, p, w) {
      const born = spring(span(p, 0, 0.46)), pull = Math.sin(Math.PI * span(p, 0.24, 0.5)), k = back(span(p, 0.36, 0.92));
      if (k <= 0 || span(p, 0.36, 0.92) <= 0) disc(a, 500, 560, 165 * born * (1 + 0.1 * pull), 165 * born * (1 - 0.1 * pull));
      else open(a, w, k, 500, 560, 165 * (1 - 0.0 * k), 0.1 * Math.sin(Math.PI * span(p, 0.4, 0.95)));
      return { goo: 46 * (1 - span(p, 0.6, 0.95)), done: span(p, 0.8, 1) };
    },
    // B. Two drops: she stretches into the stem, the client arrives, they touch and the letter is made.
    meet(a, p, w) {
      const b1 = spring(span(p, 0, 0.34)), b2 = spring(span(p, 0.16, 0.5)), up = back(span(p, 0.12, 0.5)), near = inOut(span(p, 0.3, 0.6)), o = back(span(p, 0.54, 0.94));
      const c = Math.round(MID * 0.5), q = clamp(up);
      if (b1 > 0) blob(a, Math.max(0, Math.round(c - c * up)), Math.min(MID, Math.round(c + (MID - c) * up)), (i) => pts[i], (i) => (88 + (w[i] * 0.97 - 88) * q) * b1);
      const cx = 590 + 330 * (1 - near), cy = 640, m = 0.06 + 0.94 * o, hit = Math.sin(Math.PI * span(p, 0.52, 0.66)) * 0.06;
      if (b2 > 0) blob(a, MID, pts.length - 1, (i) => [cx + (pts[i][0] - 590) * m * (1 - hit), cy + (pts[i][1] - cy) * m * (1 + hit)], (i) => (146 * b2 + (w[i] * 0.97 - 146 * b2) * clamp(o)));
      return { goo: 54 * (1 - span(p, 0.66, 0.95)), done: span(p, 0.82, 1) };
    },
    // C. The colors of the mist come in as drops, melt together and open into the letter.
    gather(a, p, w) {
      const list = [['#FF6B33', -330, -290, 0], ['#8E5BE0', 1350, -240, 0.03], ['#2AA5A0', 1330, 1350, 0.06], ['#D24AA0', -290, 1320, 0.09]], white = soft(span(p, 0.42, 0.66)), s = span(p, 0.5, 0.94), k = back(s);
      const tight = inOut(span(p, 0.3, 0.52));
      const drops = list.map(([c, x, y, d], n) => { const m = 1 - Math.pow(1 - span(p, d, 0.42 + d), 2.4), q = 1 - m, turn = q * 1.2, ang = n * 1.571 + 3.927 + 1.1 * span(p, 0.2, 0.6), far = 115 * (1 - 0.8 * tight), ex = 500 + far * Math.cos(ang), ey = 560 + far * Math.sin(ang), dx = (x - ex) * q, dy = (y - ey) * q; return { c: rgb(c), x: ex + dx * Math.cos(turn) - dy * Math.sin(turn), y: ey + dx * Math.sin(turn) + dy * Math.cos(turn), r: 118 * (0.62 + 0.38 * m) + 46 * tight }; });
      if (s <= 0) drops.forEach((b) => disc(a, b.x, b.y, b.r)); else open(a, w, k, 500, 560, 165, 0.1 * Math.sin(Math.PI * span(p, 0.55, 0.97)));
      return { goo: 54 * (1 - span(p, 0.7, 0.97)), done: span(p, 0.84, 1), white, drops };
    }
  };
  function soften(v, M, r, tmp) {
    const n = 2 * r + 1;
    for (let k = 0; k < 2; k++) {
      for (let y = 0; y < M; y++) { let s = 0, o = y * M; for (let x = -r; x < M; x++) { if (x + r < M) s += v[o + x + r]; if (x - r - 1 >= 0) s -= v[o + x - r - 1]; if (x >= 0) tmp[o + x] = s / n; } }
      for (let x = 0; x < M; x++) { let s = 0; for (let y = -r; y < M; y++) { if (y + r < M) s += tmp[(y + r) * M + x]; if (y - r - 1 >= 0) s -= tmp[(y - r - 1) * M + x]; if (y >= 0) v[y * M + x] = s / n; } }
    }
  }
  function sheet(M) { const c = document.createElement('canvas'); c.width = c.height = M; const g = c.getContext('2d', { willReadFrequently: true }); return { M, c, g, v: new Float32Array(M * M), tmp: new Float32Array(M * M), out: g.createImageData(M, M) }; }
  function paintStart(art, name, p, ink) {
    const S = art.sheet, { M, g, v, out } = S, s = M / SIZE, px = SIZE / M, data = out.data, base = rgb(ink);
    g.setTransform(1, 0, 0, 1, 0, 0); g.clearRect(0, 0, M, M); g.setTransform(s, 0, 0, s, -LO * s, -LO * s); g.fillStyle = g.strokeStyle = '#fff'; g.lineCap = g.lineJoin = 'round';
    const o = STARTS[name](g, p, art.widths);
    let d = g.getImageData(0, 0, M, M).data; for (let i = 0; i < v.length; i++) v[i] = d[i * 4 + 3] / 255;
    if (o.done > 0) { g.setTransform(1, 0, 0, 1, 0, 0); g.clearRect(0, 0, M, M); g.setTransform(s, 0, 0, s, -LO * s, -LO * s); g.drawImage(art.front, 0, 0); d = g.getImageData(0, 0, M, M).data; for (let i = 0; i < v.length; i++) v[i] += (d[i * 4 + 3] / 255 - v[i]) * o.done; }
    const r = Math.round(Math.max(o.goo, o.done > 0 ? 22 * Math.sin(Math.PI * Math.min(0.5 + o.done / 2, 1)) : 0) * s * 0.7);
    if (r > 0) soften(v, M, r, S.tmp);
    const gain = 1 + r * 1.5;
    for (let j = 0, i = 0; j < M; j++) for (let n = 0; n < M; n++, i++) {
      const al = clamp(0.5 + (v[i] - 0.5) * gain), q = i * 4; data[q + 3] = al * 255; if (al <= 0) continue;
      let c0 = base[0], c1 = base[1], c2 = base[2];
      if (o.drops && o.white < 1) { const x = LO + (n + 0.5) * px, y = LO + (j + 0.5) * px; let z = 0, r0 = 0, r1 = 0, r2 = 0; for (const b of o.drops) { const e = Math.max(0.25, ((x - b.x) ** 2 + (y - b.y) ** 2) / 20000), w = 1 / (e * e); z += w; r0 += w * b.c[0]; r1 += w * b.c[1]; r2 += w * b.c[2]; } const w = o.white; c0 = r0 / z + (c0 - r0 / z) * w; c1 = r1 / z + (c1 - r1 / z) * w; c2 = r2 / z + (c2 - r2 / z) * w; }
      data[q] = c0; data[q + 1] = c1; data[q + 2] = c2;
    }
    g.setTransform(1, 0, 0, 1, 0, 0); g.putImageData(out, 0, 0); return S.c;
  }

  // The name, in the app's own letter. Each letter comes out from under the icon as a fat round drop and slims down.
  const FONT = 'd09GMgABAAAAAAXIAA8AAAAAC0QAAAVtAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAG4E6HCoGYD9TVEFUgRQAbBEICoh0h0wBNgIkAyQLFAAEIAWFKAcgDAcbhAkgHoexY/qByLVSB4da8p//Nu3c92aQCVGnalDTqBKoGJY4BNuWKtTVFsiK/an+NTxf3d6/nZsTP9KEI8giyDSkJt7+BwiHvbSmtsCqL1wpsmBkbZ37XgFJIQ9JzVZOOAZFIMkIYGHIbXJCThk3nSqmKGel0lFisJej36TdEARAQmcaLCevRIeIZqPbhggIAPBy6NRkddqgAK4EBLCQqDCUgDeoXj0ZRLiURpaBwIgMrCFK8jkEUEgOokcfJi5etqvutKTedrjAv6Z/iIAYJ5wDsCWcCbsFzciCSxNuQc2hA+5BzbMOfWSAsjMzAiAA4I/EmQDUOAgEBUQAcQQAIzF7q2sWAfhjzhciBppRV+8mAjOUlxUTB/9dzg0pEQIUSNNfDgYAFIN1AJoB6zYlTLFwQ3IaOEAJZQB8gLkoKRHA/N4AIjNwWSEOkvdbxgNiROFgUMtSwMSqmZ2nhfRP8L7XNx2wzw7bbIzgL4pA7e1FAiAoAQAxgHCA/ABjAABAAAAAAAMHA4HAwLokCd27p2T06h4V1anjbF9AilixhfyJhqNHabZ/S1f9FvJvDQtfGQzCFwhIQ+KjbRKFrWxrI38oJEle3/GwxHubohF1+g53qdkM3yZJ1Yl+RL66IOJ0hw7BC43OvnSbYPhEcrRSiADeRPNWED5zkxPa2sKU1awI6budD048IxmY7dskRVD4SjT9AfjW7QZ/rQOBmmCI/D1qZ3t9m+NzN+tBJIT8ATgNs/l6lVu9bc7Qhxi6AKMmOKWdSCybDFn7CWwYgyAuMWZE/NDmb6d4QNWW/27+6hOymWyfXqWNjIHIVT9X6VX7RZ4ltN34aF54zj29btvD8Sty1nym924d9927mO8MnxSPWG12Tzp9YHpjHcTe8RdSDk9bUpm/ftr6M6dR+SRFJzn1ql4xetU+GdOKv4taBnbHVFU8QpXWYYnJNSwN50T3Vmlzh63kXx0x/02ItqtVHZwC1wkQjbJceYGg5TxLLS90TOdibsRvO4onLMurbjxcP+X+4vX1bddneC0LK7vnyH+uy8vPdRiy7uxYOeyyeXyWxj4S2i0pjkuNUXujYk5ZjhWNnVjZ/4D3zen3q2rXuCSToCGmFWVTzZv211hnXm6yPl60qi50e6avZe+08UcR/96EuER158KxCi1nWmEuy2ZcN33rgzNhEHuJOy0yvrn+p27nm2VLPC9fORf5nzhbXy5ZmjrlS09Ytj9bnNDS8Xnkusj1Jbcd4/NleeN89vTnEWsiV5fdcUzE+Yz5ok1WI8/vimn6ywhCVhyqOvNAQJEU/u3ArzuhVMQUxT0VG6fpDQV9Jnf9KWN5X8vEPQV5Fv9sAMCYGwSAgCW/ZC2fFjnyXwWXvwOAL29dHAUA3w/ZUg7e/sv0iU8AyMAAAAS8LK3iSwADSW1A8D9CyX+AJbmA8Dvy5ksU11fgXI+uaUOfCqJX/U+NACihwwEAhHFUlCfgIEEJYA/wCIQoe4AhAmeAY7BbIKCzv0CEJgkCGTqmQIiApDQCQUULgCEqa4BDoj3EGOoxYiz1AiQgKrcgESp6dbkkSPQZstm18nJqUKeem5pG/8unpksSrXvlcTLysDGzcg1iBceukRWV7WocD7d6dk5Iurs6Dba7h0lfZnYt+rUhWr6zk5mRi5WbVyurfkTj97BkFas6262ZkdMAffW/rXyEGtl0Rhwd+ximlVtWWXuzJhBVPVoNC+hZv8r0Dexs1GTlk5gMMThY3/6MBhpgCrWhPIU1MCebqVU/1s9iZWDd/o7V7Gq52doEXAwSOjbxGmCggSdWrT7t1KoM0AsWKORuj2gMVVv+ZUY2HACAjwEaXnqN2hdPWA0AAA==', NAME = 'Bello Hub', SIZE_PT = 218;
  const NAMED = { full: { from: 2.62, length: 4.8 }, short: { from: 0.86, length: 2.4 } };
  let nameSheet = null;
  function placeName(g) { g.font = '500 ' + SIZE_PT + 'px BelloName'; const tr = -0.015 * SIZE_PT; const xs = []; let w = 0; for (let i = 0; i < NAME.length; i++) { xs.push(g.measureText(NAME.slice(0, i)).width + tr * i); w = g.measureText(NAME.slice(0, i + 1)).width + tr * i; } return { xs, w }; }
  function drawName(g, t, from, ink, ground) {
    const SW = 1400, SH = 620, M = 0.7; nameSheet = nameSheet || (() => { const c = document.createElement('canvas'); c.width = SW * M; c.height = SH * M; return { c, g: c.getContext('2d', { willReadFrequently: true }) }; })();
    const a = nameSheet.g; a.setTransform(1, 0, 0, 1, 0, 0); a.clearRect(0, 0, SW * M, SH * M); a.scale(M, M); a.lineJoin = a.lineCap = 'round'; a.fillStyle = a.strokeStyle = ink;
    const { xs, w } = placeName(a), x0 = (SW - w) / 2, base = 420; a.textBaseline = 'alphabetic';
    for (let i = 0; i < NAME.length; i++) {
      if (NAME[i] === ' ') continue; const p = span(t, from + 0.045 * i, from + 0.045 * i + 0.8); if (p <= 0) continue;
      const k = spring(p), fat = 1 - inOut(span(p, 0.05, 0.62)), cw = a.measureText(NAME[i]).width, cx = x0 + xs[i] + cw / 2, mid = base - SIZE_PT * 0.3, sc = 0.18 + 0.82 * k;
      a.save(); a.translate(cx, mid - 235 * (1 - out(span(p, 0, 0.7)))); a.scale(sc, sc); a.translate(-cw / 2, SIZE_PT * 0.3);
      if (fat > 0.01) { a.lineWidth = 74 * fat; a.strokeText(NAME[i], 0, 0); } a.fillText(NAME[i], 0, 0); a.restore();
    }
    g.drawImage(nameSheet.c, N / 2 - SW / 2, 0, SW, SH);
    return base;
  }

  function draw(g, W, H, t, art, opt) {
    opt = opt || {}; const T = opt.short ? SHORT : FULL;
    g.setTransform(1, 0, 0, 1, 0, 0); g.clearRect(0, 0, W, H);
    const ground = opt.ground || 'dark';
    if (ground !== 'none') { g.fillStyle = ground === 'light' ? '#FAFAF9' : '#0B0B0B'; g.fillRect(0, 0, W, H); if (ground === 'dark') mist(g, W, H, t, out(span(t, 0, 0.5)), false); }
    const named = opt.name ? (opt.short ? NAMED.short : NAMED.full) : null, lift = named ? spring(span(t, named.from - 0.1, named.from + 0.8)) : 0;
    const side = Math.min(W, H) * (opt.scale || 0.56) * (1 - 0.12 * lift), s = side / N;
    const settle = span(t, T.settle[0], T.settle[1]);
    const breathe = 1 + 0.035 * Math.sin(Math.PI * settle) * (1 - settle * 0.3);
    const nameInk = opt.nameColor || (ground === 'light' ? '#1A1A1A' : IVORY);
    // The icon goes up and the name is born under it: the two together stay centred.
    const cy = H / 2 - 150 * s * lift;
    if (named && t > named.from) { g.save(); g.translate(W / 2, cy); g.scale(s, s); g.translate(-N / 2, 512 + 64 - 236 + 0); drawName(g, t, named.from, nameInk); g.restore(); }
    g.translate(W / 2, cy); g.scale(s * breathe, s * breathe); g.translate(-N / 2, -N / 2);
    const orange = inOut(span(t, T.orange[0], T.orange[1])), grow = inOut(span(t, T.grow[0], T.grow[1])), relief = back(span(t, T.relief[0], T.relief[1]));
    const line = opt.lineColor || (ground === 'light' ? '#E84A10' : IVORY);
    // 5. The orange opens from inside the bowl and fills the icon's outline.
    if (orange > 0) {
      g.save(); squircle(g, N); g.clip(); g.fillStyle = ORANGE;
      if (orange >= 1) g.fillRect(0, 0, N, N); else { g.beginPath(); g.ellipse(560, 640, 940 * orange, 1010 * orange, 0, 0, 7); g.fill(); }
      g.restore();
    }
    // 4. What she remembers: the green comes out from behind the letter, never inside the bowl.
    if (span(t, T.relief[0], T.relief[1]) > 0) {
      const b = B.getContext('2d'); b.setTransform(1, 0, 0, 1, 0, 0); b.clearRect(0, 0, N, N);
      const k = 0.78 + 0.22 * relief; b.translate(470, 500); b.scale(k, 0.94 + 0.06 * relief); b.translate(-470, -500); b.drawImage(art.relief, 0, 0);
      b.setTransform(1, 0, 0, 1, 0, 0);
      if (k < 1) { b.globalCompositeOperation = 'destination-in'; b.drawImage(art.relief, 0, 0); b.globalCompositeOperation = 'source-over'; }
      else if (relief >= 1 && span(t, T.relief[0], T.relief[1]) >= 1) { b.clearRect(0, 0, N, N); b.drawImage(art.relief, 0, 0); }
      g.globalAlpha = clamp(span(t, T.relief[0], T.relief[1]) * 4); g.drawImage(B, 0, 0); g.globalAlpha = 1;
    }
    // 1 to 3. The line: down the stem (the visits light up), round the foot, and back to the stem.
    const u = span(t, T.line[0], T.line[1]), f = opt.short ? Math.max(0.46, 0.5 - 0.5 * Math.cos(Math.PI * u)) : 0.5 - 0.5 * Math.cos(Math.PI * u);
    if (STARTS[opt.start]) {
      const p = span(t, T.start[0], T.start[1]);
      if (p >= 1) {
        const a = A.getContext('2d'); a.setTransform(1, 0, 0, 1, 0, 0); a.clearRect(0, 0, N, N); a.drawImage(art.front, 0, 0);
        const ink = 1 - span(orange, 0.12, 0.5); if (line !== IVORY && ink > 0) { a.globalCompositeOperation = 'source-atop'; a.globalAlpha = ink; a.fillStyle = line; a.fillRect(0, 0, N, N); a.globalAlpha = 1; a.globalCompositeOperation = 'source-over'; }
        g.drawImage(A, 0, 0);
      } else if (p > 0) g.drawImage(paintStart(art, opt.start, p, line), LO, LO, SIZE, SIZE);
    } else if (span(t, T.drop[0], T.drop[1]) > 0) {
      const a = A.getContext('2d'); a.setTransform(1, 0, 0, 1, 0, 0); a.clearRect(0, 0, N, N); a.lineCap = a.lineJoin = 'round';
      if (grow < 1) {
        a.fillStyle = a.strokeStyle = line; const L = clamp(f) * total;
        if (grow <= 0) { if (f > 0) { a.lineWidth = 22; trace(a, f); a.stroke(); } }
        else for (let i = 0; i < pts.length && len[i] <= L; i++) { const r = 11 + (art.widths[i] - 11) * Math.min(1, grow * 1.35); a.beginPath(); a.arc(pts[i][0], pts[i][1], Math.max(2, r), 0, 7); a.fill(); if (i) { a.lineWidth = 2 * Math.max(2, r); a.beginPath(); a.moveTo(pts[i - 1][0], pts[i - 1][1]); a.lineTo(pts[i][0], pts[i][1]); a.stroke(); } }
        const full = span(grow, 0.55, 0.98); if (full > 0) { a.globalAlpha = full; a.drawImage(art.front, 0, 0); a.globalAlpha = 1; }
        if (line !== IVORY && grow > 0) { a.globalCompositeOperation = 'source-atop'; a.globalAlpha = grow; a.fillStyle = IVORY; a.fillRect(0, 0, N, N); a.globalAlpha = 1; a.globalCompositeOperation = 'source-over'; }
      } else a.drawImage(art.front, 0, 0);
      g.drawImage(A, 0, 0);
      const fade = 1 - span(t, T.grow[0], T.grow[0] + 0.22);
      if (fade > 0) {
        for (const v of VISITS) {
          const on = clamp((f - v) / 0.05); if (on <= 0) continue;
          const [x, y] = at(v), age = clamp((f - v) / 0.22);
          g.globalAlpha = fade * (1 - age) * 0.7; g.strokeStyle = '#FF6B33'; g.lineWidth = 7; g.beginPath(); g.arc(x, y, 24 + 60 * age, 0, 7); g.stroke();
          g.globalAlpha = fade; g.fillStyle = '#FF6B33'; g.beginPath(); g.arc(x, y, 27 * back(on), 0, 7); g.fill();
          g.globalAlpha = fade; g.fillStyle = IVORY; g.beginPath(); g.arc(x, y, 10 * on, 0, 7); g.fill();
        }
        // The client: the dot at the head of the line.
        const d = span(t, T.drop[0], T.drop[1]), [hx, hy] = at(f), y = hy - 300 * Math.pow(1 - d, 3);
        const arrive = span(t, T.line[1], T.line[1] + 0.2);
        g.globalAlpha = clamp(d * 3) * fade; const q = g.createRadialGradient(hx, y, 0, hx, y, 110); q.addColorStop(0, 'rgba(255,140,90,.55)'); q.addColorStop(1, 'rgba(255,140,90,0)'); g.fillStyle = q; g.fillRect(hx - 120, y - 120, 240, 240);
        g.fillStyle = line; g.beginPath(); g.arc(hx, y, 34 * (0.6 + 0.4 * back(d)), 0, 7); g.fill();
        if (arrive > 0) { g.globalAlpha = (1 - arrive) * fade; g.strokeStyle = '#FF6B33'; g.lineWidth = 8; g.beginPath(); g.arc(hx, y, 36 + 110 * arrive, 0, 7); g.stroke(); }
        g.globalAlpha = 1;
      }
    }
    // Last: the two layers exactly as in the app icon.
    if ((grow >= 1 || STARTS[opt.start]) && span(t, T.relief[0], T.relief[1]) >= 1 && orange >= 1) {
      g.save(); squircle(g, N); g.clip(); g.fillStyle = ORANGE; g.fillRect(0, 0, N, N); g.drawImage(art.relief, 0, 0); g.drawImage(art.front, 0, 0); g.restore();
    }
  }
  // How wide the letter is at each point of the line, so the line grows into the letter's own shape.
  function widths(front) {
    const c = layer(), g = c.getContext('2d'); g.drawImage(front, 0, 0); const d = g.getImageData(0, 0, N, N).data;
    const inside = (x, y) => x >= 0 && y >= 0 && x < N && y < N && d[((y | 0) * N + (x | 0)) * 4 + 3] > 127;
    const raw = pts.map(([x, y]) => { let m = 200; for (let k = 0; k < 48; k++) { const a = k * Math.PI / 24; let r = 0; while (r < m && inside(x + r * Math.cos(a), y + r * Math.sin(a))) r += 1; m = Math.min(m, r); } return m; });
    const w = raw.map((_, i) => { let s = 0, n = 0; for (let k = -8; k <= 8; k++) { const v = raw[Math.max(0, Math.min(raw.length - 1, i + k))]; s += v; n++; } return Math.min(s / n, raw[i] + 2); });
    // The end of the line lies inside the stem: it stays thin, the stem covers it.
    const inStem = pts.findIndex((p, i) => i > 250 && p[0] < 452); for (let i = Math.max(0, inStem); i < w.length; i++) w[i] = 11;
    return w;
  }
  async function load(base, detail) { try { const f = new FontFace('BelloName', Uint8Array.from(atob(FONT), (c) => c.charCodeAt(0)).buffer, { weight: '500' }); document.fonts.add(await f.load()); } catch (e) { console.warn('name font', e); }  const one = (n) => new Promise((ok, no) => { const i = new Image(); i.onload = () => ok(i); i.onerror = no; i.src = (base || '') + n; }); const front = await one('front.png'); return { front, relief: await one('relief.png'), widths: widths(front), sheet: sheet(detail || 560) }; }
  const lengthOf = (o) => o && o.name ? (o.short ? NAMED.short : NAMED.full).length : (o && o.short ? SHORT : FULL).length;
  window.BelloIcon = { draw, load, FULL, SHORT, lengthOf };
})();
