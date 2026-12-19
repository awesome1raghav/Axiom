/* AXIOM — one controller. Scroll owns section composition; capability selection
   owns only the capabilities pose; pointer is a small final offset. */
import { frameAt, visibleFrame } from './continuity.js?v=2';
const root = document.documentElement;
root.classList.add('js');
const canvas = document.getElementById('scene');
const header = document.querySelector('.site-header');
const sections = [...document.querySelectorAll('main > .section')];
const slots = [...document.querySelectorAll('[data-slot]')];
const main = document.querySelector('main');
const navLinks = [...document.querySelectorAll('[data-nav]')];
const ticks = [...document.querySelectorAll('.index__tick')];
const ledger = [...document.querySelectorAll('.ledger__btn')];
const themeMeta = document.querySelector('meta[name="theme-color"]');
const mqReduced = matchMedia('(prefers-reduced-motion: reduce)');
const mqCompact = matchMedia('(max-width: 900px)');
const mqFine = matchMedia('(pointer: fine)');
let restoredScroll = null;
try {
  const type = performance.getEntriesByType('navigation')[0]?.type;
  const saved = JSON.parse(sessionStorage.getItem('axiom:scroll') || 'null');
  if ((type === 'reload' || type === 'back_forward') && saved?.url === location.pathname + location.search && Number.isFinite(saved.y)) {
    restoredScroll = saved;
    history.scrollRestoration = 'manual';
  }
} catch { /* Native restoration remains available when session storage is blocked. */ }
const initialSection = !restoredScroll && sections.find(section => `#${section.id}` === location.hash);
if (initialSection || restoredScroll) {
  root.style.scrollBehavior = 'auto';
  initialSection && initialSection.scrollIntoView({behavior: 'instant'});
}
window.addEventListener('pagehide', () => {
  try { sessionStorage.setItem('axiom:scroll', JSON.stringify({url: location.pathname + location.search, y: scrollY})); } catch {}
});
let reduced = mqReduced.matches, sculpture = null, capability = 0;
let centers = [], anchors = [], frameId = 0, previousTime = 0;
let frames = [], displayProgress = null, shelfBottom = 0;
const view = new Float64Array(4);
let lastDark = false, lastActive = -1, layoutDirty = true, connectionsDirty = true;

function requestTick() {
  if (!frameId && !document.hidden) frameId = requestAnimationFrame(tick);
}

function measure() {
  const compact=mqCompact.matches;
  const galleryHeight=Math.max(190,Math.min(300,innerHeight*.32));
  shelfBottom=compact&&root.classList.contains('has-3d')?76+galleryHeight+16:0;
  root.style.setProperty('--scene-shelf',`${shelfBottom}px`);
  centers=sections.map(section=>section.offsetTop+section.offsetHeight/2);
  anchors=[...document.querySelectorAll('.strata li')].map(li=>{
    const r=li.getBoundingClientRect();return {x:r.right+14,y:r.top+scrollY+r.height/2};
  });
  if(compact){
    const gallery=[20,76,innerWidth-20,76+galleryHeight];
    frames=sections.map(()=>gallery);
  } else {
    const pad=Math.max(24,(innerWidth-Math.min(1680,innerWidth))/2+Math.min(76,innerWidth*.044));
    const top=header.getBoundingClientRect().height+24;
    let heroRight=innerWidth*.48;
    document.querySelectorAll('#hero-title .mask__in').forEach(line=>{
      const range=document.createRange();range.selectNodeContents(line);
      heroRight=Math.max(heroRight,range.getBoundingClientRect().right+36);
    });
    frames=[
      [heroRight,top,innerWidth-pad,innerHeight-64],
      [innerWidth*.47,top,innerWidth-pad,innerHeight-68],
      [innerWidth*.49,top,innerWidth-pad,innerHeight-64],
      [innerWidth*.47,top,innerWidth-pad,innerHeight-100],
    ].map(rect=>visibleFrame(rect,innerWidth,innerHeight,top));
  }
  sculpture?.resize(compact);layoutDirty=false;connectionsDirty=true;
}

function scrollProgress() {
  const mid = scrollY + (innerHeight + shelfBottom) / 2;
  if (mid <= centers[0]) return 0;
  for (let i = 0; i < centers.length - 1; i++) {
    if (mid < centers[i + 1]) return i + (mid - centers[i]) / (centers[i + 1] - centers[i]);
  }
  return 3;
}

