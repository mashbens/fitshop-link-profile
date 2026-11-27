(() => {
  document.getElementById('y').textContent = new Date().getFullYear();

  const open = (d) => { d.showModal(); document.body.classList.add('lock'); };
  const close = (d) => {
    d.classList.add('closing');
    d.addEventListener('animationend', () => {
      d.classList.remove('closing'); d.close(); document.body.classList.remove('lock');
    }, { once: true });
  };

  document.querySelectorAll('[data-open]').forEach((b) => {
    const d = document.getElementById(b.dataset.open);
    b.addEventListener('click', () => open(d));
    d.querySelectorAll('[data-close]').forEach((x) => x.addEventListener('click', () => close(d)));
    d.addEventListener('click', (e) => { if (e.target === d) close(d); });       // klik backdrop
    d.addEventListener('cancel', (e) => { e.preventDefault(); close(d); });       // tombol Esc
  });

  // Efek cahaya mengikuti kursor di kartu (desktop)
  document.querySelectorAll('.card').forEach((c) => {
    c.addEventListener('pointermove', (e) => {
      const r = c.getBoundingClientRect();
      c.style.setProperty('--mx', `${e.clientX - r.left}px`);
      c.style.setProperty('--my', `${e.clientY - r.top}px`);
    });
  });
})();
