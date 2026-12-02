// Search, filters, area menu and the full-size picture. No network, nothing stored.
(() => {
  const all = (selector, from = document) => [...from.querySelectorAll(selector)];
  const one = (selector) => document.querySelector(selector);
  const plain = (text) => text.toLowerCase().normalize('NFD').replace(/\p{M}/gu, '');
  const root = document.documentElement, bar = one('.px-bar'), field = one('#busca'), found = one('.px-found'), empty = one('.px-empty');
  const boards = all('figure.board').map((board) => ({ board, text: plain(board.dataset.find) }));
  let mode = 'tudo';

  const measure = () => root.style.setProperty('--bar', bar.offsetHeight + 'px');
  addEventListener('resize', measure);
  measure();

  function apply() {
    const words = plain(field.value.trim()).split(/\s+/).filter(Boolean);
    let shown = 0;
    for (const { board, text } of boards) {
      const proposal = board.classList.contains('px-prop');
      const kept = mode === 'tudo' || (mode === 'hoje' ? !proposal : proposal || board.dataset.changes === '1');
      const hit = words.every((word) => text.includes(word));
      board.hidden = !(kept && hit);
      if (!board.hidden) shown += 1;
    }
    for (const part of all('.px-set, .px-area')) part.hidden = all('figure.board', part).every((board) => board.hidden);
    for (const part of all('[data-quiet]')) part.hidden = words.length > 0 || (mode !== 'tudo' && part.dataset.quiet !== mode);
    found.textContent = words.length || mode !== 'tudo' ? (shown === 1 ? '1 tela' : shown + ' telas') : '';
    empty.hidden = shown > 0;
    measure();
  }

  field.addEventListener('input', apply);
  field.form.addEventListener('submit', (event) => {
    event.preventDefault();
    const code = field.value.trim().toUpperCase();
    const exact = boards.find(({ board }) => board.id === code || board.dataset.code === code);
    const first = exact ?? boards.find(({ board }) => !board.hidden);
    if (first) first.board.scrollIntoView();
    field.blur();
  });
  for (const button of all('.px-seg button')) {
    button.addEventListener('click', () => {
      mode = button.value;
      all('.px-seg button').forEach((other) => other.setAttribute('aria-pressed', String(other === button)));
      apply();
    });
  }
  one('#area').addEventListener('change', (event) => {
    const target = document.getElementById(event.target.value);
    event.target.selectedIndex = 0;
    if (!target) return;
    show(target);
    target.scrollIntoView();
  });

  // A link to a screen that the filter or the search hides brings everything back first.
  function show(target) {
    if (!target || target.offsetParent !== null) return;
    field.value = '';
    one('.px-seg button[value=tudo]').click();
  }
  addEventListener('click', (event) => {
    const link = event.target.closest('a[href^="#"]');
    if (link) show(document.getElementById(decodeURIComponent(link.getAttribute('href').slice(1))));
  });

  const full = one('.px-full');
  addEventListener('click', (event) => {
    const shot = event.target.closest('.px-shot');
    if (shot) {
      const board = shot.closest('figure');
      one('.px-full b').textContent = board.id + ' ' + board.querySelector('.bt').textContent;
      one('.px-full img').src = shot.querySelector('img').src;
      one('.px-full img').alt = shot.querySelector('img').alt;
      full.showModal();
      one('.px-full div').scrollTop = 0;
    } else if (event.target === full || event.target.closest('.px-full button')) {
      full.close();
    }
  });
})();
