
// The clickable prototype: a phone that answers to taps, with every screen of the app and every proposal.
(() => {
  const D = JSON.parse(document.getElementById('pl-data').textContent);
  const $ = (s, from = document) => from.querySelector(s);
  const el = (tag, props = {}, ...kids) => { const n = Object.assign(document.createElement(tag), props); n.append(...kids); return n; };
  const plain = (t) => t.toLowerCase().normalize('NFD').replace(/\p{M}/gu, '');
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const phone = $('.pl-phone'), note = $('.pl-note'), side = $('.pl-side'), info = $('.pl-info'), under = $('.pl-under');
  const whole = (code) => D.parts[code]?.[0] ?? code;    // a code of before can be a part of a longer screen now
  const has = (code) => Boolean(D.screens[whole(code)] || D.boards[whole(code)]);
  const pos = {};                                        // how far down each screen is, in points of the iPhone
  const origin = {};                                     // a board -> the app screen it replaces
  for (const [app, board] of Object.entries(D.replaces)) origin[whole(board)] ??= app;
  for (const [app, board] of Object.entries(D.replaces)) if (D.boards[board]?.of) origin[D.boards[board].of] ??= app;
  let mode = 'propostas', stack = [], walk = null;

  // ----- which screen shows -----
  const shown = (code) => {
    if (mode === 'propostas') return whole(D.replaces[code] ?? D.replaces[whole(code)] ?? code);
    return whole(D.boards[code] && origin[code] ? origin[code] : code);
  };
  const title = (code) => (D.boards[code] ?? D.screens[code])?.t ?? D.parts[code]?.[2] ?? code;
  const top = () => stack[stack.length - 1];

  // ----- the pictures: several in one file, so the page stays under the number of files it may have -----
  const packs = {};
  const pack = (name) => packs[name] ??= fetch(D.base + name).then((r) => { if (!r.ok) throw new Error(r.status); return r.json(); }).catch((e) => { delete packs[name]; throw e; });
  function picture(file, alt) {
    const img = el('img', { alt, draggable: false, decoding: 'async' });
    const name = D.pack[file];
    const load = (left) => pack(name).then((p) => { img.src = 'data:image/jpeg;base64,' + p[file]; })
      .catch(() => { if (left) setTimeout(() => load(left - 1), 1500); else tell('A foto não carregou. Veja a internet e toque de novo.'); });
    load(2);
    return img;
  }
  const ahead = (code) => {
    const names = new Set((D.hot[code]?.els ?? []).flatMap((e) => [D.screens[e.to]?.f, D.long[e.to]?.f]).filter(Boolean).map((f) => D.pack[f]));
    for (const n of [...names].slice(0, 6)) pack(n).catch(() => {});
  };

  // ----- what scrolls -----
  const pt = (n) => 'calc(' + n + 'px*var(--s))';
  const S = () => phone.clientWidth / 402;
  // The part of a screen that scrolls by itself: `unit` is how many of its pixels make a point.
  function scrolls(box, code, view, unit) {
    const bar = el('div', { className: 'pl-bar' });
    let hide = 0;
    view.tabIndex = 0;
    view.setAttribute('role', 'region');
    view.setAttribute('aria-label', title(code));
    view.addEventListener('scroll', () => {
      pos[code] = Math.max(0, view.scrollTop / unit());
      const room = view.scrollHeight - view.clientHeight, q = view.getBoundingClientRect(), p = box.getBoundingClientRect();
      const tall = Math.max(30, q.height * view.clientHeight / view.scrollHeight);
      Object.assign(bar.style, { height: tall + 'px', top: q.top - p.top + (q.height - tall) * Math.min(1, view.scrollTop / Math.max(1, room)) + 'px', right: p.right - q.right + 3 + 'px' });
      bar.classList.toggle('on', room > 1);
      clearTimeout(hide);
      hide = setTimeout(() => bar.classList.remove('on'), 700);
    }, { passive: true });
    box.append(bar);
    box.view = view;
    box.unit = unit;
    const restore = () => {
      if (!view.isConnected) return;
      if (typeof pos[code] === 'object') pos[code] = view.clientHeight ? placeOn(view, pos[code]) : 0;
      view.scrollTop = (pos[code] ?? 0) * unit();
    };
    box.restore = restore;
    queueMicrotask(restore);
  }
  // Where a drawn screen opens: at the part that was asked for, or where the drawing begins.
  function placeOn(view, { to, from, over }) {
    if (over && from) return from;
    const pad = parseFloat(getComputedStyle(view).paddingTop);
    const y = (n) => { let sum = 0; for (; n && n !== view; n = n.offsetParent) sum += n.offsetTop; return Math.max(0, sum - pad); };
    for (const code of [to, D.replaces[to]]) {
      const mark = code && view.querySelector(`[data-at~="${code}"]`);
      if (mark) return y(mark);
    }
    const drawn = [...view.children].find((n) => !n.matches('.lo,.cv') && n.offsetParent);
    const home = drawn ? y(drawn) : 0;
    return home > 0 ? home : from ?? 0;
  }
  // The drawn screens: the page scrolls between the bars that stay.
  function boardScroll(box, code) {
    const view = box.querySelector('.phn > .sheet > .body') ?? box.querySelector('.phn > .body, .phn > .wbody');
    if (!view) return;
    view.classList.add('pl-view');
    queueMicrotask(() => {
      if (!view.isConnected) return;
      const end = view.offsetTop + view.offsetHeight, phn = view.closest('.phn');
      let low = 0;
      for (const n of phn.querySelectorAll('.bot,.tabs,.wbar,.url')) {
        if (n.parentElement !== phn && n.parentElement !== view.parentElement) continue;
        const top = n.offsetTop + (n.parentElement === view.parentElement ? 0 : -(view.parentElement.offsetTop || 0));
        low = Math.max(low, end - top);
      }
      view.style.setProperty('--low', low + 18 + 'px');
    });
    box.still = Boolean(box.querySelector('.phn > .dim, .sheet > .dim'));   // a menu is open over the page
    if (box.still) view.style.overflow = 'hidden';
    if (view.querySelector('.hero.lo')) {                 // the name is in the bar only once the one on the page has gone
      const late = () => view.closest('.phn')?.classList.toggle('pl-late', view.scrollTop < 70);
      view.addEventListener('scroll', late, { passive: true });
      queueMicrotask(late);
    }
    scrolls(box, code, view, () => 1);
  }

  // A screen that is moved in the page loses its place: it is put back before anyone sees it.
  new MutationObserver((rows) => { for (const r of rows) for (const n of r.addedNodes) n.restore?.(); }).observe(phone, { childList: true });

  // ----- drawing one screen -----
  function layer(code) {
    const box = el('div', { className: 'pl-layer' });
    box.dataset.code = code;
    const board = D.boards[code], screen = D.screens[code];
    if (board) {
      box.append(document.getElementById('b-' + code).content.cloneNode(true));
      boardScroll(box, code);
      for (const n of box.querySelectorAll('[data-to],[data-toggle]')) {
        n.setAttribute('role', 'button');
        n.tabIndex = 0;
      }
      return box;
    }
    if (!screen || !screen.f) {
      const opens = (screen?.o ?? []).slice(0, 6).map((c) => {
        const b = el('button', { className: 'pl-btn', type: 'button', textContent: title(c) });
        b.dataset.to = c;
        return b;
      });
      box.append(el('div', { className: 'pl-none' }, el('b', { textContent: code }), el('span', { textContent: title(code) }),
        el('span', { textContent: 'Esta tela existe no app. Falta a foto dela.' }), el('div', { className: 'pl-btns' }, ...opens)));
      return box;
    }
    const pic = el('div', { className: 'pl-pic' });
    if (screen.r) pic.style.aspectRatio = String(1 / screen.r);   // the tap areas are in place before the picture comes
    pic.append(picture(screen.f, screen.t));
    ahead(code);
    const hot = D.hot[code], long = D.long[code], strip = el('div', { className: 'pl-strip' });
    const spots = (hot?.els ?? []).map((e, i) => {
      const [w, h] = hot.size, ratio = screen.r ?? h / w;   // a page of the web is taller than the screen it was cut from
      const b = el('button', { className: 'pl-hot' + (e.to ? ' go' : ''), type: 'button' });
      b.setAttribute('aria-label', e.label || 'Tocar');
      if (e.c) b.style.cssText = `left:${pt(e.x - long.x)};top:${pt(e.y)};width:${pt(e.w)};height:${pt(e.h)}`;
      else b.style.cssText = `left:${e.x / w * 100}%;top:${e.y / (w * ratio) * 100}%;width:${e.w / w * 100}%;height:${e.h / (w * ratio) * 100}%`;
      b.dataset.i = i;
      if (e.to) b.dataset.to = e.to;
      if (e.how) b.dataset.how = e.how;
      if (e.does) b.dataset.does = e.does;
      return [e, b];
    });
    if (long) {
      const view = el('div', { className: 'pl-scroll' }, strip);
      Object.assign(view.style, { left: pt(long.x), top: pt(long.t), width: pt(long.w), height: pt(long.b - long.t) });
      if (long.r) view.style.borderRadius = pt(long.r);
      if (long.low) view.style.borderRadius = '0 0 ' + pt(long.low) + ' ' + pt(long.low);
      if (long.high) view.style.borderRadius = pt(long.high) + ' ' + pt(long.high) + ' 0 0';
      strip.style.height = pt(long.h);
      strip.append(picture(long.f, ''));
      for (const [e, b] of spots) if (e.k === 'dismiss') pic.append(b);   // the way out beside a sheet is under what scrolls
      pic.append(view);
      if (long.tabs) {                                  // what scrolls passes under the tab bar
        const tabs = el('div', { className: 'pl-tabs' });
        tabs.append(picture(long.tabs, ''));
        pic.append(tabs);
      }
      scrolls(box, code, view, S);
    }
    pic.append(el('i', { className: 'pl-mark' }));       // motion.js puts its copies here: over the picture, under the taps
    for (const [e, b] of spots) if (e.c) strip.append(b); else if (!b.isConnected && b.parentElement !== pic) pic.append(b);
    box.prepend(pic);
    return box;
  }

  function animate(next, how, back) {
    const old = [...phone.querySelectorAll('.pl-layer')].pop();
    phone.insertBefore(next, note);
    next.restore?.();
    if (window.Motion?.enter({ next, old, how, back })) return;
    const finish = () => { for (const l of [...phone.querySelectorAll('.pl-layer')]) if (l !== next) l.remove(); };
    if (!old || calm.matches || how === 'none' || !next.animate) { finish(); return; }
    const opt = { duration: 320, easing: 'cubic-bezier(.2,.8,.2,1)' };
    const up = how === 'sheet' || how === 'cover';
    if (how === 'menu' || how === 'tab' || how === 'replace') { next.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 160 }).onfinish = finish; return; }
    if (!back) {
      next.animate([{ transform: up ? 'translateY(100%)' : 'translateX(100%)' }, { transform: 'none' }], opt).onfinish = finish;
      if (!up) old.animate([{ transform: 'none' }, { transform: 'translateX(-28%)' }], opt);
    } else {
      phone.insertBefore(next, old);
      const a = old.animate([{ transform: 'none' }, { transform: up ? 'translateY(100%)' : 'translateX(100%)' }], { ...opt, fill: 'forwards' });
      a.onfinish = finish;
      if (!up) next.animate([{ transform: 'translateX(-28%)' }, { transform: 'none' }], opt);
    }
  }

  function draw(how = 'push', back = false) {
    const code = shown(top().code);
    animate(layer(code), how, back);
    panel(code);
    for (const b of side.querySelectorAll('[data-open]')) b.setAttribute('aria-current', String(b.dataset.open === code));
    try { history.replaceState(null, '', '#' + code); } catch {}
  }

  // ----- moving -----
  function go(to, how) {
    if (to === 'back' || to === 'dismiss') {
      if (stack.length < 2) {
        const up = D.parent[shown(top().code)];
        if (up && has(up)) { stack = [{ code: up, how: 'push' }]; draw('push', true); return; }
        tell('Esta é a primeira tela deste caminho.');
        return;
      }
      const gone = stack.pop();
      draw(gone.how, true);
      return;
    }
    if (to.startsWith('tab:')) {
      stack = [{ code: D.tabs[Number(to.slice(4))], how: 'tab' }];
      draw('tab');
      return;
    }
    if (!has(to)) { tell('Esta tela ainda não está no protótipo.'); return; }
    const part = D.parts[to];
    const at = stack.map((s) => shown(s.code)).lastIndexOf(shown(to));
    const same = at === stack.length - 1, scr = shown(to);
    if (at < 0 || part || (same && to !== scr)) pos[scr] = start(to, how);
    if (at >= 0 && at < stack.length - 1) {
      const gone = top();
      stack = stack.slice(0, at + 1);
      draw(gone.how, true);
      return;
    }
    if (same) { slide(); return; }
    const kind = how || D.how[to] || 'push';
    const entry = { code: to, how: kind };
    if (kind === 'replace') stack[stack.length - 1] = { ...entry, how: top().how }; else stack.push(entry);
    draw(kind);
  }
  const bar = (code) => document.getElementById('b-' + code)?.content.querySelector('.nav>b')?.firstChild?.textContent;
  // Where the screen of a code starts: a code can be a part of it.
  const start = (to, how) => (D.boards[shown(to)] ? { ...fresh(shown(to), how), to } : D.parts[to] ? D.parts[to][1] : fresh(shown(to), how));
  function slide() {                                      // the same screen, at another part
    const box = [...phone.querySelectorAll('.pl-layer')].pop(), code = box?.dataset.code;
    if (!box?.view) return;
    if (typeof pos[code] === 'object') pos[code] = placeOn(box.view, pos[code]);
    box.view.scrollTo({ top: (pos[code] ?? 0) * box.unit(), behavior: calm.matches ? 'auto' : 'smooth' });
  }
  // Where a screen is when it opens: at its top, or as far down as its picture was taken. Another state of the screen
  // that is open stays where that one is.
  const base = (code) => { for (let i = 0; i < 6; i++) { const of = (D.screens[code] ?? D.boards[code])?.of; if (!of || of === code) break; code = of; } return code; };
  function fresh(code, how) {
    const taken = D.long[code]?.at ?? 0, from = stack.length ? shown(top().code) : null;
    if (D.boards[code]) {
      const over = /class="dim|class="ask/.test(document.getElementById('b-' + code).innerHTML);   // a menu over the page that is open
      const near = from && D.boards[from] && (over || how === 'replace') && bar(from) === bar(code);
      return { to: code, from: near && typeof pos[from] === 'number' ? pos[from] : 0, over };
    }
    if (!taken && from && D.long[from] && D.long[code] && base(from) === base(code) && how !== 'sheet') return Math.min(pos[from] ?? 0, D.long[code].h - D.long[code].b + D.long[code].t);
    return taken;
  }
  function open(code) {
    walk = null;
    const trail = [code];
    for (let p = D.parent[code] ?? D.parent[whole(code)]; p && has(p) && !trail.includes(p) && trail.length < 8; p = D.parent[p]) trail.unshift(p);
    stack = trail.map((c) => ({ code: c, how: D.how[c] || 'push' }));
    for (const c of trail) pos[shown(c)] = D.boards[shown(c)] ? { to: c } : D.long[shown(c)]?.at ?? 0;
    if (code !== whole(code)) pos[shown(code)] = D.boards[shown(code)] ? { to: code } : D.parts[code]?.[1] ?? pos[shown(code)];
    draw('none');
    side.classList.remove('open');
  }
  let quiet;
  function tell(text) {
    note.textContent = text;
    note.classList.add('on');
    clearTimeout(quiet);
    quiet = setTimeout(() => note.classList.remove('on'), 1900);
  }
  function flash() {
    phone.classList.add('pl-flash');
    setTimeout(() => phone.classList.remove('pl-flash'), 450);
  }

  phone.addEventListener('click', (event) => {
    const toggle = event.target.closest('[data-toggle]');
    if (toggle) { flip(toggle); return; }
    const to = event.target.closest('[data-to]');
    if (to) { go(to.dataset.to, to.dataset.how); return; }
    const spot = event.target.closest('.pl-hot');
    if (spot) { tell(spot.dataset.does || 'Este toque ainda não tem tela.'); return; }
    flash();
  });
  phone.addEventListener('keydown', (event) => {
    if ((event.key === 'Enter' || event.key === ' ') && event.target.matches('[data-to]:not(button),[data-toggle]:not(button)')) {
      event.preventDefault();
      event.target.click();
    }
  });
  function flip(n) {
    const group = n.dataset.toggle;
    if (group === 'one') for (const other of n.parentElement.querySelectorAll('[data-toggle=one]')) other.classList.remove('on');
    n.classList.toggle(n.classList.contains('tg') ? 'o' : 'on', group === 'one' ? true : undefined);
  }

  // The wheel over a bar that stays moves the page under it too.
  phone.addEventListener('wheel', (event) => {
    const box = [...phone.querySelectorAll('.pl-layer')].pop(), view = box?.view;
    if (view && !box.still && !view.contains(event.target) && Math.abs(event.deltaY) > Math.abs(event.deltaX)) view.scrollTop += event.deltaY;
  }, { passive: true });
  const swap = (code) => { pos[shown(code)] = fresh(shown(code)); stack[stack.length - 1] = { ...top(), code }; draw('replace'); };

  window.Motion?.start({ D, phone, note, picture, layer, go, swap, shown, stack: () => stack, down: (code) => (typeof pos[code] === 'number' ? pos[code] : 0) });
  window.Live?.start({ D, phone, under, go, open, tell, shown, stack: () => stack });

  // ----- the panel beside the phone -----
  const chip = (code) => {
    const b = el('button', { type: 'button' }, el('b', { textContent: code }), title(code));
    b.addEventListener('click', () => open(code));
    return el('li', {}, b);
  };
  function panel(code) {
    const board = D.boards[code], screen = D.screens[code];
    info.replaceChildren();
    if (walk) info.append(stepper());
    info.append(el('span', { className: 'pl-code' + (board && board.tag !== 'same' ? ' new' : ''), textContent: code }),
      el('span', { className: 'pl-tag' + (board && board.tag !== 'same' ? '' : ' old'), textContent: board ? D.tagName[board.tag] : D.waiting ? 'no app hoje' : 'no app' }),
      el('h2', { textContent: title(code) }));
    const text = el('p');
    text.textContent = board ? board.n : screen?.c ?? '';
    info.append(text);
    const pair = board ? origin[code] : D.replaces[code];
    if (pair && D.waiting) {
      info.append(el('h3', { textContent: board ? 'No lugar da tela de hoje' : 'Tem proposta para esta tela' }), el('ul', { className: 'pl-chips' }, chipOf(pair)));
    }
    const states = Object.keys(D.screens).filter((c) => D.screens[c].of === code)
      .concat(Object.keys(D.boards).filter((c) => D.boards[c].of === code));
    if (states.length) info.append(el('h3', { textContent: 'Outros estados desta tela' }), el('ul', { className: 'pl-chips' }, ...states.map(chip)));
    const pieces = Object.keys(D.parts).filter((c) => shown(c) === code);
    if (pieces.length) info.append(el('h3', { textContent: 'Partes desta tela' }), el('ul', { className: 'pl-chips' }, ...pieces.map(chip)));
    const next = [...new Set((screen?.o ?? []).map(shown))].filter((c) => c !== code);
    if (next.length) info.append(el('h3', { textContent: 'Daqui vai para' }), el('ul', { className: 'pl-chips' }, ...next.map(chip)));
    under.replaceChildren();
    const back = el('button', { className: 'pl-btn', type: 'button', textContent: 'Voltar' });
    back.addEventListener('click', () => go('back'));
    const start = el('button', { className: 'pl-btn', type: 'button', textContent: 'Início do app' });
    start.addEventListener('click', () => { walk = null; go('tab:0'); });
    const spots = el('button', { className: 'pl-btn', type: 'button', textContent: 'Mostrar onde tocar' });
    spots.setAttribute('aria-pressed', String(phone.classList.contains('pl-show')));
    spots.addEventListener('click', () => { phone.classList.toggle('pl-show'); spots.setAttribute('aria-pressed', String(phone.classList.contains('pl-show'))); });
    under.append(back, start, spots);
    const lists = el('button', { className: 'pl-btn pl-mob', type: 'button', textContent: 'Telas' });
    lists.addEventListener('click', () => side.classList.add('open'));
    const about = el('button', { className: 'pl-btn pl-mob inf', type: 'button', textContent: code });
    about.addEventListener('click', () => info.classList.toggle('open'));
    under.append(lists, about);
    const shut = el('button', { className: 'pl-btn pl-mob inf', type: 'button', textContent: 'Fechar' });
    shut.addEventListener('click', () => info.classList.remove('open'));
    info.append(el('div', { style: 'margin-top:18px' }, shut));
  }
  function chipOf(code) {
    const b = el('button', { type: 'button' }, el('b', { textContent: code }), title(code));
    b.addEventListener('click', () => { setMode(mode === 'hoje' ? 'propostas' : 'hoje'); });
    return el('li', {}, b);
  }

  // ----- ready-made paths -----
  function stepper() {
    const box = el('div', { className: 'pl-step' });
    box.append(el('p', { textContent: walk.title + ': passo ' + (walk.at + 1) + ' de ' + walk.steps.length }));
    const prev = el('button', { className: 'pl-btn', type: 'button', textContent: 'Anterior', disabled: walk.at === 0 });
    const next = el('button', { className: 'pl-btn pri', type: 'button', textContent: walk.at === walk.steps.length - 1 ? 'Terminar' : 'Próximo' });
    prev.addEventListener('click', () => step(-1));
    next.addEventListener('click', () => (walk.at === walk.steps.length - 1 ? (walk = null, panel(shown(top().code))) : step(1)));
    box.append(el('div', { className: 'pl-btns' }, prev, next));
    return box;
  }
  const at = (code) => (D.boards[shown(code)] ? { to: code } : D.parts[code]?.[1] ?? D.long[shown(code)]?.at ?? 0);
  function step(by) {
    walk.at += by;
    const code = walk.steps[walk.at];
    if (by > 0 || !D.parts[code]) pos[shown(code)] = at(code);
    if (D.parts[code] && shown(top().code) === shown(code) && by > 0) {   // the same screen, further down
      stack.push({ code, how: 'none' });
      draw('none');
      return;
    }
    if (by > 0) { stack.push({ code, how: D.how[code] || 'push' }); draw(D.how[code] || 'push'); } else { const gone = stack.pop(); if (!stack.length) stack = [{ code, how: 'push' }]; else stack[stack.length - 1] = { ...top(), code }; draw(gone.how, true); }
  }
  function play(path) {
    walk = { ...path, at: 0 };
    stack = [{ code: path.steps[0], how: 'push' }];
    pos[shown(path.steps[0])] = at(path.steps[0]);
    draw('none');
    side.classList.remove('open');
  }

  // ----- the list -----
  function item(code, inner) {
    const s = D.screens[code], b = el('button', { type: 'button', className: (inner ? 'in ' : '') + (s && !s.f ? 'off' : '') }, el('b', { textContent: code }), el('span', { textContent: title(code) }));
    b.dataset.open = code;
    b.dataset.find = plain(code + ' ' + title(code));
    b.addEventListener('click', () => open(code));
    return el('li', {}, b);
  }
  const lists = $('.pl-lists');
  for (const g of D.groups) {
    const d = el('details', {}, el('summary', {}, g.title, el('span', { textContent: (g.new ? 'proposta · ' : '') + g.codes.length })));
    const rows = g.codes.flatMap((c) => [item(c, Boolean((D.screens[c] ?? D.boards[c]).of)), ...Object.keys(D.parts).filter((p) => D.parts[p][0] === c).map((p) => item(p, true))]);
    d.append(el('ul', { className: 'pl-list' }, ...rows));
    lists.append(d);
  }
  for (const [name, rows, isOpen] of [['Caminhos do app', D.paths.filter((p) => !p.new), !D.waiting], ['Caminhos das propostas', D.paths.filter((p) => p.new), true]]) {
  if (!rows.length) continue;
  const paths = el('details', { open: isOpen }, el('summary', {}, name, el('span', { textContent: String(rows.length) })));
  paths.append(el('ul', { className: 'pl-list' }, ...rows.map((p) => {
    const b = el('button', { type: 'button' }, el('b', { textContent: p.steps.length + ' telas' }), el('span', { textContent: p.title }));
    b.dataset.find = plain(p.title);
    b.addEventListener('click', () => play(p));
    return el('li', {}, b);
  })));
  lists.prepend(paths);
  }
  const find = $('#pl-find');
  const none = el('p', { className: 'pl-lede', textContent: 'Nenhuma tela com esse nome. Tente outra palavra ou o código.', hidden: true });
  lists.before(none);
  find.addEventListener('input', () => {
    const words = plain(find.value.trim()).split(/\s+/).filter(Boolean);
    let total = 0;
    for (const d of lists.querySelectorAll('details')) {
      let n = 0;
      for (const b of d.querySelectorAll('[data-find]')) {
        const hit = words.every((w) => (' ' + b.dataset.find).includes(' ' + w) || (w.includes('-') && b.dataset.find.includes(w)));
        b.parentElement.hidden = !hit;
        n += hit ? 1 : 0;
      }
      d.hidden = n === 0;
      if (words.length) d.open = n > 0;
      total += n;
    }
    none.hidden = total > 0;
  });
  find.form.addEventListener('submit', (event) => {
    event.preventDefault();
    const code = find.value.trim().toUpperCase();
    const first = has(code) ? code : lists.querySelector('li:not([hidden]) > [data-open]')?.dataset.open;
    if (first) open(first);
  });

  // ----- today / with the proposals -----
  function setMode(to) {
    mode = to;
    for (const b of document.querySelectorAll('.pl-seg button')) b.setAttribute('aria-pressed', String(b.value === mode));
    draw('none');
  }
  for (const b of document.querySelectorAll('.pl-seg button')) b.addEventListener('click', () => setMode(b.value));

  // ----- every screen, as pictures -----
  const all = $('.pl-all'), grid = $('.pl-groups');
  const seen = new IntersectionObserver((rows) => {
    for (const r of rows) {
      if (!r.isIntersecting) continue;
      seen.unobserve(r.target);
      const code = r.target.dataset.code, t = document.getElementById('b-' + code);
      if (t) r.target.append(t.content.cloneNode(true));
      else if (D.screens[code]?.f) r.target.append(picture(D.screens[code].f, ''));
    }
  }, { root: all, rootMargin: '400px' });
  let built = false;
  $('#pl-all-open').addEventListener('click', () => {
    if (!built) {
      built = true;
      for (const g of D.groups) {
        const box = el('div', { className: 'pl-grid' });
        for (const c of g.codes) {
          const thumb = el('span', { className: 'pl-thumb' + (D.boards[c] ? ' new' : '') });
          thumb.dataset.code = c;
          const b = el('button', { type: 'button' }, thumb, el('small', {}, el('b', { textContent: c + ' ' }), title(c)));
          b.addEventListener('click', () => { all.hidden = true; open(c); });
          box.append(b);
          seen.observe(thumb);
        }
        grid.append(el('h2', { textContent: g.title }), box);
      }
    }
    all.hidden = false;
    $('#pl-all-close').focus();
  });
  $('#pl-all-close').addEventListener('click', () => { all.hidden = true; });
  addEventListener('keydown', (e) => {
    if (e.key === 'Escape') { all.hidden = true; side.classList.remove('open'); info.classList.remove('open'); }
  });
  $('#pl-side-close').addEventListener('click', () => side.classList.remove('open'));

  // ----- the phone's size -----
  const stage = $('.pl-stage');
  function fit() {
    const small = innerWidth <= 760;
    const room = stage.clientHeight - (small ? 120 : 96), wide = stage.clientWidth - (small ? 28 : 40);
    const s = Math.max(.42, Math.min(1.05, room / 892, wide / 420));
    stage.style.setProperty('--s', s.toFixed(4));
    for (const l of phone.querySelectorAll('.pl-layer')) l.restore?.();
  }
  addEventListener('resize', fit);
  fit();

  const asked = () => { const c = decodeURIComponent(location.hash.slice(1)); return has(c) ? c : null; };
  addEventListener('hashchange', () => { const c = asked(); if (c && c !== shown(top().code)) open(c); });
  const first = asked();
  stack = [{ code: D.tabs[0], how: 'tab' }];
  if (first) open(first); else draw('none');
})();
