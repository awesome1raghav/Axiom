/* ==========================================================================
   AXIOM — page choreography
   ========================================================================== */

const root = document.documentElement;
const stage = document.querySelector('.stage');
const canvas = document.getElementById('scene');
const header = document.querySelector('.site-header');
const sections = [...document.querySelectorAll('main > .section')];
const navLinks = [...document.querySelectorAll('[data-nav]')];
const ticks = [...document.querySelectorAll('.index__tick')];
const themeMeta = document.querySelector('meta[name="theme-color"]');

const mqReduced = window.matchMedia('(prefers-reduced-motion: reduce)');
const mqCompact = window.matchMedia('(max-width: 900px)');
const mqFine = window.matchMedia('(pointer: fine)');

let reduced = mqReduced.matches;
let sculpture = null;


/* ---------------------------------------------------------------- progress */

let centers = [];
function measure() {
  centers = sections.map((s) => s.offsetTop + s.offsetHeight / 2);
}

/* Beyond the first and last section centres the camera has nowhere to go,
   so the rendered image travels with the page by exactly the remaining scroll. */
function scrollResidual() {
  const mid = window.scrollY + window.innerHeight / 2;
  const n = centers.length;
  if (mid < centers[0]) return mid - centers[0];
  if (mid > centers[n - 1]) return mid - centers[n - 1];
  return 0;
}

/* Wide: the camera travels between sections. Compact: the form sits in each
   section's slot and scrolls with it, sinking into the surface at the hand-over. */
function placeOnPage(t) {
  const compact = mqCompact.matches;
  sculpture.setAttach(compact);
  if (!compact) { sculpture.setPresence(1); sculpture.setShift(scrollResidual()); return; }
  const n = centers.length;
  const near = Math.max(0, Math.min(n - 1, Math.round(t)));
  const mid = window.scrollY + window.innerHeight / 2;
  sculpture.setShift(mid - centers[near]);
  const f = Math.abs((t - Math.floor(t)) - 0.5);
  const x = t <= 0 || t >= n - 1 ? 1 : Math.min(1, f / 0.16);
  sculpture.setPresence(x * x * (3 - 2 * x));
}

function scrollProgress() {
  const mid = window.scrollY + window.innerHeight / 2;
  const n = centers.length;
  if (mid <= centers[0]) return 0;
  if (mid >= centers[n - 1]) return n - 1;
  for (let i = 0; i < n - 1; i++) {
    if (mid < centers[i + 1]) return i + (mid - centers[i]) / (centers[i + 1] - centers[i]);
  }
  return n - 1;
}

/* --------------------------------------------------------------- page loop */

let lastActive = -1;
let lastDark = null;

function tick(now) {
  const target = scrollProgress();

  // the room darkens for the invitation — a decisive state change, never a parkable half-tone
  const dark = lastDark ? target > 2.42 : target > 2.55;
  if (dark !== lastDark) {
    root.classList.toggle('is-dark', dark);
    themeMeta && themeMeta.setAttribute('content', dark ? '#0B0B0B' : '#F2F0EB');
    sculpture && sculpture.setDark(dark);
    lastDark = dark;
  }

  const active = Math.round(target);
  if (active !== lastActive) {
    navLinks.forEach((a) => +a.dataset.nav === active ? a.setAttribute('aria-current', 'true') : a.removeAttribute('aria-current'));
    ticks.forEach((a, i) => i === active ? a.setAttribute('aria-current', 'true') : a.removeAttribute('aria-current'));
    lastActive = active;
  }

  header.classList.toggle('is-scrolled', window.scrollY > 24);

  if (sculpture) {
    sculpture.setProgress(target);
    placeOnPage(target);
    sculpture.setResolve(reduced ? 1 : resolveFor(target));
  }
  requestAnimationFrame(tick);
}

/* ----------------------------------------------------------------- reveals */

function setupReveals() {
  const items = document.querySelectorAll('.reveal');
  if (reduced || !('IntersectionObserver' in window)) {
    items.forEach((el) => el.classList.add('is-in'));
    return;
  }
  const io = new IntersectionObserver((entries) => {
    entries.forEach((e) => {
      if (e.isIntersecting) {
        e.target.classList.add('is-in');
        io.unobserve(e.target);
      }
    });
  }, { rootMargin: '0px 0px -8% 0px', threshold: 0.12 });
  items.forEach((el) => io.observe(el));
}

/* ------------------------------------------------------------ capabilities */

const ledgerButtons = [...document.querySelectorAll('.ledger__btn')];

