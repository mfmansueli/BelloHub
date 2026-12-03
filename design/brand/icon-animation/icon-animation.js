// Bello Hub icon animation. Every frame is a pure function of time, so the page and the video files match.
// Story: one drop, the client, is born as the tip of the b and fills the whole letter; the rest of the icon grows from it.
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
  // The iOS icon outline (continuous corner).
  function squircle(g, s) { const r = 0.2237 * s * 1.18, k = 0.36; g.beginPath(); g.moveTo(r, 0); g.lineTo(s - r, 0); g.bezierCurveTo(s - r * k, 0, s, r * k, s, r); g.lineTo(s, s - r); g.bezierCurveTo(s, s - r * k, s - r * k, s, s - r, s); g.lineTo(r, s); g.bezierCurveTo(r * k, s, 0, s - r * k, 0, s - r); g.lineTo(0, r); g.bezierCurveTo(0, r * k, r * k, 0, r, 0); g.closePath(); }
  const layer = () => { const c = document.createElement('canvas'); c.width = c.height = N; return c; };
  const A = layer(), B = layer();

  const FULL = { length: 3.6, start: [0.12, 1.78], relief: [1.78, 2.34], orange: [1.86, 2.5], settle: [2.2, 2.75] };
  const SHORT = { length: 1.5, start: [-0.14, 0.5], relief: [0.44, 0.78], orange: [0.46, 0.86], settle: [0.66, 1.0] };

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
  function blob(a, i0, i1, place, radius) {
    let o = null;
    for (let i = i0; i <= i1; i++) {
      const [x, y] = place(i), r = Math.max(0.5, radius(i)); a.beginPath(); a.arc(x, y, r, 0, 7); a.fill();
      if (o) { a.lineWidth = r + o[2]; a.beginPath(); a.moveTo(o[0], o[1]); a.lineTo(x, y); a.stroke(); }
      o = [x, y, r];
    }
  }
  const disc = (a, x, y, rx, ry) => { if (rx > 0) { a.beginPath(); a.ellipse(x, y, rx, Math.max(0.1, ry == null ? rx : ry), 0, 0, 7); a.fill(); } };
  const STARTS = {
    // One drop is born as the tip of the b, runs inside the letter and fills it; behind it the letter plumps up.
    drop(a, p, w) {
      const born = spring(span(p, 0, 0.24)), run = span(p, 0.11, 0.72), f = run * run * (3 - 2 * run), L = f * total;
      const end = f >= 1 ? pts.length - 1 : Math.max(0, len.findIndex((v) => v > L) - 1), tip = at(f);
      const when = new Array(end + 1); for (let i = 0; i <= end; i++) { const u = len[i] / total; let lo = 0, hi = 1; for (let k = 0; k < 18; k++) { const m = (lo + hi) / 2; m * m * (3 - 2 * m) < u ? lo = m : hi = m; } when[i] = 0.11 + lo * 0.61; }
      const fill = (i) => 0.7 + 0.27 * spring(span(p, when[i], when[i] + 0.22)) + 0.07 * Math.sin(Math.PI * span(p, when[i] + 0.02, when[i] + 0.24));
      blob(a, 0, end, (i) => pts[i], (i) => w[i] * fill(i) * Math.min(1, born));
      // The drop at the head: round when it is born, a little longer while it runs, gone into the stem at the end.
      const j = Math.max(0, end - 3), an = run > 0 ? Math.atan2(tip[1] - pts[j][1], tip[0] - pts[j][0]) : 1.5, v = Math.sin(Math.PI * run), gone = 1 - soft(span(run, 0.86, 1));
      const R = (74 + (Math.max(w[end], 46) * 1.02 - 74) * span(run, 0.02, 0.2)) * born * (0.3 + 0.7 * gone);
      a.save(); a.translate(tip[0], tip[1]); a.rotate(an); disc(a, 0, 0, R * (1 + 0.16 * v), R * (1 - 0.06 * v)); a.restore();
      return { goo: 40 * (1 - span(p, 0.74, 0.98)), done: span(p, 0.82, 1) };
    }
  };
  function soften(v, W, H, r, tmp) {
    const n = 2 * r + 1;
    for (let k = 0; k < 2; k++) {
      for (let y = 0; y < H; y++) { let s = 0, o = y * W; for (let x = -r; x < W; x++) { if (x + r < W) s += v[o + x + r]; if (x - r - 1 >= 0) s -= v[o + x - r - 1]; if (x >= 0) tmp[o + x] = s / n; } }
      for (let x = 0; x < W; x++) { let s = 0; for (let y = -r; y < H; y++) { if (y + r < H) s += tmp[(y + r) * W + x]; if (y - r - 1 >= 0) s -= tmp[(y - r - 1) * W + x]; if (y >= 0) v[y * W + x] = s / n; } }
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
    if (r > 0) soften(v, M, M, r, S.tmp);
    const gain = 1 + r * 1.5;
    for (let j = 0, i = 0; j < M; j++) for (let n = 0; n < M; n++, i++) {
      const al = clamp(0.5 + (v[i] - 0.5) * gain), q = i * 4; data[q + 3] = al * 255; if (al <= 0) continue;
      let c0 = base[0], c1 = base[1], c2 = base[2];
      if (o.drops && o.white < 1) { const x = LO + (n + 0.5) * px, y = LO + (j + 0.5) * px; let z = 0, r0 = 0, r1 = 0, r2 = 0; for (const b of o.drops) { const e = Math.max(0.25, ((x - b.x) ** 2 + (y - b.y) ** 2) / 20000), w = 1 / (e * e); z += w; r0 += w * b.c[0]; r1 += w * b.c[1]; r2 += w * b.c[2]; } const w = o.white; c0 = r0 / z + (c0 - r0 / z) * w; c1 = r1 / z + (c1 - r1 / z) * w; c2 = r2 / z + (c2 - r2 / z) * w; }
      data[q] = c0; data[q + 1] = c1; data[q + 2] = c2;
    }
    g.setTransform(1, 0, 0, 1, 0, 0); g.putImageData(out, 0, 0); return S.c;
  }

  // The name, two words stacked in a square block as wide as each other. Letters: OFL fonts, only the glyphs of the name.
  const FONTS = {"rubik":"d09GMgABAAAAAAWIAA8AAAAACfQAAAUwAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGhYbgRIcOgZgP1NUQVREAHQRCAqHaIYvCxYAATYCJAMoBCAFhCoHIBscCMjEh75NezO72EziRHyT0ohLTagoIaYbUlHo+W7F9evEDOgXnKis1e+nNuHxERaFkMkG378Qv4QVKqSirrBAqhpYETkk5Sqs7Dg3owuwY7/VIAACwEUpCE1G+7oAQy6qQZtbZyxA7JDNMYIgiFWsf4WsYTtABrvlERgZk8lFmBoAnqcAjCyFNF6Zj1gYoOvESYGtnRVFUIh2VABhmJ5BmNJBHAwrJ0iH38Rik22dkOzr5SFIfd2dMqThCRIzPKyjAJHupk9AB1CFLpYd0931yUoUknJofaeROfoMpGWpzKzZs1p4fQmTwiVN3yZmkvck4I8hd1AjfQKANEwMHlMksy2yZNf29jl6W+h32IbIxMRmAHFKTPU6iclBdE0QkEhABwhclYjVLIS8iQgJjWhHJ7rRhyGMYnJiE+XcQvtKe1p7TDujndJOaEe1w9q+TsZrlQRE0xDsEyPFZhbCl+cDZGdVqegQBm45HLB/BgGCEG0yWSwRmTwtJDIsdaFCDC4eqELvZJ2Bur6NAVw5SHSuQzxQ9XjgvP2E5VH6RLebWbn6PHE9xRjh6tOsFaiWqwcATsT9ROd+xpSDhDBgZZvizUTKBva61+5y1fOuJ/mIM/q0+x23VX38Vtyx2KM3H2PKI9ejDztjjtx41KZ4rS4XuXsX83mAfniA04kjNx7l6qVrUYfq6TYfvv6GeyknLri5wTtIeEA7rhBczzHlnehIFYfYw7LXetQV19JDFx5xRrvdbqv6/JRDrsizzzHlGWm/M+LMswsVr5cIUCupk6vvxywTPuS6u9sRGbkxMvIb+9ePVUz+ffzlqH1kPVZxP1O4jxdYh/OKF9dYLtoNcyvnljVWrhwrnHfSpWbdkaa8nalu3ZahSNKDGduwivt45UoX/47/9PtPft7HFeZn/iU/++v3v9j3HOtMZdOnbpLY92yc+9l+7uMbuI97H2qTCgpnSMsTrGYhSYhKsA5NT+y9L2VZcHxiYnzwspSkDZVGahFiEzYh07RG3Uo3GyL1dFb9mFw5c7HcUrF2ZjT38Xoi0oC86XHm6yEtyvmATex1E7S3liXsabxCk3P742KX1CZjAfez/dzHncSBH9ycZSmuXFpUZJ8WNcTz2PcsNO+5rMywvFDm56gmXiPsT1wq37RALqnuElqEIiq01tnlkrnzsL3q7EIrLRKEluou7C0XrM+5b2pQYZDl/pysi+agwqCIC/jLVLG4qKCrI4r7+Gb+HQ/tXJRB80K5E3zcy/zcwb5nqfvmWa6AX3OepOPojDdv3++7f1Vw9W9GQfiSzn14/off3MNvVjdoef/r9MfE6SD3l+W0m2+QDeu3aXn/va8/diI/itGHMYc+g1b6FVrpWlTReUilCqpIIqqoHenUhVJ4bo2NMbwAAy7A0IRTvM2Fg6dVEG+axEn8HuKMO7/FcfM6P8U1AjLxmEaEGRc1OlRiSKOHGYvVQShFCp6AICLxWbrmaogRAWA4me6Wu8/DKIZhwwg64IANQ+iHHYvQjX70og8Os9WBMUygEnnMfhOwQ0Y/xuAgWa5swN9yCLkYhYxe5GE2WjED8zCJTvRjEDloxCiG0AUruiGD+kbxHtykELkoQj7yUYVe9MCBUaDeCSxDPnJRUTZ7RUNKaQRx87MwG7PQgqoure5QPmti+BjWT8E8QQzkr/koQAkkLEAfuiF1GJ0DmS0OoBt2QN6AyWXBhNeegIT0JeK96C8FOs+FfYmRg+mxXoJ3o2cJsICpPMjdUMZrY+Tn1Z5C4ecA","mplus":"d09GMgABAAAAAATkABAAAAAACPwAAASNAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGhYbbBxABlYAdBEICoZEhTkLFgABNgIkAygEIAWDfAcgFyQYFhtEB8gEHujdrDeTUEJSy9rQ7kkqaivmXMtCDVYFeh5OxT7NJfN/Of1HvcNeIBsk0FS62785aS9di/K4wLKz/6I9KcASChTTEK+lHaAXbkQ5AkhH9UqEpA9E24BJIfXIaTPmLSNzJLQjJtjQ32HPiqLh8LYYRkYFfh1pQgP6cR9pAQtleBTIFwodH36U3/sWiQ8TA3Q9im66STu8vH/vthGKI9vCwxRHQ7FBiodDsRDF9euKZa4NpJsvtNM0Bx8C0pUPc8MpySviA+qENNKkZUgpNSn9CYhIGIIH5lc4Dk5x2Kmt83awRm8QvZvGicc/+GMkvKABTpD1AhKdTYdmo6HjMIVZHEOYKCPE2dmWVg8O8D7ynvAe9q7yrvAu8y72LvTOoWrp+oXn1UmOBsngBCbNAJHvFAs+Felkm4xyxoD8qoz03Mr0PPOI0mzDKF1LYuK1VuoNkTRNVyNhWSmRNN3Cc9Zdd5vwJR8vecM6lcSry1wS1muvkXjVdC33MeFLPm5ZqUd52yguCvXEI6bpPqYkTNMFhNeSeIl42H1x1S/plHrDSv1t6opJLlzwiBlxH3FExOur3NdF8g0rtRqIdHfila9ZqZnXPyiNvKXwGesfZmoFd+lflBo+IRt12Rfuq4nXUm8k33JfP/aN1Gtjy93XhUYRu9VKvVI2SCKQ+9nmhFd/brojkJx61My+xpZ155UYE882jJyzVi7dd2TD1tiGrb8FN+ToW+f75+Y/3LNo5VRLSCEXmOtC0+JnjVy6kOOVraLKVm1KqHcDgecDgXeVUG3KVlFlP8D/NnDj79l82ncg/97S6qbZ884bKL033C//pQNKqDol1IdCMqVzyfrR1Njhraet3tg92xbC8BPEuabq/VWG/8ZAQNvcfttJZ5183LFj7oHvNS3YG7TM4K5p1dOrOqcFJsqcL7dfRELZ6oCyVa2y1SdCMr1n0bqF0RO/UraqVLZ6bdEnFfk35f2nbMU5ylYHlK1ala0OKFux4oqB2tnX1c6O1IKb/jz5VE4+tYJPAqsWhHbze8Vv7V8XF1yQRw1LzlO2KgviN4Swe2cvRuoQmJOVe+GPT969MavzN7NM+/Je8KVT/lmaIF8d3xf2dv1/je8mvQFugx9+rDf8/wRrfD94u/6d47tpa7zPFCPkiQKQu5knn2WejDNTNnK0HGam2MRaOYejZYiun4SZ4l+UiJBFQR9pPoPNm6ZCDwDrRHuhEjSKNJUkkz9VGlHO6Ndfq3xUMqBKo5ZGkHkTEGUHO9hCOzXUsJ1+tjHIFnZAXM32fUaoJs42ItSwkBnMY8lBgSTGAGEGmM8WtvtOtlNHP1VMZw872EaIKcQZkVMrCLON5vA4MRzqqKaWJtqopp5a6mi6hPVK248XR+hgJnHiRBghzAwqspWD7WgPtkRYhJ2MEGLbj/2OoncUTU7pVOJsYe9Y6SNjaHRaC5v5ZMuIEsYhRVfgsIhtxBkirJC/lPaxkx1Ex5gcc4O2BMbwjqX+4F2ZjXbXf2Os0b70yrxa/YHVXOfOF9qX8iJtHXsYIybmEItsYhkAAA==","fraunces":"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"};
  const WORDS = ['Bello', 'Hub'], BLOCK = 680, GAP = 46, PT = 200;
  const NAMED = { full: { from: 2.62, length: 5.0 }, short: { from: 0.86, length: 2.6 } };
  const measured = {};
  // Real ink of each word, so both lines touch the same two edges.
  function lines(face, same) {
    const id = face + same; if (measured[id]) return measured[id];
    const g = layer().getContext('2d'); g.font = PT + 'px BH-' + face; g.letterSpacing = '-3px';
    const m = WORDS.map((w) => { const b = g.measureText(w); return { w: b.actualBoundingBoxLeft + b.actualBoundingBoxRight, left: b.actualBoundingBoxLeft, up: b.actualBoundingBoxAscent }; });
    const k0 = BLOCK / m[0].w, ks = [k0, same ? k0 : BLOCK / m[1].w]; let y = 0;
    const out = m.map((b, i) => { y += b.up * ks[i] + (i ? GAP : 0); return { word: WORDS[i], size: PT * ks[i], space: -3 * ks[i], x: -b.w * ks[i] / 2 + b.left * ks[i], base: y, up: b.up * ks[i], w: b.w * ks[i] }; });
    return measured[id] = { out, h: y };
  }
  const NW = 1300, NH = 760, LM = 0.7; let nameSheet = null;
  function write(g, face, l, fat, dy) { g.font = l.size + 'px BH-' + face; g.letterSpacing = l.space + 'px'; g.textBaseline = 'alphabetic'; if (fat > 0.5) { g.lineWidth = fat; g.strokeText(l.word, l.x, dy); } g.fillText(l.word, l.x, dy); }
  function wordShape(face, l, pill, fat, r, ink) {
    const W = Math.round(NW * LM), H = Math.round(NH * LM);
    const S = nameSheet = nameSheet || (() => { const c = document.createElement('canvas'); c.width = W; c.height = H; const g = c.getContext('2d', { willReadFrequently: true }); return { c, g, v: new Float32Array(W * H), tmp: new Float32Array(W * H), out: g.createImageData(W, H) }; })();
    const g = S.g; g.setTransform(1, 0, 0, 1, 0, 0); g.clearRect(0, 0, W, H); g.setTransform(LM, 0, 0, LM, W / 2, H / 2); g.fillStyle = g.strokeStyle = '#fff'; g.lineJoin = g.lineCap = 'round';
    if (pill > 0.01) { const h = (l.up + 70) * pill, w = l.w + 70; g.beginPath(); g.roundRect(-w / 2, -h / 2, w, h, Math.min(h / 2, 96)); g.fill(); }
    write(g, face, l, fat, l.up / 2);
    const d = g.getImageData(0, 0, W, H).data; for (let i = 0; i < S.v.length; i++) S.v[i] = d[i * 4 + 3] / 255;
    if (r > 0) soften(S.v, W, H, r, S.tmp);
    const gain = 1 + r * 1.4, [c0, c1, c2] = rgb(ink), o = S.out.data; for (let i = 0; i < S.v.length; i++) { const k = i * 4; o[k] = c0; o[k + 1] = c1; o[k + 2] = c2; o[k + 3] = clamp(0.5 + (S.v[i] - 0.5) * gain) * 255; }
    g.setTransform(1, 0, 0, 1, 0, 0); g.putImageData(S.out, 0, 0); return S.c;
  }
  // Each word comes out from under what is above it, as a round block, and slims down into letters.
  function drawName(g, t, from, ink, face, same) {
    const L = lines(face, same).out;
    for (let i = L.length - 1; i >= 0; i--) {
      const l = L[i], p = span(t, from + 0.24 * i, from + 0.24 * i + 1.1); if (p <= 0) continue;
      const q = soft(span(p, 0.12, 0.72)), grow = spring(span(p, 0, 0.8)), s = 0.3 + 0.7 * grow;
      g.save(); g.translate(0, l.base - l.up / 2 - 210 * (1 - spring(span(p, 0, 0.7)))); g.scale(s, 0.5 + 0.5 * soft(span(p, 0, 0.5)));
      if (q > 0.92) { g.fillStyle = g.strokeStyle = ink; g.lineJoin = 'round'; write(g, face, l, 38 * (1 - q), l.up / 2); } else g.drawImage(wordShape(face, l, 1 - inOut(span(q, 0.22, 0.78)), 38 * (1 - q), Math.round(36 * LM * (1 - q)), ink), -NW / 2, -NH / 2, NW, NH);
      g.restore();
    }
  }

  function draw(g, W, H, t, art, opt) {
    opt = opt || {}; const T = opt.short ? SHORT : FULL;
    g.setTransform(1, 0, 0, 1, 0, 0); g.clearRect(0, 0, W, H);
    const ground = opt.ground || 'dark';
    if (ground !== 'none') { g.fillStyle = ground === 'light' ? '#FAFAF9' : '#0B0B0B'; g.fillRect(0, 0, W, H); if (ground === 'dark') mist(g, W, H, t, out(span(t, 0, 0.5)), false); }
    const named = opt.name ? (opt.short ? NAMED.short : NAMED.full) : null, lift = named ? spring(span(t, named.from - 0.1, named.from + 0.8)) : 0;
    const face = opt.face || 'rubik', nameH = named ? lines(face, opt.same).h : 0;
    const side = Math.min(W, H) * (opt.scale || 0.56) * (1 - (opt.scale > 0.7 ? 0.42 : 0.24) * lift), s = side / N;
    const settle = span(t, T.settle[0], T.settle[1]);
    const breathe = 1 + 0.035 * Math.sin(Math.PI * settle) * (1 - settle * 0.3);
    const nameInk = opt.nameColor || (ground === 'light' ? '#1A1A1A' : IVORY);
    // The icon goes up and the name is born under it: the two together stay centred.
    const cy = H / 2 - ((nameH + 96) / 2) * s * lift;
    if (named && t > named.from) { g.save(); g.translate(W / 2, cy); g.scale(s, s); g.translate(0, 512 + 96); drawName(g, t, named.from, nameInk, face, opt.same); g.restore(); }
    g.translate(W / 2, cy); g.scale(s * breathe, s * breathe); g.translate(-N / 2, -N / 2);
    const orange = inOut(span(t, T.orange[0], T.orange[1])), relief = back(span(t, T.relief[0], T.relief[1]));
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
    // 1 to 3. The drop is born as the tip, fills the letter, and the letter is the icon's own.
    {
      const p = span(t, T.start[0], T.start[1]);
      if (p >= 1) {
        const a = A.getContext('2d'); a.setTransform(1, 0, 0, 1, 0, 0); a.clearRect(0, 0, N, N); a.drawImage(art.front, 0, 0);
        const ink = 1 - span(orange, 0.12, 0.5); if (line !== IVORY && ink > 0) { a.globalCompositeOperation = 'source-atop'; a.globalAlpha = ink; a.fillStyle = line; a.fillRect(0, 0, N, N); a.globalAlpha = 1; a.globalCompositeOperation = 'source-over'; }
        g.drawImage(A, 0, 0);
      } else if (p > 0) g.drawImage(paintStart(art, 'drop', p, line), LO, LO, SIZE, SIZE);
    }
    // Last: the two layers exactly as in the app icon.
    if (span(t, T.relief[0], T.relief[1]) >= 1 && orange >= 1) {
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
  async function load(base, detail) { await Promise.all(Object.entries(FONTS).map(async ([k, v]) => { try { document.fonts.add(await new FontFace('BH-' + k, Uint8Array.from(atob(v), (c) => c.charCodeAt(0)).buffer).load()); } catch (e) { console.warn('name font', k, e); } }));  const one = (n) => new Promise((ok, no) => { const i = new Image(); i.onload = () => ok(i); i.onerror = no; i.src = (base || '') + n; }); const front = await one('front.png'); return { front, relief: await one('relief.png'), widths: widths(front), sheet: sheet(detail || 560) }; }
  const lengthOf = (o) => o && o.name ? (o.short ? NAMED.short : NAMED.full).length : (o && o.short ? SHORT : FULL).length;
  window.BelloIcon = { draw, load, FULL, SHORT, lengthOf };
})();