function tick(now) {
  frameId = 0;
  if (layoutDirty) measure();
  const t = scrollProgress();
  const dt = Math.min(.05, Math.max(.001, (now - (previousTime || now - 16)) / 1000));
  if (displayProgress == null || reduced) displayProgress = t;
  else displayProgress += (t - displayProgress) * (1 - Math.exp(-14 * dt));
  const travelling = Math.abs(displayProgress - t) > .0001;
  if (!travelling) displayProgress = t;
  const active = Math.round(t); // Navigation markers only, never scene placement.
  const dark = lastDark ? t > 2.42 : t > 2.55;
  if (dark !== lastDark) {
    root.classList.toggle('is-dark', dark);
    themeMeta?.setAttribute('content', dark ? '#0B0D10' : '#F2F0EB');
    sculpture?.setDark(dark); lastDark = dark;
  }
  if (active !== lastActive) {
    navLinks.forEach(a => +a.dataset.nav === active ? a.setAttribute('aria-current', 'true') : a.removeAttribute('aria-current'));
    ticks.forEach((a, i) => i === active ? a.setAttribute('aria-current', 'true') : a.removeAttribute('aria-current'));
    lastActive = active;
  }
  header.classList.toggle('is-scrolled', scrollY > 24);
  if (sculpture) {
    sculpture.setProgress(displayProgress);
    sculpture.setView(frameAt(displayProgress, frames, view));
    if (shelfBottom) root.style.setProperty('--scene-copy-clip', `${Math.max(0, scrollY + shelfBottom - main.offsetTop)}px`);
    if (connectionsDirty) {
      const alpha = !mqCompact.matches && active === 1 ? Math.max(0, 1 - Math.abs(t - 1) * 3) : 0;
      sculpture.setConnections(anchors.map(a => ({x: a.x, y: a.y - scrollY})), alpha);
      connectionsDirty = false;
    }
    if (sculpture.render(dt, now) || travelling) requestTick();
  }
  previousTime = now;
  finishNavigation();
}

function selectCapability(index, {pulse = true} = {}) {
  capability = index;
  ledger.forEach((button, i) => {
    const on = i === index;
    button.setAttribute('aria-expanded', String(on));
    button.closest('.ledger__item').classList.toggle('is-open', on);
    const body = document.getElementById(button.getAttribute('aria-controls'));
    body.setAttribute('aria-hidden', String(!on)); body.inert = !on;
  });
  const names = ['unify', 'reason', 'govern'];
  const picture = slots[2].querySelector('picture');
  picture.querySelector('source').srcset = `assets/img/continuum-${names[index]}-compact.webp`;
  picture.querySelector('img').src = `assets/img/continuum-${names[index]}-wide.webp`;
  sculpture?.setCapability(index);
  document.querySelector('.caps__fig').textContent = ['Fig. 03 — Convergence', 'Fig. 03 — Layered context', 'Fig. 03 — Bounded state'][index];
  if (pulse) sculpture?.pulse(index);
  requestTick();
}

ledger.forEach((button, i) => {
  button.addEventListener('click', () => selectCapability(i));
  button.addEventListener('keydown', event => {
    let next;
    if (event.key === 'ArrowDown' || event.key === 'ArrowRight') next = (i + 1) % 3;
    if (event.key === 'ArrowUp' || event.key === 'ArrowLeft') next = (i + 2) % 3;
    if (event.key === 'Home') next = 0;
    if (event.key === 'End') next = 2;
    if (next != null) { event.preventDefault(); selectCapability(next); ledger[next].focus({preventScroll: true}); }
  });
  const pulse = () => { sculpture?.pulse(i); requestTick(); };
  const release = () => { sculpture?.release(i); requestTick(); };
  button.addEventListener('pointerenter', e => { if (e.pointerType === 'mouse') pulse(); });
  button.addEventListener('focus', pulse);
  button.addEventListener('pointerleave', release); button.addEventListener('blur', release);
});

// Navigation focus follows scroll completion and is cancelled by new input.
let pendingFocus = null;
function finishNavigation() {
  if (!pendingFocus) return;
  const {element, section} = pendingFocus;
  const padding = parseFloat(getComputedStyle(root).scrollPaddingTop) || 0;
  const targetY = Math.max(0, Math.min(document.documentElement.scrollHeight - innerHeight, section.offsetTop - padding));
  if (Math.abs(scrollY - targetY) < 4) {
    pendingFocus = null; element.focus({preventScroll: true});
  }
}
function focusAfterNavigation(element, section) {
  pendingFocus = {element, section};
  if (reduced) requestAnimationFrame(finishNavigation);
}
document.addEventListener('scrollend', finishNavigation);
main.addEventListener('focusin', event => {
  if (!shelfBottom) return;
  const r = event.target.getBoundingClientRect();
  if (r.top < shelfBottom + 8) scrollBy({top: r.top - shelfBottom - 16, behavior: 'instant'});
});
for (const event of ['wheel', 'touchstart', 'pointerdown', 'keydown']) {
  window.addEventListener(event, () => { pendingFocus = null; }, {passive: true});
}