function openCapability(i, open = true) {
  ledgerButtons.forEach((b) => {
    const on = open && +b.dataset.cap === i;
    b.setAttribute('aria-expanded', String(on));
    b.closest('.ledger__item').classList.toggle('is-open', on);
  });
}

function setupLedger() {
  ledgerButtons.forEach((btn) => {
    const i = +btn.dataset.cap;
    btn.addEventListener('click', () => {
      const open = btn.getAttribute('aria-expanded') !== 'true';
      openCapability(i, open);
      if (open) sculpture && sculpture.pulse(i);
    });
    btn.addEventListener('pointerenter', (e) => { if (e.pointerType === 'mouse') sculpture && sculpture.pulse(i); });
    btn.addEventListener('focus', () => sculpture && sculpture.pulse(i));
  });
}

/* ----------------------------------------------- Connect · Reason · Control */

function setupThreads() {
  document.querySelectorAll('.thread').forEach((a) => {
    const k = +a.dataset.thread;
    const centre = () => { const r = a.getBoundingClientRect(); return r.left + r.width / 2; };
    let last = 0;
    const fire = () => {
      const now = performance.now();
      if (now - last < 450) return;          // rapid re-entry keeps the pulse already travelling
      last = now;
      sculpture && sculpture.pulse(k, centre());
    };
    const release = () => sculpture && sculpture.release(k);
    a.addEventListener('pointerenter', (e) => { if (e.pointerType === 'mouse') fire(); });
    a.addEventListener('pointerdown', fire);
    a.addEventListener('focus', fire);
    a.addEventListener('pointerleave', release);
    a.addEventListener('blur', release);
    a.addEventListener('click', () => {
      release();
      const cap = a.dataset.openCap;
      if (cap == null) return;
      openCapability(+cap);
      const target = ledgerButtons[+cap];
      // hand keyboard focus to the opened capability once the page arrives
      setTimeout(() => target && target.focus({ preventScroll: true }), reduced ? 0 : 750);
    });
  });
}

/* -------------------------------------------------------------------- form */

function setupForm() {
  const form = document.getElementById('access-form');
  const input = document.getElementById('email');
  const note = document.getElementById('access-note');
  const valid = (v) => /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v.trim());

  input.addEventListener('input', () => {
    if (input.getAttribute('aria-invalid') === 'true' && valid(input.value)) {
      input.removeAttribute('aria-invalid');
      note.textContent = '';
    }
  });

  form.addEventListener('submit', (e) => {
    e.preventDefault();
    if (!valid(input.value)) {
      input.setAttribute('aria-invalid', 'true');
      input.setAttribute('aria-describedby', 'access-note');
      note.textContent = input.value.trim() ? 'That address looks incomplete.' : 'An email address is required.';
      input.focus();
      return;
    }
    form.classList.add('is-sent');
    note.textContent = 'Received. An engineer will reply.';
    note.setAttribute('tabindex', '-1');
    note.focus({ preventScroll: true });
  });

  // "Request access" / "Contact" land the cursor in the field
  document.querySelectorAll('[data-focus-email]').forEach((a) => {
    a.addEventListener('click', () => {
      const delay = reduced ? 0 : 700;
      setTimeout(() => { if (!form.classList.contains('is-sent')) input.focus({ preventScroll: true }); }, delay);
    });
  });
}

/* ----------------------------------------------------------------- pointer */

function setupPointer() {
  let raf = 0, nx = 0, ny = 0;
  window.addEventListener('pointermove', (e) => {
    if (!mqFine.matches || e.pointerType !== 'mouse') return;
    nx = (e.clientX / window.innerWidth) * 2 - 1;
    ny = (e.clientY / window.innerHeight) * 2 - 1;
    if (!raf) raf = requestAnimationFrame(() => { raf = 0; sculpture && sculpture.setPointer(nx, ny); });
  }, { passive: true });
  document.addEventListener('pointerleave', () => sculpture && sculpture.setPointer(0, 0));
}

/* --------------------------------------------------------------------- 3D */

const slots = [...document.querySelectorAll('[data-slot]')];
const heroLines = [...document.querySelectorAll('#hero-title .mask__in')];
const POSE = {
  wide:    [{ pitch: -9, yaw: -17, ax: .5, ay: .56 }, { pitch: -7, yaw: 15, ax: .5, ay: .5 }, { pitch: -16, yaw: -7, ax: .5, ay: .5 }, { pitch: -4, yaw: 3, ax: .66, ay: .5 }],
  compact: [{ pitch: -10, yaw: -12, ax: .56, ay: .5 }, { pitch: -8, yaw: 12, ax: .5, ay: .55 }, { pitch: -15, yaw: -8, ax: .5, ay: .55 }, { pitch: -5, yaw: 4, ax: .5, ay: .5 }],
};

