/* AXIOM — Flutter interoperability adapter.

   The Three.js renderer is unchanged. This file owns the DOM the renderer
   expects (the canvas and the projected connector overlay), keeps exactly one
   scene for the lifetime of the page, and exposes a small
   flat function surface for Dart. Flutter owns all application state; nothing
   here reads scroll position, layout or input. */

const POSE_NAMES = ['composed', 'open', 'unify', 'reason', 'govern', 'resolved'];

const state = {
  stage: null,          // the single stage element, moved between hosts
  canvas: null,
  sculpture: null,      // the mounted renderer, or null when unavailable
  starting: null,       // in-flight init promise
  failed: false,
  compact: false,
};

function buildStage() {
  if (state.stage) return state.stage;
  const stage = document.createElement('div');
  stage.className = 'ax-stage';

  const canvas = document.createElement('canvas');
  canvas.className = 'stage__canvas';
  canvas.id = 'scene';

  const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
  svg.setAttribute('class', 'connections');
  svg.setAttribute('width', '100%');
  svg.setAttribute('height', '100%');
  svg.setAttribute('aria-hidden', 'true');
  for (let k = 0; k < 3; k++) {
    const path = document.createElementNS(svg.namespaceURI, 'path');
    path.setAttribute('class', 'connections__path');
    svg.appendChild(path);
  }
  for (let k = 0; k < 3; k++) {
    const dot = document.createElementNS(svg.namespaceURI, 'circle');
    dot.setAttribute('class', 'connections__dot');
    dot.setAttribute('r', '3');
    svg.appendChild(dot);
  }
  for (let k = 0; k < 3; k++) {
    const label = document.createElementNS(svg.namespaceURI, 'text');
    label.setAttribute('class', 'connections__label');
    label.textContent = `0${k + 1}`;
    svg.appendChild(label);
  }

  stage.append(canvas, svg);
  state.stage = stage;
  state.canvas = canvas;
  return stage;
}

/* Re-parenting keeps the WebGL context: a Flutter view rebuild must never
   drop the scene. */
function attach(host) {
  const stage = buildStage();
  if (stage.parentElement !== host) host.appendChild(stage);
}

function hasWebGL2() {
  try {
    const probe = document.createElement('canvas');
    const gl = probe.getContext('webgl2');
    if (!gl) return false;
    gl.getExtension('WEBGL_lose_context')?.loseContext();
    return true;
  } catch { return false; }
}

async function init(compact, reduced) {
  if (state.sculpture || state.failed) return !!state.sculpture;
  if (state.starting) return state.starting;
  state.compact = !!compact;
  state.starting = (async () => {
    try {
      buildStage();
      // ?nogl=1 forces the no-WebGL path, so the still fallback can be
      // exercised in a browser that does have WebGL.
      const forced = new URLSearchParams(location.search).has('nogl');
      if (forced || !hasWebGL2()) throw new Error('WebGL 2 is unavailable.');
      const {mountSculpture} = await import('./sculpture.js');
      if (document.fonts) await document.fonts.ready;
      state.sculpture = mountSculpture(state.canvas, {
        compact: !!compact,
        reduced: !!reduced,
        capture: /[?&]capture/.test(location.search),
      });
      state.stage.classList.add('is-live');
      if (/[?&]capture/.test(location.search)) window.__axiom = state.sculpture;
      state.canvas.addEventListener('webglcontextlost', event => {
        event.preventDefault();
        state.stage.classList.remove('is-live');
        state.sculpture?.setVisible(false);
      });
      state.canvas.addEventListener('webglcontextrestored', () => {
        state.sculpture?.setVisible(true);
        state.sculpture?.resize(state.compact);
        state.stage.classList.add('is-live');
      });
      return true;
    } catch (error) {
      state.failed = true;
      console.warn('Continuum is using its still images.', error);
      return false;
    } finally {
      state.starting = null;
    }
  })();
  return state.starting;
}

const call = (name, ...args) => { state.sculpture?.[name](...args); };

const api = {
  attach,
  init,
  ready: () => !!state.sculpture,
  failed: () => state.failed,

  setProgress: t => call('setProgress', t),
  setCapability: k => call('setCapability', k),
  setView: (l, t, r, b) => call('setView', [l, t, r, b]),
  setPointer: (x, y) => call('setPointer', x, y),
  setReduced: on => call('setReduced', on),
  setVisible: on => call('setVisible', on),
  jump: t => call('jump', t),
  intro: () => call('intro', performance.now()),
  pulse: k => call('pulse', k),
  release: k => call('release', k),

  setDark(on) {
    document.documentElement.classList.toggle('ax-dark', !!on);
    call('setDark', !!on);
  },

  resize(compact) {
    state.compact = !!compact;
    call('resize', state.compact);
  },

  /* Anchors arrive as viewport coordinates from Flutter's own layout. */
  setConnections(xs, ys, opacity) {
    for (let i = 0; i < xs.length; i++) {
      if (!Number.isFinite(xs[i]) || !Number.isFinite(ys[i])) return;
    }
    if (!state.sculpture) return;
    const anchors = [];
    for (let k = 0; k < xs.length; k++) anchors.push({x: xs[k], y: ys[k]});
    state.sculpture.setConnections(anchors, opacity);
  },

  /* Returns true while the scene still has motion to resolve. */
  renderFrame(dt) {
    if (!state.sculpture) return false;
    return !!state.sculpture.render(dt, performance.now());
  },

  inspect() {
    if (!state.sculpture) return JSON.stringify({ready: false, failed: state.failed});
    const info = state.sculpture.inspect();
    return JSON.stringify({ready: true, poses: POSE_NAMES, ...info});
  },

  dispose() {
    state.sculpture?.dispose();
    state.sculpture = null;
    state.stage?.classList.remove('is-live');
  },
};

window.axiomSculpture = api;
export default api;
