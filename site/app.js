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
    // aria-label и alt спанами не переключить: русский текст в data-ru
    document.querySelectorAll('[data-ru]').forEach(e => {
      const a = e.hasAttribute('alt') ? 'alt' : 'aria-label';
      if (!e.dataset.en) e.dataset.en = e.getAttribute(a);
      e.setAttribute(a, e.dataset[next]);
    });
  }
  setLang(lang);

  document.addEventListener('DOMContentLoaded', () => {
    setLang(lang);
    document.querySelectorAll('[data-set-lang]').forEach(b => b.addEventListener('click', () => {
      setLang(b.dataset.setLang);
      try { localStorage.setItem('lang', lang); } catch {}
    }));
    if (document.getElementById('stage')) deck();
  });

  function deck() {
    const cards = [['sunset', 'Jul 12', '12 июля'], ['sea', 'Aug 3', '3 августа'], ['cat', 'Sep 19', '19 сентября'], ['city', 'Oct 7', '7 октября'],
      ['forest', 'May 22', '22 мая'], ['balloons', 'Jun 1', '1 июня'], ['coffee', 'Nov 14', '14 ноября'], ['receipt', 'Nov 28', '28 ноября']];
    const both = (en, ru) => `<span lang="en">${en}</span><span lang="ru">${ru}</span>`;
    const stage = document.getElementById('stage'), demo = document.getElementById('demo');
    const still = matchMedia('(prefers-reduced-motion: reduce)');
    const n = [0, 0];
    let next = 0, busy = false, drag = null, touched = false, top, under;

    function make() {
      const c = cards[next++ % cards.length], d = document.createElement('div'), src = `img/scenes/${c[0]}.svg`;
      d.innerHTML = `<img class="blur" alt="" src="${src}"><img class="photo" alt="${lang === 'ru' ? 'Пример фото' : 'Sample photo'}" data-en="Sample photo" data-ru="Пример фото" src="${src}">` +
        `<div class="cap">${both(c[1], c[2])}</div><div class="tintc"></div><div class="stamp sdel">${both('DELETE', 'УДАЛИТЬ')}</div><div class="stamp skeep">${both('KEEP', 'ОСТАВИТЬ')}</div>`;
      stage.prepend(d);
      return d;
    }
    function setUnder(d) {
      d.className = 'card under';
      d.setAttribute('aria-hidden', 'true');
    }
    function paint(dx, dy) {
      const p = Math.min(1, Math.abs(dx) / (stage.clientWidth * 0.28)), t = top.querySelector('.tintc');
      top.style.transform = still.matches ? '' : `translate(${dx}px,${dy / 3}px) rotate(${dx / 22}deg)`;
      top.querySelector('.sdel').style.opacity = dx < 0 ? p : 0;
      top.querySelector('.skeep').style.opacity = dx > 0 ? p : 0;
      t.style.background = dx < 0 ? '#ff5c5c' : '#34d399';
      t.style.opacity = p * 0.25;
    }
    function springBack() {
      drag = null;
      stage.classList.add('back');
      paint(0, 0);
    }
    function act(dir) {
      if (busy) return;
      busy = touched = true;
      drag = null;
      stage.classList.add('back');
      paint(dir * stage.clientWidth * 1.4, 0);
      if (!still.matches) under.className = 'card';
      n[dir < 0 ? 0 : 1]++;
      demo.querySelectorAll('[data-n]').forEach(b => { b.textContent = n[b.dataset.n]; });
      setTimeout(() => {
        stage.classList.remove('back');
        top.remove();
        top = under;
        top.className = 'card';
        top.removeAttribute('aria-hidden');
        under = make();
        setUnder(under);
        busy = false;
      }, still.matches ? 350 : 220);
    }
    stage.textContent = '';
    top = make();
    top.className = 'card';
    under = make();
    setUnder(under);

    stage.addEventListener('pointerdown', e => {
      if (busy || drag || e.button > 0 || e.target !== top) return;
      touched = true;
      drag = { id: e.pointerId, x: e.clientX, y: e.clientY, t: e.timeStamp };
      stage.classList.remove('back');
      top.setPointerCapture(e.pointerId);
    });
    stage.addEventListener('pointermove', e => {
      if (drag && e.pointerId === drag.id) paint(e.clientX - drag.x, e.clientY - drag.y);
    });
    stage.addEventListener('pointerup', e => {
      if (!drag || e.pointerId !== drag.id) return;
      const dx = e.clientX - drag.x, flick = Math.abs(dx) > 40 && e.timeStamp - drag.t < 250;
      if (flick || Math.abs(dx) > stage.clientWidth * 0.28) act(dx < 0 ? -1 : 1);
      else springBack();
    });
    stage.addEventListener('pointercancel', springBack);
    demo.addEventListener('click', e => {
      const b = e.target.closest('button');
      if (b) act(+b.dataset.dir);
    });
    document.addEventListener('keydown', e => {
      if (e.key !== 'ArrowLeft' && e.key !== 'ArrowRight') return;
      if (e.altKey || e.ctrlKey || e.metaKey || (e.target !== document.body && !demo.contains(e.target))) return;
      if (demo.getBoundingClientRect().bottom < 0) return;
      e.preventDefault();
      act(e.key === 'ArrowLeft' ? -1 : 1);
    });
    setTimeout(() => {
      if (touched || still.matches || !top.animate) return;
      top.animate([{ transform: 'none' }, { transform: 'translateX(-28px) rotate(-3deg)' }, { transform: 'translateX(24px) rotate(2deg)' }, { transform: 'none' }],
        { duration: 1100, easing: 'ease-in-out' });
    }, 1800);
  }
})();