/* Each section reserves a slot in its own layout; the camera is solved so the
   ribbon sits inside that slot at the moment the section is centred. */
function layoutFrames() {
  const H = window.innerHeight;
  const compact = mqCompact.matches;
  const poses = compact ? POSE.compact : POSE.wide;
  const top = header.getBoundingClientRect().height + 14;
  return slots.map((el, i) => {
    const sec = sections[i];
    const r = el.getBoundingClientRect();
    const secTop = sec.getBoundingClientRect().top;
    const shift = (sec.offsetHeight - H) / 2;   // section centred ⇒ its top sits at −shift
    let y0 = r.top - secTop - shift, y1 = r.bottom - secTop - shift;
    let x0 = r.left, x1 = r.right;
    if (i === 0 && !compact) {
      // a fixed gutter between the lettering and the metal, whatever the type wraps to
      const gap = Math.max(36, window.innerWidth * 0.035);
      heroLines.forEach((line) => {
        const range = document.createRange();
        range.selectNodeContents(line);
        x0 = Math.max(x0, range.getBoundingClientRect().right + gap);
      });
      x1 -= Math.max(0, window.innerWidth * 0.01);
    }
    if (compact) y1 -= Math.min(36, (y1 - y0) * 0.1);   // the floor folds run forward, below the raised form
    if (i > 0) y0 = Math.max(y0, top);
    y1 = Math.min(y1, H - 12);
    return { rect: [x0, y0, Math.max(x1, x0 + 40), Math.max(y1, y0 + 40)], ...poses[i] };
  });
}

function webglAvailable() {
  try {
    const c = document.createElement('canvas');
    return !!(window.WebGL2RenderingContext && c.getContext('webgl2'));
  } catch { return false; }
}

const resolveFor = (t) => { const x = Math.min(1, Math.max(0, t / 1.05)); return x * x * (3 - 2 * x); };

async function start3D() {
  if (!webglAvailable()) return;
  try {
    const { mountSculpture } = await import('./sculpture.js?v=16');
    sculpture = mountSculpture(canvas, { compact: mqCompact.matches, reduced, capture: /[?&]capture/.test(location.search) });
    sculpture.setLayout(layoutFrames());
    const t = scrollProgress();
    sculpture.jump(t, reduced ? 1 : resolveFor(t));
    placeOnPage(t);
    sculpture.setDark(!!lastDark);
    if (/[?&]capture/.test(location.search)) window.__axiom = sculpture;   // used to re-render the fallback stills
    requestAnimationFrame(() => requestAnimationFrame(() => {
      root.classList.add('has-3d');
      if (t < 0.5) sculpture.intro();
    }));

    let rz = 0;
    const relayout = () => {
      cancelAnimationFrame(rz);
      rz = requestAnimationFrame(() => { measure(); sculpture.resize(); sculpture.setLayout(layoutFrames()); });
    };
    window.addEventListener('resize', relayout);
    if ('ResizeObserver' in window) new ResizeObserver(relayout).observe(document.querySelector('main'));
    if (document.fonts && document.fonts.ready) document.fonts.ready.then(relayout);
    document.addEventListener('visibilitychange', () => sculpture.setVisible(!document.hidden));
    canvas.addEventListener('webglcontextlost', (e) => {
      e.preventDefault();
      root.classList.remove('has-3d');
    });
  } catch (err) {
    // The rendered still remains in place.
    console.warn('Continuum fell back to its still.', err);
    root.classList.remove('has-3d');
  }
}

/* -------------------------------------------------------------------- boot */

measure();
setupReveals();
setupLedger();
setupThreads();
setupForm();
setupPointer();
requestAnimationFrame(tick);

window.addEventListener('resize', measure);
window.addEventListener('load', measure);
if (document.fonts && document.fonts.ready) document.fonts.ready.then(measure);
if ('ResizeObserver' in window) new ResizeObserver(measure).observe(document.querySelector('main'));

mqReduced.addEventListener('change', (e) => {
  reduced = e.matches;
  sculpture && sculpture.setReduced(reduced);
  if (reduced) document.querySelectorAll('.reveal').forEach((el) => el.classList.add('is-in'));
});

start3D();