document.querySelectorAll('.thread').forEach(link => {
  const k = +link.dataset.thread;
  let last = -Infinity;
  const fire = () => {
    if (performance.now() - last < 450) return;
    last = performance.now(); sculpture?.pulse(k); requestTick();
  };
  const release = () => { sculpture?.release(k); requestTick(); };
  link.addEventListener('pointerenter', e => { if (e.pointerType === 'mouse') fire(); });
  link.addEventListener('pointerdown', fire); link.addEventListener('focus', fire);
  link.addEventListener('pointerleave', release); link.addEventListener('blur', release);
  link.addEventListener('click', () => {
    release();
    if (link.dataset.openCap == null) return;
    const index = +link.dataset.openCap;
    selectCapability(index, {pulse: false});
    focusAfterNavigation(ledger[index], sections[2]);
  });
});

/* Magnetic highlight. Pointer position only drives a gradient centre, so no
   control ever moves out from under the cursor. Mouse and fine pointers only. */
if (mqFine.matches) {
  const magnetic = [...document.querySelectorAll('.btn, .thread')];
  const track = event => {
    if (reduced || event.pointerType !== 'mouse') return;
    const r = event.currentTarget.getBoundingClientRect();
    event.currentTarget.style.setProperty('--mx', `${event.clientX - r.left}px`);
    event.currentTarget.style.setProperty('--my', `${event.clientY - r.top}px`);
  };
  const reset = event => {
    event.currentTarget.style.removeProperty('--mx');
    event.currentTarget.style.removeProperty('--my');
  };
  magnetic.forEach(el => {
    el.addEventListener('pointermove', track, {passive: true});
    el.addEventListener('pointerleave', reset, {passive: true});
    el.addEventListener('blur', reset);
  });
}

const form = document.getElementById('access-form');
const input = document.getElementById('email');
const note = document.getElementById('access-note');
const submit=form.querySelector('button');
const buttonLabel=document.createElement('span');buttonLabel.textContent='Request access';
submit.replaceChild(buttonLabel,submit.firstChild);
let inboxReady=false,submitting=false;
const defaultNote='Development inbox · saved on this device. No email is sent.';
const validEmail=value=>/^[^\s@<>]+@[^\s@<>]+\.[^\s@<>]{2,}$/.test(value.trim())&&value.trim().length<=254;
async function checkInbox(){
  try{
    const response=await fetch('/api/access/status',{headers:{Accept:'application/json'}});
    const status=await response.json();
    inboxReady=response.ok&&status.ready===true&&status.mode==='development';
  }catch{inboxReady=false;}
  submit.disabled=!inboxReady;
  note.textContent=inboxReady?defaultNote:'Requests need a configured access endpoint. Run the development server to save requests locally.';
}
input.addEventListener('input',()=>{
  input.removeAttribute('aria-invalid');form.classList.remove('is-checked');
  note.textContent=inboxReady?defaultNote:'An access endpoint needs to be configured.';
});
form.addEventListener('submit',async event=>{
  event.preventDefault();if(submitting||!inboxReady)return;
  if(!validEmail(input.value)||!input.validity.valid){
    input.setAttribute('aria-invalid','true');note.textContent=input.value.trim()?'Enter a complete email address.':'A work email is required.';input.focus();return;
  }
  submitting=true;submit.disabled=true;form.setAttribute('aria-busy','true');buttonLabel.textContent='Saving…';note.textContent='Saving to the local development inbox…';
  try{
    const response=await fetch('/api/access',{method:'POST',headers:{'Content-Type':'application/json',Accept:'application/json'},body:JSON.stringify({email:input.value.trim()})});
    const result=await response.json();
    if(!response.ok||!result.ok||result.mode!=='development')throw new Error(result.error||'The request could not be saved. Please retry.');
    if(result.saved!==true&&result.duplicate!==true)throw new Error('The inbox did not confirm the request. Please retry.');
    form.classList.add('is-checked');
    note.textContent=result.duplicate?'This address is already in the local development inbox. No email was sent.':'Saved to the local development inbox. No email was sent.';
    note.setAttribute('tabindex','-1');note.focus({preventScroll:true});
  }catch(error){note.textContent=error.message==='Failed to fetch'?'The local inbox is unavailable. Please retry.':error.message;}
  finally{submitting=false;form.removeAttribute('aria-busy');submit.disabled=false;buttonLabel.textContent='Request access';}
});
checkInbox();
document.querySelectorAll('[data-focus-email]').forEach(link => link.addEventListener('click', () => focusAfterNavigation(input, sections[3])));

