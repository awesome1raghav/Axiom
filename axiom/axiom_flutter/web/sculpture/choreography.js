/* AXIOM CONTINUUM — the score.

   Each component is a machined blade described by a parameter vector, not a
   baked mesh. A blade sweeps a chamfered plate along an analytic space curve:
   a wrap angle around the work axis, a radius that swells and returns, a rise,
   a width that tapers to sculpted ends, and a twist that turns the broad face
   into and out of the light.

   Because every pose is the same 24 numbers, any two poses interpolate
   continuously — the object deforms, it never cuts. */

const D = Math.PI / 180;

/* parameter indices — kept in step with the GLSL in sculpture.js */
export const P = {
  TH0: 0, TH1: 1, R0: 2, R1: 3, R2: 4, Y0: 5, Y1: 6, BOW: 7,
  W0: 8, W1: 9, W2: 10, TW0: 11, TWM: 12, TW1: 13, THICK: 14,
  OX: 15, OY: 16, OZ: 17, RX: 18, RY: 19, RZ: 20,
  CAP0: 21, CAP1: 22, LEN: 23,
};
export const PARAMS = 24;

export const FLOOR = -2.55;
const ROOT = -3.05;           // grounded blades start below the floor plane

const blade = (o) => Float32Array.from([
  (o.th0 || 0) * D, (o.th1 || 0) * D,
  o.r0, o.r1, o.r2,
  o.y0, o.y1, o.bow || 0,
  o.w0, o.w1, o.w2,
  (o.tw0 || 0) * D, (o.twM || 0) * D, (o.tw1 || 0) * D,
  o.thick == null ? 0.055 : o.thick,
  o.ox || 0, o.oy || 0, o.oz || 0,
  (o.rx || 0) * D, (o.ry || 0) * D, (o.rz || 0) * D,
  0, 0, 0,
]);

/* A planar bracket: no wrap, so the blade bows in its own plane. ry turns that
   plane to face the room; rz spins it within the plane. */
const bracket = (o) => blade({ ...o, th0: o.th0 || 0, th1: o.th1 || 0, ry: 90 + (o.ry || 0) });

export const POSE_NAMES = ['composed', 'open', 'unify', 'reason', 'govern', 'resolved'];

