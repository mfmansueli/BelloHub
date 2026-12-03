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

  const FULL = { length: 3.6, drop: [0.1, 0.42], line: [0.4, 1.6], grow: [1.5, 2.02], relief: [1.78, 2.34], orange: [1.86, 2.5], settle: [2.2, 2.75] };
  const SHORT = { length: 1.5, drop: [-2, -1], line: [-0.34, 0.34], grow: [0.26, 0.56], relief: [0.44, 0.78], orange: [0.46, 0.86], settle: [0.66, 1.0] };

  function mist(g, W, H, t, k, light) {
    const m = Math.max(W, H), list = [['#B23A12', 0.18, 0.2, 0.5, 0], ['#5A2E9C', 0.82, 0.3, 0.45, 1.7], ['#7E2465', 0.3, 0.82, 0.4, 3.1], ['#0E5A5C', 0.78, 0.8, 0.45, 4.4]];
    for (const [c, x, y, a, p] of list) {
      const cx = W * (x + 0.1 * Math.sin(t * 0.55 + p)), cy = H * (y + 0.08 * Math.cos(t * 0.5 + p)), r = m * 0.34;
      const q = g.createRadialGradient(cx, cy, 0, cx, cy, r); const alpha = Math.round(a * k * 150).toString(16).padStart(2, '0');
      q.addColorStop(0, c + alpha); q.addColorStop(1, c + '00'); g.globalCompositeOperation = light ? 'source-over' : 'screen'; g.fillStyle = q; g.fillRect(0, 0, W, H);
    }
    g.globalCompositeOperation = 'source-over';
  }

  function draw(g, W, H, t, art, opt) {
    opt = opt || {}; const T = opt.short ? SHORT : FULL;
    g.setTransform(1, 0, 0, 1, 0, 0); g.clearRect(0, 0, W, H);
    const ground = opt.ground || 'dark';
    if (ground !== 'none') { g.fillStyle = ground === 'light' ? '#FAFAF9' : '#0B0B0B'; g.fillRect(0, 0, W, H); if (ground === 'dark') mist(g, W, H, t, out(span(t, 0, 0.5)), false); }
    const side = Math.min(W, H) * (opt.scale || 0.56), s = side / N;
    const settle = span(t, T.settle[0], T.settle[1]);
    const breathe = 1 + 0.035 * Math.sin(Math.PI * settle) * (1 - settle * 0.3);
    g.translate(W / 2, H / 2); g.scale(s * breathe, s * breathe); g.translate(-N / 2, -N / 2);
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
    if (span(t, T.drop[0], T.drop[1]) > 0) {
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
    if (grow >= 1 && span(t, T.relief[0], T.relief[1]) >= 1 && orange >= 1) {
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
  async function load(base) { const one = (n) => new Promise((ok, no) => { const i = new Image(); i.onload = () => ok(i); i.onerror = no; i.src = (base || '') + n; }); const front = await one('front.png'); return { front, relief: await one('relief.png'), widths: widths(front) }; }
  window.BelloIcon = { draw, load, FULL, SHORT, points: pts };
})();
