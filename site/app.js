// Язык и демо-карточка. Подключается в <head>, чтобы язык стоял до первой отрисовки.
(() => {
  const root = document.documentElement;
  let lang;
  try { lang = localStorage.getItem('lang'); } catch {}
  if (lang !== 'en' && lang !== 'ru') lang = /^ru/i.test(navigator.language) ? 'ru' : 'en';
  root.classList.add('js');

  function setLang(next) {
    lang = next;
    root.lang = next;
    root.classList.toggle('ru', next === 'ru');
    document.title = root.dataset[next === 'ru' ? 'titleRu' : 'titleEn'];
    document.querySelectorAll('[data-set-lang]').forEach(b => b.setAttribute('aria-pressed', b.dataset.setLang === next));
  }
  setLang(lang);

  document.addEventListener('DOMContentLoaded', () => {
    setLang(lang);
    document.querySelectorAll('[data-set-lang]').forEach(b => b.addEventListener('click', () => {
      setLang(b.dataset.setLang);
      try { localStorage.setItem('lang', lang); } catch {}
    }));
    const card = document.querySelector('.top');
    if (card) deck(card);
  });

  function deck(card) {
    const under = document.querySelector('.under');
    const keep = card.querySelector('.keep'), del = card.querySelector('.del');
    const reduce = matchMedia('(prefers-reduced-motion: reduce)');
    const counts = { keep: 0, del: 0 };
    let index = 0, start = null, dx = 0, busy = false;

    function show(x) {
      card.style.transform = reduce.matches ? '' : `translateX(${x}px) rotate(${x / 22}deg)`;
      const p = Math.min(1, Math.abs(x) / 90);
      keep.style.opacity = x > 0 ? p : 0;
      del.style.opacity = x < 0 ? p : 0;
    }

    function swipe(dir) {
      if (busy) return;
      busy = true;
      card.classList.add('anim');
      show(dir * card.offsetWidth * 1.3);
      setTimeout(() => {
        const kind = dir > 0 ? 'keep' : 'del';
        counts[kind]++;
        document.querySelectorAll(`[data-count=${kind}]`).forEach(e => { e.textContent = counts[kind]; });
        card.classList.remove('anim');
        index = (index + 1) % 4;
        card.className = `photo top p${index}`;
        under.className = `photo under p${(index + 1) % 4}`;
        show(0);
        busy = false;
      }, reduce.matches ? 350 : 230);
    }

    card.addEventListener('pointerdown', e => {
      if (busy || e.button) return;
      start = e.clientX;
      dx = 0;
      card.classList.remove('anim');
      card.setPointerCapture(e.pointerId);
    });
    card.addEventListener('pointermove', e => {
      if (start === null) return;
      dx = e.clientX - start;
      show(dx);
    });
    card.addEventListener('pointerup', () => {
      if (start === null) return;
      start = null;
      if (Math.abs(dx) > Math.min(110, card.offsetWidth * 0.28)) return swipe(Math.sign(dx));
      card.classList.add('anim');
      show(0);
    });
    card.addEventListener('pointercancel', () => { start = null; show(0); });
    card.addEventListener('keydown', e => {
      if (e.key !== 'ArrowLeft' && e.key !== 'ArrowRight') return;
      e.preventDefault();
      swipe(e.key === 'ArrowRight' ? 1 : -1);
    });
    document.querySelectorAll('[data-swipe]').forEach(b => b.addEventListener('click', () => swipe(+b.dataset.swipe)));
  }
})();