// Copy remains fully readable at every scroll position; only the hero has
// a one-time entrance. No observer is allowed to leave chapter text faint.
const reveals=document.querySelectorAll('.reveal');
reveals.forEach(el=>el.classList.add('is-in'));

window.addEventListener('scroll', () => { connectionsDirty = true; requestTick(); }, {passive: true});
window.addEventListener('resize', () => { layoutDirty = true; requestTick(); });
window.addEventListener('load', () => { layoutDirty = true; requestTick(); });
document.fonts?.ready.then(() => { layoutDirty = true; requestTick(); });
if ('ResizeObserver' in window) new ResizeObserver(() => { layoutDirty = true; requestTick(); }).observe(document.querySelector('main'));
window.addEventListener('pointermove', event => {
  if (!mqFine.matches || reduced || lastActive === 3 || event.pointerType !== 'mouse') return;
  sculpture?.setPointer(event.clientX / innerWidth * 2 - 1, event.clientY / innerHeight * 2 - 1); requestTick();
}, {passive: true});
document.addEventListener('pointerleave', () => { sculpture?.setPointer(0, 0); requestTick(); });
document.addEventListener('visibilitychange', () => {
  sculpture?.setVisible(!document.hidden);
  if (document.hidden) { cancelAnimationFrame(frameId); frameId = 0; }
  else { previousTime = 0; requestTick(); }
});
mqReduced.addEventListener('change', event => {
  reduced = event.matches; sculpture?.setReduced(reduced);
  if (reduced) reveals.forEach(el => el.classList.add('is-in'));
  requestTick();
});

async function start3D() {
  try {
    const probe = document.createElement('canvas');
    const gl = probe.getContext('webgl2');
    if (!gl) {
      if (restoredScroll) scrollTo({top: restoredScroll.y, behavior: 'instant'});
      root.style.removeProperty('scroll-behavior'); return;
    }
    gl.getExtension('WEBGL_lose_context')?.loseContext();
    const {mountSculpture} = await import('./sculpture.js?v=40');
    // Let native history restoration and font layout settle while the stills
    // remain visible. The first live frame must use the restored position.
    await Promise.all([
      document.fonts?.ready,
      document.readyState === 'complete' ? Promise.resolve() : new Promise(resolve => window.addEventListener('load', resolve, {once: true})),
    ]);
    // Two frames let font layout settle, but a page loaded in a background tab
    // gets no frames at all: never wait on the compositor indefinitely.
    await new Promise(resolve => {
      const done = () => { clearTimeout(timer); resolve(); };
      const timer = setTimeout(resolve, 400);
      requestAnimationFrame(() => requestAnimationFrame(done));
    });
    sculpture = mountSculpture(canvas, {compact: mqCompact.matches, reduced, capture: /[?&]capture/.test(location.search)});
    // Enable responsive space before measuring and initializing the current pose.
    // This synchronous setup completes before the canvas's first visible paint.
    root.classList.add('has-3d');
    measure();
    if (initialSection) initialSection.scrollIntoView({behavior: 'instant'});
    else if (restoredScroll) scrollTo({top: restoredScroll.y, behavior: 'instant'});
    measure();
    displayProgress = scrollProgress();
    lastDark = scrollProgress() > 2.55;
    root.classList.toggle('is-dark', lastDark);
    themeMeta?.setAttribute('content', lastDark ? '#0B0D10' : '#F2F0EB');
    sculpture.setCapability(capability); sculpture.setDark(lastDark); sculpture.jump(scrollProgress());
    root.style.removeProperty('scroll-behavior');
    cancelAnimationFrame(frameId); frameId = 0;
    tick(performance.now());
    root.classList.add('has-3d');
    if (scrollProgress() < .25) sculpture.intro(performance.now());
    if (/[?&]capture/.test(location.search)) window.__axiom = sculpture;
    requestTick();
    canvas.addEventListener('webglcontextlost', event => {
      event.preventDefault(); root.classList.remove('has-3d');
      sculpture?.setVisible(false); document.querySelector('.connections').style.opacity = '0';
    });
    canvas.addEventListener('webglcontextrestored', () => {
      sculpture?.setVisible(true); sculpture?.resize(mqCompact.matches);
      document.querySelector('.connections').style.opacity = '';
      root.classList.add('has-3d'); requestTick();
    });
    window.addEventListener('pagehide', event => { if (!event.persisted) sculpture?.dispose(); });
  } catch (error) {
    sculpture?.dispose(); sculpture = null;
    root.classList.remove('has-3d');
    if (restoredScroll) scrollTo({top: restoredScroll.y, behavior: 'instant'});
    root.style.removeProperty('scroll-behavior');
    console.warn('Continuum is using its still images.', error);
  }
}

selectCapability(0, {pulse: false});
requestTick();
start3D();
