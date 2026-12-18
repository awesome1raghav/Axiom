/* ==========================================================================
   AXIOM — Continuum
   A brushed-metal ribbon that rises out of the page's own surface.

   The surface is a cove (floor curving into wall) that is never painted
   with a colour of its own: it renders only relief and shadow as alpha over
   the page, so the background is the page. Three laminated strands form the
   ribbon; each one dives into a channel carved in that surface, so channel
   and ribbon are a single continuous path.
   ========================================================================== */

import * as THREE from 'three';

const V3 = THREE.Vector3;
const M = THREE.MathUtils;
const DEG = Math.PI / 180;
const sstep = (a, b, x) => { const t = M.clamp((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t); };
const easeIO = (x) => (x < 0.5 ? 4 * x * x * x : 1 - Math.pow(-2 * x + 2, 3) / 2);
const easeSine = (x) => -(Math.cos(Math.PI * x) - 1) / 2;

/* ---- world ------------------------------------------------------------- */
const R_COVE = 1.4;                       // floor → wall radius
const ARC = (Math.PI * R_COVE) / 2;
const XC = 0;                             // ribbon axis
const ZB = 2.7;                           // ribbon depth
const THICK = 0.05;                       // strand thickness
const WS = 0.24;                          // strand width
const YB = THICK / 2 + 0.004;             // resting height of a flat strand
const L_IN = 3.4, L_OUT = 3.0;            // floor runs either side of the base
const SINK = 0.12;                        // how far strands dive below the surface
const LOOP_H = 1.72, LOOP_R = 0.62;       // rounded square, rotated 45°
const EXT = (LOOP_H - LOOP_R) * Math.SQRT2 + LOOP_R;
const DOMAIN = { u0: -30, u1: 16, v0: -10, v1: 14 };
const ANCHOR = new V3(XC, 2.3, ZB);
const MAX_BLOBS = 16;

/* rest state on arrival, and the resolved state scrolling settles into */
const UNRESOLVED = { tilt: 3.5 * DEG, yaw: 24 * DEG, drift: 1.32, roll: 52 * DEG, rollVar: 15 * DEG, gapTop: 0.018, gapBase: 0.17, lift: 0.1, sx: 0.96, sy: 1.04 };
const RESOLVED   = { tilt: 0,         yaw: 12 * DEG, drift: 1.16, roll: 62 * DEG, rollVar: 3 * DEG,  gapTop: 0.005, gapBase: 0.07, lift: 0.05, sx: 0.95, sy: 1.05 };

const zIn = (k) => ZB + 0.3 + (1 - k) * 0.48;
const spreadIn = (k) => 0.95 + (1 - k) * 0.55;
const zOut = (k) => ZB + 1.25 + (1 - k) * 0.5;

const UPPER = [
  { yFar: 7.6, yEnd: 5.0, xEnd: -1.2, wave: 0.18, ph: 0.0 },
  { yFar: 6.7, yEnd: 4.5, xEnd: -1.8, wave: 0.14, ph: 1.9 },
  { yFar: 8.5, yEnd: 5.6, xEnd: -0.6, wave: 0.2,  ph: 3.6 },
];

/* ---- the rounded diamond ---------------------------------------------- */
const DIAMOND = (() => {
  const h = LOOP_H, r = LOOP_R, k = h - r;
  const arc = (cx, cy, a0, a1) => ({ a: 1, cx, cy, a0, a1, len: Math.abs(a1 - a0) * r });
  const line = (x0, y0, x1, y1) => ({ a: 0, x0, y0, x1, y1, len: Math.hypot(x1 - x0, y1 - y0) });
  const segs = [
    arc(k, -k, -Math.PI / 4, 0), line(h, -k, h, k), arc(k, k, 0, Math.PI / 2),
    line(k, h, -k, h), arc(-k, k, Math.PI / 2, Math.PI), line(-h, k, -h, -k),
    arc(-k, -k, Math.PI, 1.5 * Math.PI), line(-k, -h, k, -h), arc(k, -k, 1.5 * Math.PI, 1.75 * Math.PI),
  ];
  const total = segs.reduce((s, g) => s + g.len, 0);
  const c = Math.SQRT1_2;
  return (u) => {
    let s = M.clamp(u, 0, 1) * total;
    for (let i = 0; i < segs.length; i++) {
      const g = segs[i];
      if (s <= g.len || i === segs.length - 1) {
        const f = g.len ? Math.min(1, s / g.len) : 0;
        let x, y;
        if (g.a) { const a = g.a0 + (g.a1 - g.a0) * f; x = g.cx + r * Math.cos(a); y = g.cy + r * Math.sin(a); }
        else { x = g.x0 + (g.x1 - g.x0) * f; y = g.y0 + (g.y1 - g.y0) * f; }
        return [(x + y) * c, (y - x) * c]; // rotate −45°: start at the bottom corner, run counter-clockwise
      }
      s -= g.len;
    }
    return [0, -EXT];
  };
})();

function loopPoint(S, u, out) {
  const [px, py] = DIAMOND(u);
  const x = px * S.sx, y = (py + EXT) * S.sy;
  const ct = Math.cos(S.tilt), st = Math.sin(S.tilt);
  const x1 = x * ct - y * st, y1 = x * st + y * ct;
  const z = S.drift * (u - 0.5);
  const cy = Math.cos(S.yaw), sy = Math.sin(S.yaw);
  return out.set(XC + x1 * cy + z * sy, YB + y1, ZB - x1 * sy + z * cy);
}

const rollAt = (S, u) => -(S.roll + S.rollVar * Math.sin(4 * Math.PI * u)) * sstep(0, 0.15, u) * sstep(1, 0.85, u);
const baseness = (u) => Math.max(Math.exp(-((u / 0.1) ** 2)), Math.exp(-(((1 - u) / 0.1) ** 2)));

function framesFor(pts, us, S) {
  const n = pts.length, T = [], N = [], B = [];
  const Pn = new V3(Math.sin(S.yaw), 0, Math.cos(S.yaw));
  const down = new V3(0, -1, 0);
  for (let i = 0; i < n; i++) {
    const t = new V3().subVectors(pts[Math.min(n - 1, i + 1)], pts[Math.max(0, i - 1)]).normalize();
    let nn, bb;
    if (us[i] >= 0 && us[i] <= 1) {
      const n0 = new V3().crossVectors(t, Pn).normalize();      // outward, in the loop's plane
      const b0 = new V3().crossVectors(t, n0);
      const th = rollAt(S, us[i]), c = Math.cos(th), s = Math.sin(th);
      nn = n0.clone().multiplyScalar(c).addScaledVector(b0, s);
      bb = b0.clone().multiplyScalar(c).addScaledVector(n0, -s);
    } else {
      nn = down.clone().addScaledVector(t, -t.dot(down)).normalize();
      bb = new V3().crossVectors(t, nn);
    }
    T.push(t); N.push(nn); B.push(bb);
  }
  return { T, N, B };
}

function hermiteRun(P0, T0, P1, T1, L, n) {
  const out = [];
  for (let i = 0; i < n; i++) {
    const t = i / (n - 1), t2 = t * t, t3 = t2 * t;
    const h00 = 2 * t3 - 3 * t2 + 1, h10 = t3 - 2 * t2 + t, h01 = -2 * t3 + 3 * t2, h11 = t3 - t2;
    out.push(new V3(
      h00 * P0.x + h10 * T0.x * L + h01 * P1.x + h11 * T1.x * L,
      P0.y + (P1.y - P0.y) * (t * t * (3 - 2 * t)),
      h00 * P0.z + h10 * T0.z * L + h01 * P1.z + h11 * T1.z * L,
    ));
  }
  return out;
}

function buildStrands(S, Q) {
  const nL = Q.nLoop, C = [], us = [];
  for (let i = 0; i < nL; i++) { const u = i / (nL - 1); C.push(loopPoint(S, u, new V3())); us.push(u); }
  const cf = framesFor(C, us, S);
  const strands = [];
  for (let k = 0; k < 3; k++) {
    const loop = [];
    for (let i = 0; i < nL; i++) {
      const bz = baseness(us[i]);
      const gap = S.gapTop + (S.gapBase - S.gapTop) * bz;
      loop.push(C[i].clone().addScaledVector(cf.B[i], (k - 1) * (WS + gap)).addScaledVector(cf.N[i], -k * S.lift * bz));
    }
    const t0 = loop[1].clone().sub(loop[0]); t0.y = 0; t0.normalize();
    const t1 = loop[nL - 1].clone().sub(loop[nL - 2]); t1.y = 0; t1.normalize();
    const fin = hermiteRun(new V3(XC - L_IN, YB - SINK, zIn(k)), new V3(1, 0, 0), loop[0], t0, L_IN, Q.nIn);
    const fout = hermiteRun(loop[nL - 1], t1, new V3(XC + L_OUT, YB - SINK, zOut(k)), new V3(1, 0, 0), L_OUT, Q.nOut);
    const pts = [...fin.slice(0, -1), ...loop, ...fout.slice(1)];
    const u = [...fin.slice(0, -1).map(() => -1), ...us, ...fout.slice(1).map(() => 2)];
    strands.push({ pts, u, nIn: fin.length - 1, nL, ...framesFor(pts, u, S) });
  }
  return strands;
}

/* ---- cross-section: a stadium with fully radiused edges --------------- */
const PROFILE = (() => {
  const ht = THICK / 2, bw = WS / 2 - ht, P = [], FACE = 4, CAP = 5;
  for (let i = 0; i < FACE; i++) P.push({ b: bw - (2 * bw * i) / (FACE - 1), n: ht, nb: 0, nn: 1 });
  for (let i = 1; i <= CAP; i++) { const a = Math.PI / 2 + (Math.PI * i) / (CAP + 1); P.push({ b: -bw + ht * Math.cos(a), n: ht * Math.sin(a), nb: Math.cos(a), nn: Math.sin(a) }); }
  for (let i = 0; i < FACE; i++) P.push({ b: -bw + (2 * bw * i) / (FACE - 1), n: -ht, nb: 0, nn: -1 });
  for (let i = 1; i <= CAP; i++) { const a = -Math.PI / 2 + (Math.PI * i) / (CAP + 1); P.push({ b: bw + ht * Math.cos(a), n: ht * Math.sin(a), nb: Math.cos(a), nn: Math.sin(a) }); }
  return P;
})();

function ribbonGeometry(sA, sB) {
  const R = PROFILE.length;
  const total = sA.reduce((s, st) => s + st.pts.length, 0) * R;
  const posA = new Float32Array(total * 3), posB = new Float32Array(total * 3);
  const nrmA = new Float32Array(total * 3), nrmB = new Float32Array(total * 3);
  const tan = new Float32Array(total * 4), uv = new Float32Array(total * 2);
  const tone = new Float32Array(total), arc = new Float32Array(total), strand = new Float32Array(total), ao = new Float32Array(total), run = new Float32Array(total);
  const index = [];
  const lengths = [];
  let v = 0;
  const p = new V3(), q = new V3();
  for (let k = 0; k < 3; k++) {
    const A = sA[k], Bs = sB[k], n = A.pts.length, base = v;
    let s = 0;
    for (let i = 0; i < n; i++) {
      if (i) s += Bs.pts[i].distanceTo(Bs.pts[i - 1]);
      const u = A.u[i];
      const toneW = u >= 0 && u <= 1 ? sstep(0.03, 0.16, u) * sstep(0.97, 0.84, u) : 0;
      for (let j = 0; j < R; j++) {
        const pr = PROFILE[j];
        p.copy(A.pts[i]).addScaledVector(A.B[i], pr.b).addScaledVector(A.N[i], pr.n);
        q.copy(A.B[i]).multiplyScalar(pr.nb).addScaledVector(A.N[i], pr.nn);
        posA.set([p.x, p.y, p.z], v * 3); nrmA.set([q.x, q.y, q.z], v * 3);
        p.copy(Bs.pts[i]).addScaledVector(Bs.B[i], pr.b).addScaledVector(Bs.N[i], pr.n);
        q.copy(Bs.B[i]).multiplyScalar(pr.nb).addScaledVector(Bs.N[i], pr.nn);
        posB.set([p.x, p.y, p.z], v * 3); nrmB.set([q.x, q.y, q.z], v * 3);
        tan.set([A.T[i].x, A.T[i].y, A.T[i].z, 1], v * 4);
        uv.set([s * 1.1, (pr.b + pr.n) * 3], v * 2);
        const t = toneW * sstep(0.35, -0.35, pr.nn);
        tone[v] = t;
        arc[v] = s;
        strand[v] = k;
        run[v] = u < 0 || u > 1 ? sstep(YB * 0.9, -0.03, A.pts[i].y) : 0;
        ao[v] = (0.55 + 0.45 * sstep(0, 0.8, p.y)) * (1 - 0.18 * t);
        v++;
      }
    }
    lengths.push(s);
    for (let i = 0; i < n - 1; i++) {
      for (let j = 0; j < R; j++) {
        const a = base + i * R + j, b = base + i * R + ((j + 1) % R);
        const c = a + R, d = b + R;
        index.push(a, c, b, b, c, d);
      }
    }
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.BufferAttribute(posA, 3));
  g.setAttribute('normal', new THREE.BufferAttribute(nrmA, 3));
  g.setAttribute('tangent', new THREE.BufferAttribute(tan, 4));
  g.setAttribute('uv', new THREE.BufferAttribute(uv, 2));
  g.setAttribute('aTone', new THREE.BufferAttribute(tone, 1));
  g.setAttribute('aS', new THREE.BufferAttribute(arc, 1));
  g.setAttribute('aStrand', new THREE.BufferAttribute(strand, 1));
  g.setAttribute('aAO', new THREE.BufferAttribute(ao, 1));
  g.setAttribute('aRun', new THREE.BufferAttribute(run, 1));
  g.morphAttributes.position = [new THREE.BufferAttribute(posB, 3)];
  g.morphAttributes.normal = [new THREE.BufferAttribute(nrmB, 3)];
  g.morphTargetsRelative = false;
  g.setIndex(total > 65535 ? new THREE.Uint32BufferAttribute(index, 1) : new THREE.Uint16BufferAttribute(index, 1));
  return { geometry: g, lengths };
}

/* ---- the surface ------------------------------------------------------- */
function surfaceAt(v) {
  if (v <= 0) return { y: 0, z: R_COVE - v, ny: 1, nz: 0, ty: 0, tz: -1 };
  if (v < ARC) {
    const th = v / R_COVE, c = Math.cos(th), s = Math.sin(th);
    return { y: R_COVE - R_COVE * c, z: R_COVE - R_COVE * s, ny: c, nz: s, ty: s, tz: -c };
  }
  return { y: R_COVE + (v - ARC), z: 0, ny: 0, nz: 1, ty: 1, tz: 0 };
}

function surfaceGeometry() {
  const vs = [];
  const run = (a, b, n) => { for (let i = 0; i < n; i++) vs.push(a + ((b - a) * i) / n); };
  run(DOMAIN.v0, 0, 8); run(0, ARC, 32); run(ARC, DOMAIN.v1, 10); vs.push(DOMAIN.v1);
  const us = [DOMAIN.u0, (DOMAIN.u0 + DOMAIN.u1) / 2, DOMAIN.u1];
  const pos = [], nrm = [], surf = [], tv = [], idx = [];
  vs.forEach((v) => {
    const f = surfaceAt(v);
    us.forEach((u) => { pos.push(u, f.y, f.z); nrm.push(0, f.ny, f.nz); tv.push(0, f.ty, f.tz); surf.push(u, v); });
  });
  const cols = us.length;
  for (let j = 0; j < vs.length - 1; j++) {
    for (let i = 0; i < cols - 1; i++) {
      const a = j * cols + i, b = a + 1, c = a + cols, d = c + 1;
      idx.push(a, b, c, b, d, c);
    }
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  g.setAttribute('normal', new THREE.Float32BufferAttribute(nrm, 3));
  g.setAttribute('aTv', new THREE.Float32BufferAttribute(tv, 3));
  g.setAttribute('aSurf', new THREE.Float32BufferAttribute(surf, 2));
  g.setIndex(idx);
  return g;
}

function pathOf(pts, o) {
  const cum = [0];
  for (let i = 1; i < pts.length; i++) cum.push(cum[i - 1] + Math.hypot(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]));
  return Object.assign(o, { pts, cum, length: cum[cum.length - 1], farLen: o.farIndex != null ? cum[o.farIndex] : 0 });
}

function samplePath(path, d) {
  const { pts, cum } = path;
  if (d <= 0) return pts[0];
  if (d >= path.length) return pts[pts.length - 1];
  let lo = 0, hi = cum.length - 1;
  while (hi - lo > 1) { const m = (lo + hi) >> 1; if (cum[m] < d) lo = m; else hi = m; }
  const f = (d - cum[lo]) / (cum[hi] - cum[lo] || 1);
  return [pts[lo][0] + (pts[hi][0] - pts[lo][0]) * f, pts[lo][1] + (pts[hi][1] - pts[lo][1]) * f];
}

function buildChannels(sB) {
  const G = [];
  const xJ = XC - L_IN;
  const lowerZ = (k, x) => zIn(k) + spreadIn(k) * sstep(xJ, xJ - 8, x);
  const uvOf = (x, z) => [x, R_COVE - z];

  for (let k = 0; k < 3; k++) {
    const st = sB[k];
    const far = [];
    for (let x = DOMAIN.u0 - 1; x < xJ - 0.05; x += 0.2) far.push(uvOf(x, lowerZ(k, x)));
    const near = st.pts.slice(0, Math.round(st.nIn * 0.55)).map((p) => uvOf(p.x, p.z));
    G.push(pathOf([...far, ...near], { kind: 'in', strand: k, width: 0.3, depth: 1.15, farIndex: far.length }));
  }
  // tributaries: more systems joining the outer channels
  [
    { k: 0, dz: 1.05, xm: xJ - 2.6, len: 7 },
    { k: 2, dz: -0.7, xm: xJ - 1.6, len: 5.5 },
    { k: 0, dz: 2.1, xm: xJ - 6.5, len: 8 },
  ].forEach((t) => {
    const pts = [];
    for (let x = DOMAIN.u0 - 1; x <= t.xm; x += 0.2) pts.push(uvOf(x, lowerZ(t.k, x) + t.dz * sstep(t.xm, t.xm - t.len, x)));
    G.push(pathOf(pts, { kind: 'trib', width: 0.26, depth: 0.8 }));
  });
  // outgoing — stored flowing back toward the ribbon
  for (let k = 0; k < 3; k++) {
    const st = sB[k];
    const near = st.pts.slice(st.nIn + st.nL - 1 + Math.round((st.pts.length - st.nIn - st.nL) * 0.45)).map((p) => uvOf(p.x, p.z));
    const far = [];
    const x0 = XC + L_OUT;
    for (let x = x0 + 0.2; x <= DOMAIN.u1 + 1; x += 0.2) far.push(uvOf(x, zOut(k) + 0.35 * (1 + (1 - k) * 0.6) * sstep(x0, x0 + 7, x)));
    G.push(pathOf([...near, ...far].reverse(), { kind: 'out', width: 0.3, depth: 0.9 }));
  }
  // upper channels on the wall, leading to the ribbon
  UPPER.forEach((c) => {
    const pts = [];
    for (let x = DOMAIN.u0 - 1; x <= c.xEnd; x += 0.2) {
      const y = c.yEnd + (c.yFar - c.yEnd) * sstep(c.xEnd, c.xEnd - 11, x) + c.wave * Math.sin(0.38 * x + c.ph) * sstep(c.xEnd, c.xEnd - 5, x);
      pts.push([x, ARC + y - R_COVE]);
    }
    G.push(pathOf(pts, { kind: 'upper', width: 0.2, depth: 0.5, fadeEnd: 1.6 }));
  });
  return G;
}

/* Bake relief (height) and soft shadow/AO into textures, once. */
function bakeSurface(channels, sB, W) {
  const H = Math.round((W * (DOMAIN.v1 - DOMAIN.v0)) / (DOMAIN.u1 - DOMAIN.u0));
  const ppu = W / (DOMAIN.u1 - DOMAIN.u0);
  const map = (u, v, s = 1) => [((u - DOMAIN.u0) / (DOMAIN.u1 - DOMAIN.u0)) * W * s, (1 - (v - DOMAIN.v0) / (DOMAIN.v1 - DOMAIN.v0)) * H * s];

  const hc = document.createElement('canvas');
  hc.width = W; hc.height = H;
  const g = hc.getContext('2d');
  g.fillStyle = '#808080';
  g.fillRect(0, 0, W, H);
  g.lineCap = 'round';
  g.lineJoin = 'round';
  const canBlur = 'filter' in g;
  const stroke = (pts, width, style) => {
    g.strokeStyle = style; g.lineWidth = width; g.beginPath();
    pts.forEach(([u, v], i) => { const [x, y] = map(u, v); if (i) g.lineTo(x, y); else g.moveTo(x, y); });
    g.stroke();
  };
  channels.forEach((c) => {
    const w = c.width * ppu;
    if (canBlur) g.filter = `blur(${Math.max(0.5, w * 0.05).toFixed(2)}px)`;
    stroke(c.pts, w * 1.7, `rgba(255,255,255,${0.05 * c.depth})`);                                         // lip
    const n = 8;
    for (let i = 0; i < n; i++) stroke(c.pts, w * (1 - (0.42 * i) / n), `rgba(0,0,0,${0.1 * c.depth})`);  // walls, then floor
    if (canBlur) g.filter = 'none';
    if (c.fadeEnd) {
      const [x, y] = map(...c.pts[c.pts.length - 1]);
      const r = c.fadeEnd * ppu;
      const grad = g.createRadialGradient(x, y, 0, x, y, r);
      grad.addColorStop(0, 'rgba(128,128,128,1)');
      grad.addColorStop(0.55, 'rgba(128,128,128,.85)');
      grad.addColorStop(1, 'rgba(128,128,128,0)');
      g.fillStyle = grad;
      g.fillRect(x - r, y - r, r * 2, r * 2);
    }
  });

  // shadow + contact occlusion, cast along a soft overhead light
  const SW = W >> 1, SH = H >> 1, sppu = ppu / 2;
  const sc = document.createElement('canvas');
  sc.width = SW; sc.height = SH;
  const s = sc.getContext('2d');
  s.fillStyle = '#fff';
  s.fillRect(0, 0, SW, SH);
  const Ls = new V3(-0.32, 1, 0.48).normalize();
  const inside = (q) => {
    if (q.z >= R_COVE) return q.y <= 0;
    if (q.y >= R_COVE) return q.z <= 0;
    const dy = q.y - R_COVE, dz = q.z - R_COVE;
    return dy * dy + dz * dz >= R_COVE * R_COVE;
  };
  const toSurf = (q) => {
    if (q.z >= R_COVE) return [q.x, R_COVE - q.z];
    if (q.y >= R_COVE) return [q.x, ARC + q.y - R_COVE];
    return [q.x, Math.atan2(R_COVE - q.z, R_COVE - q.y) * R_COVE];
  };
  const blob = (u, v, rad, a) => {
    const [x, y] = map(u, v, 0.5);
    const r = rad * sppu;
    const grad = s.createRadialGradient(x, y, 0, x, y, r);
    grad.addColorStop(0, `rgba(0,0,0,${a})`);
    grad.addColorStop(1, 'rgba(0,0,0,0)');
    s.fillStyle = grad;
    s.fillRect(x - r, y - r, r * 2, r * 2);
  };
  const q = new V3(), P = new V3();
  const step = W > 1500 ? 2 : 3;
  sB.forEach((st) => {
    for (let i = 0; i < st.pts.length; i += step) {
      for (const e of [-1, 0, 1]) {
        P.copy(st.pts[i]).addScaledVector(st.B[i], e * WS * 0.4);
        if (P.y < -0.005) continue;
        let d = 0, hit = false;
        for (; d < 14; d += 0.05) { q.copy(P).addScaledVector(Ls, -d); if (inside(q)) { hit = true; break; } }
        if (!hit) continue;
        let lo = Math.max(0, d - 0.05), hi = d;
        for (let r = 0; r < 6; r++) { const m = (lo + hi) / 2; q.copy(P).addScaledVector(Ls, -m); if (inside(q)) hi = m; else lo = m; }
        q.copy(P).addScaledVector(Ls, -hi);
        const [u, v] = toSurf(q);
        blob(u, v, 0.12 + hi * 0.2, (0.026 * step) / (1 + hi * 1.6));
        if (P.y < 0.16) blob(P.x, R_COVE - P.z, 0.34, 0.03 * step * (1 - P.y / 0.16));
      }
    }
  });

  // one soft pass removes any trace of the individual samples
  const sb = document.createElement('canvas');
  sb.width = SW; sb.height = SH;
  const sbx = sb.getContext('2d');
  if ('filter' in sbx) sbx.filter = `blur(${Math.max(2, sppu * 0.06).toFixed(1)}px)`;
  sbx.drawImage(sc, 0, 0);

  const tex = (c) => {
    const t = new THREE.CanvasTexture(c);
    t.colorSpace = THREE.NoColorSpace;
    t.anisotropy = 8;
    t.minFilter = THREE.LinearMipmapLinearFilter;
    return t;
  };
  return { height: tex(hc), shade: tex(sb), W, H };
}

const SURFACE_VERT = /* glsl */`
  attribute vec2 aSurf;
  attribute vec3 aTv;
  varying vec2 vSurf;
  varying vec3 vN;
  varying vec3 vTv;
  void main() {
    vSurf = aSurf; vN = normal; vTv = aTv;
    gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
  }`;

const SURFACE_FRAG = /* glsl */`
  uniform sampler2D uHeight;
  uniform sampler2D uShade;
  uniform vec4 uDomain;
  uniform vec2 uTexel;
  uniform vec3 uLight;
  uniform float uRelief;
  uniform float uDepth;
  uniform float uFade;
  uniform float uPresence;
  uniform vec4 uBlobs[${MAX_BLOBS}];
  varying vec2 vSurf;
  varying vec3 vN;
  varying vec3 vTv;
  void main() {
    vec2 span = vec2(uDomain.y - uDomain.x, uDomain.w - uDomain.z);
    vec2 uv = (vSurf - uDomain.xz) / span;
    if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) discard;
    // a 2-texel central difference averages out 8-bit steps in the baked height
    vec2 o = uTexel * 2.0;
    float h  = texture2D(uHeight, uv).r;
    float hx = texture2D(uHeight, uv + vec2(o.x, 0.0)).r - texture2D(uHeight, uv - vec2(o.x, 0.0)).r;
    float hy = texture2D(uHeight, uv + vec2(0.0, o.y)).r - texture2D(uHeight, uv - vec2(0.0, o.y)).r;
    hx = sign(hx) * max(abs(hx) - 1.5 / 255.0, 0.0);
    hy = sign(hy) * max(abs(hy) - 1.5 / 255.0, 0.0);
    float gx = hx * uDepth / (2.0 * o.x * span.x);
    float gy = hy * uDepth / (2.0 * o.y * span.y);
    vec3 N0 = normalize(vN);
    vec3 Tv = normalize(vTv);
    vec3 n = normalize(N0 - gx * vec3(1.0, 0.0, 0.0) - gy * Tv);
    float rel = (dot(n, uLight) - dot(N0, uLight)) * uRelief * mix(1.0, 0.5, clamp(N0.z, 0.0, 1.0));
    float depth = clamp((0.5 - h) * 2.2, 0.0, 1.0);
    float shade = (1.0 - texture2D(uShade, uv).r) * uPresence;

    float glow = 0.0;
    for (int i = 0; i < ${MAX_BLOBS}; i++) {
      vec4 b = uBlobs[i];
      vec2 d = vSurf - b.xy;
      glow += b.w * exp(-dot(d, d) / max(b.z * b.z, 1e-4));
    }
    glow = min(glow, 1.0);
    // a signal on paper reads as graphite: the groove deepens and its lip catches light
    rel *= 1.0 + glow * 1.6;
    float ink = glow * smoothstep(0.03, 0.4, depth);

    float aDark  = clamp(max(-rel, 0.0) + depth * 0.035 + shade * 0.95 + ink * 0.3, 0.0, 1.0) * uFade;
    float aLight = clamp(max(rel, 0.0), 0.0, 1.0) * uFade;
    float a = 1.0 - (1.0 - aDark) * (1.0 - aLight);
    if (a < 0.002) discard;
    gl_FragColor = vec4(vec3(aLight / a), a);
  }`;

/* ---- material + light -------------------------------------------------- */
function brushedTexture(size) {
  const c = document.createElement('canvas');
  c.width = c.height = size;
  const g = c.getContext('2d');
  g.fillStyle = 'rgb(138,138,138)';
  g.fillRect(0, 0, size, size);
  for (let i = 0; i < size * 7; i++) {
    const y = Math.random() * size, x = Math.random() * size, len = 20 + Math.random() * size * 0.9;
    const a = 0.012 + Math.random() * 0.05;
    g.strokeStyle = Math.random() > 0.5 ? `rgba(255,255,255,${a})` : `rgba(0,0,0,${a})`;
    g.lineWidth = Math.random() > 0.9 ? 1.6 : 0.8;
    g.beginPath(); g.moveTo(x - len, y); g.lineTo(x + len, y); g.stroke();
  }
  const t = new THREE.CanvasTexture(c);
  t.wrapS = t.wrapT = THREE.RepeatWrapping;
  t.colorSpace = THREE.NoColorSpace;
  t.anisotropy = 8;
  return t;
}

/* A broad studio built from the page's own ivory: reflections belong to this room. */
function studioEnvironment(renderer) {
  const pmrem = new THREE.PMREMGenerator(renderer);
  const env = new THREE.Scene();
  const box = new THREE.BoxGeometry(1, 1, 1);
  const ivory = new THREE.Color('#F2F0EB');
  const white = new THREE.Color(1, 1, 1);
  const mats = [];
  const add = (col, k, s, p, side = THREE.FrontSide) => {
    const m = new THREE.MeshBasicMaterial({ color: col.clone().multiplyScalar(k), side });
    mats.push(m);
    const mesh = new THREE.Mesh(box, m);
    mesh.scale.set(...s); mesh.position.set(...p);
    env.add(mesh);
  };
  add(ivory, 0.5, [24, 24, 24], [0, 0, 0], THREE.BackSide);     // room
  add(ivory, 0.9, [24, 0.2, 24], [0, -11.8, 0]);                // ivory floor
  add(white, 5.5, [12, 0.2, 8], [0, 11.6, 0]);                  // overhead softbox
  add(white, 2.6, [0.2, 10, 3.5], [-11.6, 2, 3]);               // long left strip
  add(white, 1.6, [0.2, 8, 2], [11.6, 1, -3]);                  // right strip
  add(ivory, 1.1, [9, 5, 0.2], [0, 1, 11.6]);                   // frontal fill
  add(white, 0.03, [6, 14, 0.2], [-5, 0, -11.6]);               // black flags: they draw the metal's edges
  add(white, 0.03, [0.2, 6, 6], [11.6, -3, 5]);
  add(white, 0.05, [24, 1.4, 0.2], [0, -2.2, -11.6]);           // horizon line
  const tex = pmrem.fromScene(env, 0.03).texture;
  box.dispose(); mats.forEach((m) => m.dispose()); pmrem.dispose();
  return tex;
}

/* ======================================================================== */

export function mountSculpture(canvas, opts = {}) {
  const coarse = window.matchMedia('(pointer: coarse)').matches;
  const low = !!opts.compact || coarse || (navigator.hardwareConcurrency || 4) < 4;
  const Q = low
    ? { nLoop: 230, nIn: 40, nOut: 36, tex: 1024, dpr: 1.75 }
    : { nLoop: 380, nIn: 64, nOut: 56, tex: 2048, dpr: 2 };

  const state = {
    reduced: !!opts.reduced,
    t: 0, tT: 0, m: 0, mT: 0,
    px: 0, py: 0, pxT: 0, pyT: 0,
    dark: 0, darkT: 0, shift: 0, attach: false, presence: 1,
    visible: true, dirty: true,
    intro: null, pulses: [null, null, null], holds: [false, false, false],
  };

  const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true, powerPreference: 'high-performance', preserveDrawingBuffer: !!opts.capture });
  renderer.setClearColor(0x000000, 0);
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  renderer.toneMapping = THREE.NeutralToneMapping;
  renderer.toneMappingExposure = 1.0;

  const scene = new THREE.Scene();
  scene.environment = studioEnvironment(renderer);
  const camera = new THREE.PerspectiveCamera(30, 1, 0.1, 200);
  const probe = new THREE.PerspectiveCamera(30, 1, 0.1, 200);

  const hemi = new THREE.HemisphereLight(0xfffaf2, 0x2a2a2a, 0.3);
  const key = new THREE.DirectionalLight(0xffffff, 2.0);
  key.position.set(-4, 7, 6);
  const rim = new THREE.DirectionalLight(0xffffff, 0.9);
  rim.position.set(5, 3, -4);
  scene.add(hemi, key, rim);

  /* ribbon */
  const sA = buildStrands(UNRESOLVED, Q);
  const sB = buildStrands(RESOLVED, Q);
  const { geometry: ribbonGeo, lengths: strandLen } = ribbonGeometry(sA, sB);
  const pulseU = {
    uPulse: { value: new V3(-99, -99, -99) },
    uPulseAmp: { value: new V3() },
    uSweep: { value: new THREE.Vector2(-99, 0) },
    uPaper: { value: new THREE.Color(0.949, 0.941, 0.922) },
    uPresence: { value: 1 },
  };
  const ribbonMat = new THREE.MeshPhysicalMaterial({
    color: 0xd4d1cb, metalness: 1, roughness: 0.62, roughnessMap: brushedTexture(low ? 256 : 512),
    anisotropy: 0.75, envMapIntensity: 1, transparent: true,
  });
  ribbonMat.onBeforeCompile = (sh) => {
    Object.assign(sh.uniforms, pulseU);
    sh.vertexShader = sh.vertexShader
      .replace('#include <common>', `#include <common>
        attribute float aTone; attribute float aS; attribute float aStrand; attribute float aAO; attribute float aRun;
        varying float vTone; varying float vS; varying float vStrand; varying float vAO; varying float vRun;`)
      .replace('#include <begin_vertex>', `#include <begin_vertex>
        vTone = aTone; vS = aS; vStrand = aStrand; vAO = aAO; vRun = aRun;`);
    sh.fragmentShader = sh.fragmentShader
      .replace('#include <common>', `#include <common>
        uniform vec3 uPulse; uniform vec3 uPulseAmp; uniform vec2 uSweep; uniform vec3 uPaper; uniform float uPresence;
        varying float vTone; varying float vS; varying float vStrand; varying float vAO; varying float vRun;`)
      .replace('#include <color_fragment>', `#include <color_fragment>
        diffuseColor.rgb *= mix(1.0, 0.3, vTone);`)
      .replace('#include <roughnessmap_fragment>', `#include <roughnessmap_fragment>
        roughnessFactor = clamp(roughnessFactor + vTone * 0.14, 0.05, 1.0);`)
      .replace('#include <aomap_fragment>', `#include <aomap_fragment>
        reflectedLight.indirectDiffuse *= vAO;
        reflectedLight.indirectSpecular *= mix(1.0, vAO, 0.8);`)
      .replace('#include <emissivemap_fragment>', `#include <emissivemap_fragment>
        {
          vec3 sel = vec3(step(abs(vStrand), 0.5), step(abs(vStrand - 1.0), 0.5), step(abs(vStrand - 2.0), 0.5));
          vec3 dd = (vec3(vS) - uPulse) / 0.75;
          float g = dot(sel * uPulseAmp, exp(-dd * dd));
          float ds = (vS - uSweep.x) / 1.2;
          g += uSweep.y * exp(-ds * ds);
          totalEmissiveRadiance += vec3(g) * 0.5 * (1.0 - vTone * 0.6);
        }`)
      .replace('#include <dithering_fragment>', `#include <dithering_fragment>
        gl_FragColor.rgb = mix(gl_FragColor.rgb, uPaper * mix(0.93, 1.0, vRun), vRun * 0.88);
        gl_FragColor.a *= uPresence;`);
  };
  const ribbon = new THREE.Mesh(ribbonGeo, ribbonMat);
  ribbon.frustumCulled = false;
  ribbon.morphTargetInfluences[0] = 0;
  scene.add(ribbon);

  /* surface */
  const channels = buildChannels(sB);
  const baked = bakeSurface(channels, sB, Q.tex);
  const blobs = Array.from({ length: MAX_BLOBS }, () => new THREE.Vector4());
  const surfU = {
    uHeight: { value: baked.height },
    uShade: { value: baked.shade },
    uDomain: { value: new THREE.Vector4(DOMAIN.u0, DOMAIN.u1, DOMAIN.v0, DOMAIN.v1) },
    uTexel: { value: new THREE.Vector2(1 / baked.W, 1 / baked.H) },
    uLight: { value: new V3(-0.45, 0.8, 0.42).normalize() },
    uRelief: { value: 2.0 },
    uDepth: { value: 0.09 },
    uFade: { value: 1 },
    uPresence: pulseU.uPresence,
    uBlobs: { value: blobs },
  };
  const surfGeo = surfaceGeometry();
  const occluder = new THREE.Mesh(surfGeo, new THREE.MeshBasicMaterial({ colorWrite: false }));
  occluder.renderOrder = -1;            // depth only: strands disappear where they dive
  const surface = new THREE.Mesh(surfGeo, new THREE.ShaderMaterial({
    uniforms: surfU, vertexShader: SURFACE_VERT, fragmentShader: SURFACE_FRAG,
    transparent: true, depthWrite: false, toneMapped: false,
    polygonOffset: true, polygonOffsetFactor: -1, polygonOffsetUnits: -4,
  }));
  surface.renderOrder = 2;
  occluder.frustumCulled = surface.frustumCulled = false;
  scene.add(occluder, surface);

  /* outline used to frame the ribbon against the layout */
  const outline = [];
  [sA, sB].forEach((set) => set.forEach((st) => {
    for (let i = 0; i < st.pts.length; i += 4) {
      if (st.pts[i].y < 0.015) continue;
      for (const e of [-1, 1]) outline.push(st.pts[i].clone().addScaledVector(st.B[i], (e * WS) / 2));
    }
  }));

  /* ---- layout ---------------------------------------------------------- */
  let W = 1, H = 1, frames = null, solved = null;
  const tmp = new V3();

  function solve(f) {
    const [x0, y0, x1, y1] = f.rect;
    const r = { x0: (x0 / W) * 2 - 1, x1: (x1 / W) * 2 - 1, y0: 1 - (y1 / H) * 2, y1: 1 - (y0 / H) * 2 };
    const tw = Math.max(0.05, r.x1 - r.x0), th = Math.max(0.05, r.y1 - r.y0);
    const q = new THREE.Quaternion().setFromEuler(new THREE.Euler(f.pitch * DEG, f.yaw * DEG, 0, 'YXZ'));
    const fwd = new V3(0, 0, -1).applyQuaternion(q);
    const right = new V3(1, 0, 0).applyQuaternion(q);
    const up = new V3(0, 1, 0).applyQuaternion(q);
    probe.aspect = W / H;
    probe.updateProjectionMatrix();
    probe.quaternion.copy(q);
    const tanH = Math.tan((probe.fov * DEG) / 2);
    let d = 14, px = 0, py = 0;
    for (let it = 0; it < 16; it++) {
      probe.position.copy(ANCHOR).addScaledVector(fwd, -d).addScaledVector(right, px).addScaledVector(up, py);
      probe.updateMatrixWorld(true);
      let bx0 = Infinity, by0 = Infinity, bx1 = -Infinity, by1 = -Infinity;
      for (const p of outline) {
        tmp.copy(p).project(probe);
        if (tmp.x < bx0) bx0 = tmp.x;
        if (tmp.x > bx1) bx1 = tmp.x;
        if (tmp.y < by0) by0 = tmp.y;
        if (tmp.y > by1) by1 = tmp.y;
      }
      const bw = bx1 - bx0, bh = by1 - by0;
      const s = Math.max(bw / tw, bh / th);
      const nbw = bw / s, nbh = bh / s;
      const cx = r.x0 + (tw - nbw) * f.ax + nbw / 2;
      const cy = r.y0 + (th - nbh) * (1 - f.ay) + nbh / 2;
      const halfH = tanH * d, halfW = halfH * probe.aspect;
      px -= (cx - (bx0 + bx1) / 2) * halfW;
      py -= (cy - (by0 + by1) / 2) * halfH;
      d *= Math.pow(s, 0.85);
    }
    return { pos: probe.position.clone(), quat: q };
  }

  function solveAll() {
    if (!frames) return;
    solved = frames.map(solve);
    state.dirty = true;
  }

  function resize() {
    W = window.innerWidth;
    H = window.innerHeight;
    renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, Q.dpr));
    renderer.setSize(W, H, false);
    camera.aspect = W / H;
    camera.setViewOffset(W, H, 0, state.shift, W, H);
    solveAll();
  }

  /* ---- channels ↔ screen ---------------------------------------------- */
  const inCh = channels.filter((c) => c.kind === 'in');
  function screenX(u, v) {
    const f = surfaceAt(v);
    tmp.set(u, f.y, f.z).project(camera);
    return ((tmp.x + 1) / 2) * W;
  }
  function distanceAtScreenX(ch, sx, limit) {
    let best = 0, bestErr = Infinity;
    for (let i = 0; i < ch.pts.length; i += 2) {
      if (ch.cum[i] > limit) break;
      const e = Math.abs(screenX(ch.pts[i][0], ch.pts[i][1]) - sx);
      if (e < bestErr) { bestErr = e; best = ch.cum[i]; }
    }
    return best;
  }
  function firstVisible(ch) {
    for (let i = 0; i < ch.pts.length; i += 2) {
      const x = screenX(ch.pts[i][0], ch.pts[i][1]);
      if (x > -20 && x < W + 20) return ch.cum[i];
    }
    return 0;
  }

  /* ---- loop ------------------------------------------------------------ */
  const clock = new THREE.Clock();
  const qa = new THREE.Quaternion(), qb = new THREE.Quaternion();
  const axisY = new V3(0, 1, 0), axisR = new V3();
  const off = new V3(), o0 = new V3(), o1 = new V3();

  function frame() {
    const dt = Math.min(clock.getDelta(), 1 / 20);
    if (!state.visible || !solved) return;
    const R = state.reduced;
    const now = performance.now();

    const prev = state.t + state.m + state.px + state.py + state.dark;
    state.t = R ? state.tT : M.damp(state.t, state.tT, 4.6, dt);
    state.m = R ? 1 : M.damp(state.m, state.mT, 5, dt);
    state.px = M.damp(state.px, R ? 0 : state.pxT, 2.6, dt);
    state.py = M.damp(state.py, R ? 0 : state.pyT, 2.6, dt);
    state.dark = R ? state.darkT : M.damp(state.dark, state.darkT, 3.4, dt);
    const moving = Math.abs(prev - (state.t + state.m + state.px + state.py + state.dark)) > 1e-5;
    const animating = state.intro || state.pulses.some(Boolean);
    if (!moving && !animating && !state.dirty) return;   // nothing changed: no render
    state.dirty = false;

    // camera — interpolated between solved section frames, then a small damped orbit
    if (state.attach) {
      // compact: the form belongs to the section on screen and scrolls with it
      const f = solved[M.clamp(Math.round(state.tT), 0, solved.length - 1)];
      camera.position.copy(f.pos);
      camera.quaternion.copy(f.quat);
    } else {
      const i = Math.min(2, Math.floor(state.t));
      const u = easeIO(M.clamp(state.t - i, 0, 1));
      // swing on an arc around the form: distance is interpolated, never the chord
      o0.subVectors(solved[i].pos, ANCHOR);
      o1.subVectors(solved[i + 1].pos, ANCHOR);
      const len = M.lerp(o0.length(), o1.length(), u);
      camera.position.copy(o0.lerp(o1, u).setLength(len)).add(ANCHOR);
      camera.quaternion.slerpQuaternions(solved[i].quat, solved[i + 1].quat, u);
    }
    axisR.set(1, 0, 0).applyQuaternion(camera.quaternion);
    qa.setFromAxisAngle(axisY, state.px * 1.8 * DEG);
    qb.setFromAxisAngle(axisR, state.py * 1.1 * DEG);
    qa.multiply(qb);
    off.subVectors(camera.position, ANCHOR).applyQuaternion(qa);
    camera.position.copy(ANCHOR).add(off);
    camera.quaternion.premultiply(qa);
    camera.updateMatrixWorld(true);

    ribbon.morphTargetInfluences[0] = state.m;

    // intro: light travels the channels while the form rises out of the page
    let lift = 1;
    let b = 0;
    blobs.forEach((v) => v.set(0, 0, 1, 0));
    pulseU.uSweep.value.set(-99, 0);
    if (state.intro) {
      const tau = (now - state.intro.t0) / 1000;
      lift = 0.35 + 0.65 * sstep(0.1, 1.7, tau);
      state.intro.list.forEach((c) => {
        const p = M.clamp((tau - c.delay) / 1.55, 0, 1);
        if (p <= 0 || p >= 1 || b >= MAX_BLOBS - 3) return;
        const [bu, bv] = samplePath(c, c.d0 + (c.length - c.d0) * easeIO(p));
        blobs[b++].set(bu, bv, 0.55, 0.55 * Math.sin(Math.PI * p));
      });
      const sp = M.clamp((tau - 1.15) / 1.5, 0, 1);
      if (sp > 0 && sp < 1) pulseU.uSweep.value.set(Math.max(...strandLen) * easeIO(sp), 0.5 * Math.sin(Math.PI * sp));
      if (tau > 2.9) state.intro = null;
    }

    // capability pulses: channel → ribbon
    for (let k = 0; k < 3; k++) {
      const ch = inCh[k];
      let D = -1, amp = 0;
      const p = state.pulses[k];
      if (p) {
        p.age += dt;
        const pr = M.clamp(p.age / p.dur, 0, 1);
        D = p.d0 + (p.end - p.d0) * easeSine(pr);
        amp = sstep(0, 0.12, pr) * (1 - sstep(0.7, 1, pr));
        if (pr >= 1) state.pulses[k] = null;
      } else if (state.holds[k]) {
        D = ch.farLen + 1.4; amp = 0.8;
      }
      if (D >= 0 && amp > 0) {
        if (D <= ch.length && b < MAX_BLOBS) { const [bu, bv] = samplePath(ch, D); blobs[b++].set(bu, bv, 0.6, 0.7 * amp); }
        pulseU.uPulse.value.setComponent(k, D - ch.farLen);
        pulseU.uPulseAmp.value.setComponent(k, 0.9 * amp);
      } else {
        pulseU.uPulse.value.setComponent(k, -99);
        pulseU.uPulseAmp.value.setComponent(k, 0);
      }
    }

    // ivory studio → black room
    const dark = state.dark;
    key.intensity = M.lerp(2.0, 1.1, dark) * lift;
    rim.intensity = M.lerp(0.9, 2.8, dark);
    hemi.intensity = M.lerp(0.3, 0.1, dark);
    ribbonMat.envMapIntensity = M.lerp(1.0, 0.55, dark) * (0.55 + 0.45 * lift);
    surfU.uFade.value = 1 - dark;
    pulseU.uPaper.value.setRGB(M.lerp(0.949, 0.05, dark), M.lerp(0.941, 0.05, dark), M.lerp(0.922, 0.05, dark));

    renderer.render(scene, camera);
  }

  resize();
  renderer.setAnimationLoop(frame);

  return {
    setLayout(f) { frames = f; solveAll(); },
    setProgress(t) { state.tT = t; },
    setAttach(on) { if (state.attach !== on) { state.attach = on; state.dirty = true; } },
    setPresence(p) {
      p = Math.round(p * 100) / 100;
      if (p === state.presence) return;
      state.presence = p;
      pulseU.uPresence.value = p;
      state.dirty = true;
    },
    setShift(px) {
      px = Math.round(px * 2) / 2;
      if (px === state.shift) return;
      state.shift = px;
      camera.setViewOffset(W, H, 0, px, W, H);
      state.dirty = true;
    },
    setResolve(m) { state.mT = m; },
    jump(t, m) { state.tT = state.t = t; state.mT = state.m = m; state.dirty = true; },
    setPointer(x, y) { state.pxT = x; state.pyT = y; },
    setDark(d) { state.darkT = d ? 1 : 0; },
    setReduced(r) { state.reduced = r; state.dirty = true; if (r) { state.intro = null; state.pulses = [null, null, null]; } },
    setVisible(v) { state.visible = v; if (v) { clock.getDelta(); state.dirty = true; } },
    intro() {
      if (state.reduced || !solved) return;
      camera.updateMatrixWorld(true);
      const list = channels.map((c, i) => Object.assign(c, { d0: firstVisible(c), delay: (i % 5) * 0.06 }));
      state.intro = { t0: performance.now(), list };
    },
    pulse(k, sx) {
      const ch = inCh[k];
      if (!ch) return;
      if (state.reduced) { state.holds[k] = true; state.dirty = true; return; }
      const d0 = sx != null ? distanceAtScreenX(ch, sx, ch.farLen - 0.5) : Math.max(0, ch.farLen - 5);
      const end = ch.farLen + 8;
      state.pulses[k] = { d0, end, age: 0, dur: M.clamp((end - d0) / 7.5, 1.2, 2.2) };
    },
    release(k) { if (state.holds[k]) { state.holds[k] = false; state.dirty = true; } },
    resize,
    capture() { state.dirty = true; frame(); return canvas.toDataURL('image/png'); },
  };
}