export const POSES = {
  /* 01 UNITY - three leaves wrap a shared void. Generous, asymmetric, rooted. */
  composed: [
    blade({ th0: -62, th1: 112, r0: .64, r1: 1.98, r2: .82, y0: ROOT, y1: 2.12, bow: .30, w0: .31, w1: .45, w2: .29, tw0: 22, twM: -8, tw1: -34, thick: .058 }),
    blade({ th0: 60, th1: 240, r0: .56, r1: 1.74, r2: .66, y0: ROOT, y1: 2.62, bow: .34, w0: .27, w1: .39, w2: .26, tw0: -28, twM: 6, tw1: 28, thick: .054 }),
    blade({ th0: 186, th1: 352, r0: .68, r1: 2.12, r2: .76, y0: ROOT, y1: 1.88, bow: .22, w0: .34, w1: .48, w2: .32, tw0: 32, twM: 0, tw1: -20, thick: .061 }),
  ],

  /* 02 REVELATION - the same three blades, drawn apart and turned to be read.
     Record, Motion, Decision, left to right. */
  open: [
    blade({ th0: -34, th1: 96, r0: .60, r1: 1.60, r2: .74, y0: ROOT, y1: 1.98, bow: .20, w0: .32, w1: .46, w2: .30, tw0: 14, twM: -6, tw1: -28, thick: .058, ox: -3.15, ry: 26 }),
    blade({ th0: 74, th1: 212, r0: .54, r1: 1.52, r2: .64, y0: ROOT, y1: 2.34, bow: .24, w0: .28, w1: .40, w2: .27, tw0: -20, twM: 4, tw1: 22, thick: .054, ox: .05, ry: -2 }),
    blade({ th0: 196, th1: 332, r0: .64, r1: 1.66, r2: .72, y0: ROOT, y1: 1.82, bow: .18, w0: .35, w1: .49, w2: .33, tw0: 26, twM: 0, tw1: -16, thick: .061, ox: 3.2, ry: -28 }),
  ],

  /* 03a UNIFY - three identical members sweep in from the rim and converge on
     one axis. Exact three-fold order: coordinated convergence. */
  unify: [
    blade({ th0: 6, th1: 154, r0: 2.34, r1: 1.60, r2: .58, y0: ROOT, y1: 2.26, bow: .22, w0: .27, w1: .42, w2: .27, tw0: -26, twM: 0, tw1: 34, thick: .057 }),
    blade({ th0: 126, th1: 274, r0: 2.34, r1: 1.60, r2: .58, y0: ROOT, y1: 2.42, bow: .22, w0: .27, w1: .42, w2: .27, tw0: -26, twM: 0, tw1: 34, thick: .057, oy: .10 }),
    blade({ th0: 246, th1: 394, r0: 2.34, r1: 1.60, r2: .58, y0: ROOT, y1: 2.58, bow: .22, w0: .27, w1: .42, w2: .27, tw0: -26, twM: 0, tw1: 34, thick: .057, oy: .20 }),
  ],

  /* 03b REASON - three brackets on three depth lanes at irregular angles,
     woven in the eye but never touching in space. Layered context. */
  reason: [
    bracket({ th1: -18, r0: .56, r1: 2.26, r2: .56, y0: -1.96, y1: 1.96, w0: .30, w1: .50, w2: .26, tw0: 92, twM: 74, tw1: 26, thick: .057, rz: 28, rx: -11, ox: -.42, oy: .14, oz: -1.58 }),
    bracket({ th1: 14, r0: .54, r1: 1.96, r2: .54, y0: -1.72, y1: 1.72, w0: .28, w1: .46, w2: .24, tw0: 86, twM: 112, tw1: 158, thick: .054, rz: 118, rx: 9, ox: .34, oy: -.06, oz: .02 }),
    bracket({ th1: -12, r0: .58, r1: 2.44, r2: .58, y0: -2.10, y1: 2.10, w0: .32, w1: .53, w2: .28, tw0: 94, twM: 68, tw1: 18, thick: .060, rz: 232, rx: -4, ox: .10, oy: -.16, oz: 1.58 }),
  ],

  /* 03c GOVERN - identical members, upright, on an exact 120 degree division.
     Nothing varies: a bounded structure. */
  govern: [
    bracket({ r0: .50, r1: 2.08, r2: .50, y0: -1.92, y1: 1.92, w0: .34, w1: .40, w2: .34, tw0: 90, twM: 90, tw1: 90, thick: .060, rz: 0, oz: -.29 }),
    bracket({ r0: .50, r1: 2.08, r2: .50, y0: -1.92, y1: 1.92, w0: .34, w1: .40, w2: .34, tw0: 90, twM: 90, tw1: 90, thick: .060, rz: 120, oz: 0 }),
    bracket({ r0: .50, r1: 2.08, r2: .50, y0: -1.92, y1: 1.92, w0: .34, w1: .40, w2: .34, tw0: 90, twM: 90, tw1: 90, thick: .060, rz: 240, oz: .29 }),
  ],

  /* 04 RESOLUTION - the vessel again, taller and standing clear of the floor
     so it reads against the dark. */
  resolved: [
    blade({ th0: -52, th1: 126, r0: .62, r1: 1.80, r2: .70, y0: -2.30, y1: 2.92, bow: .20, w0: .31, w1: .45, w2: .28, tw0: 20, twM: 0, tw1: -30, thick: .058 }),
    blade({ th0: 66, th1: 248, r0: .56, r1: 1.62, r2: .62, y0: -2.30, y1: 3.32, bow: .22, w0: .28, w1: .40, w2: .25, tw0: -26, twM: 0, tw1: 28, thick: .055 }),
    blade({ th0: 192, th1: 358, r0: .66, r1: 1.92, r2: .70, y0: -2.30, y1: 2.68, bow: .16, w0: .34, w1: .48, w2: .31, tw0: 30, twM: 0, tw1: -22, thick: .061 }),
  ],
};

/* The entrance: the blades are still inside the surface, barely curved. The
   intro lifts them out of it. Never a resting pose. */
export const SEED = POSES.composed.map((source) => {
  const seed = Float32Array.from(source);
  seed[P.TH1] = seed[P.TH0] + (seed[P.TH1] - seed[P.TH0]) * .32;
  seed[P.R1] *= .42; seed[P.R2] = seed[P.R0];
  seed[P.Y1] = FLOOR - .25;
  seed[P.BOW] = 0;
  seed[P.OY] = -1.15;
  return seed;
});

/* Camera attitude per pose: pitch and yaw in degrees. Framing distance is
   solved from the silhouette, so attitude never changes the subject's size. */
export const ATTITUDE = {
  composed: [-8, 17], open: [-4.5, -7], unify: [-18, 24],
  reason: [-5, 9], govern: [-6, 7], resolved: [-3.5, 8],
};

const SECTION_POSE = [0, 1, 2, 5];   // capability poses occupy 2..4

/* Section composition. The hand-over is a true blend: both poses are present
   through the middle of a transition, so the object is never absent. */
export function poseWeights(t, capability, reduced, out) {
  out.fill(0);
  const index = Math.max(0, Math.min(3, t));
  if (reduced) { out[SECTION_POSE[Math.round(index)] + (Math.round(index) === 2 ? capability : 0)] = 1; return out; }
  const i = Math.min(2, Math.floor(index));
  const f = transitionFactor(index);
  const a = SECTION_POSE[i] + (i === 2 ? capability : 0);
  const b = SECTION_POSE[i + 1] + (i + 1 === 2 ? capability : 0);
  out[a] += 1 - f; out[b] += f;
  return out;
}

/* 0 at the start of a section, 1 at the next. Eased, with a short hold at each
   end so a resting pose reads as a rest. */
export function transitionFactor(t) {
  const index = Math.max(0, Math.min(3, t));
  const i = Math.min(2, Math.floor(index));
  const raw = Math.max(0, Math.min(1, (index - i - .12) / .76));
  return raw * raw * (3 - 2 * raw);
}
