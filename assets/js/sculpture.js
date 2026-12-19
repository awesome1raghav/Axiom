/* AXIOM CONTINUUM — the object.

   Three machined blades. Each is a chamfered plate swept along an analytic
   space curve; the curve, the width taper, the twist and the end caps are all
   evaluated in the vertex shader from a 24-float parameter vector. Changing a
   pose changes 24 numbers, so the sculpture deforms continuously instead of
   cutting between baked meshes, and the same mathematics runs on the CPU for
   framing and for the Systems attachment points.

   One scene, one renderer, one camera. main.js owns the only scheduler. */

import * as THREE from 'three';
import { POSES, POSE_NAMES, SEED, ATTITUDE, FLOOR, PARAMS, poseWeights, transitionFactor } from './choreography.js?v=7';

const DEG = Math.PI / 180;
const clamp = THREE.MathUtils.clamp;
const damp = THREE.MathUtils.damp;
const FOV = 22;
const INTRO_MS = 2000;

/* --------------------------- section profile ---------------------------
   A flat crown, a chamfer, a fillet and a flat edge band: the section of a
   milled plate. Creases are duplicated vertices with separate normals, so the
   chamfer catches a hard line of light the way a real bevel does. Normals are
   stored in the section's own normalised space and rescaled per vertex, which
   keeps them correct as the blade tapers. */
function sectionProfile() {
  const CW = .78, CH = .945, CN = .52, EB = .16;
  const outward = (b0, n0, b1, n1) => {
    const db = b1 - b0, dn = n1 - n0, L = Math.hypot(db, dn);
    let nb = dn / L, nn = -db / L;
    if (nb * (b0 + b1) + nn * (n0 + n1) < 0) { nb = -nb; nn = -nn; }
    return [nb, nn];
  };
  const [cb, cn] = outward(CW, 1, CH, CN);
  const quarter = [
    { b: 0, n: 1, nb: 0, nn: 1 },
    { b: CW, n: 1, nb: 0, nn: 1 },
    { b: CW, n: 1, nb: cb, nn: cn },
    { b: CH, n: CN, nb: cb, nn: cn },
  ];
  for (let i = 1; i <= 3; i++) {
    const t = i / 4, u = 1 - t;
    const b = u * u * CH + 2 * u * t + t * t;
    const n = u * u * CN + 2 * u * t * CN + t * t * EB;
    let nb = cb + (1 - cb) * t, nn = cn + (0 - cn) * t;
    const L = Math.hypot(nb, nn); nb /= L; nn /= L;
    quarter.push({ b, n, nb, nn });
  }
  quarter.push({ b: 1, n: EB, nb: 1, nn: 0 }, { b: 1, n: 0, nb: 1, nn: 0 });

  const loop = [];
  quarter.forEach(p => loop.push(p));
  for (let i = quarter.length - 2; i >= 0; i--) { const p = quarter[i]; loop.push({ b: p.b, n: -p.n, nb: p.nb, nn: -p.nn }); }
  for (let i = 1; i < quarter.length; i++) { const p = quarter[i]; loop.push({ b: -p.b, n: -p.n, nb: -p.nb, nn: -p.nn }); }
  for (let i = quarter.length - 2; i >= 1; i--) { const p = quarter[i]; loop.push({ b: -p.b, n: p.n, nb: -p.nb, nn: p.nn }); }
  return loop;
}

function bladeGeometry(segments) {
  const loop = sectionProfile();
  const ring = loop.length, rings = segments + 1;
  const count = rings * (ring + 1);
  const position = new Float32Array(count * 3);
  const normal = new Float32Array(count * 3);
  const aS = new Float32Array(count);
  const aProf = new Float32Array(count * 4);
  const uv = new Float32Array(count * 2);
  let v = 0;
  for (let i = 0; i < rings; i++) {
    const s = i / segments;
    for (let j = 0; j <= ring; j++) {
      const p = loop[j % ring];
      aS[v] = s;
      aProf[v * 4] = p.b; aProf[v * 4 + 1] = p.n; aProf[v * 4 + 2] = p.nb; aProf[v * 4 + 3] = p.nn;
      uv[v * 2] = s; uv[v * 2 + 1] = j / ring;
      normal[v * 3 + 1] = 1;
      v++;
    }
  }
  const index = new Uint32Array(segments * ring * 6);
  let k = 0;
  for (let i = 0; i < segments; i++) {
    for (let j = 0; j < ring; j++) {
      const a = i * (ring + 1) + j, b = a + 1, c = a + ring + 1, d = c + 1;
      index[k++] = a; index[k++] = c; index[k++] = b;
      index[k++] = b; index[k++] = c; index[k++] = d;
    }
  }
  const geometry = new THREE.BufferGeometry();
  geometry.setAttribute('position', new THREE.BufferAttribute(position, 3));
  geometry.setAttribute('normal', new THREE.BufferAttribute(normal, 3));
  geometry.setAttribute('aS', new THREE.BufferAttribute(aS, 1));
  geometry.setAttribute('aProf', new THREE.BufferAttribute(aProf, 4));
  geometry.setAttribute('uv', new THREE.BufferAttribute(uv, 2));
  geometry.setIndex(new THREE.BufferAttribute(index, 1));
  geometry.boundingSphere = new THREE.Sphere(new THREE.Vector3(), 40);
  return geometry;
}

/* ------------------------- the blade, in GLSL -------------------------
   Mirrors bladePoint() below. Keep the two in step. */
const BLADE_GLSL = `
uniform float uP[${PARAMS}];
uniform mat3 uRot;
attribute float aS;
attribute vec4 aProf;
varying float vAxS;
varying float vAxFace;

float axBez(float a, float b, float c, float t){ return mix(mix(a,b,t), mix(b,c,t), t); }

vec3 axCurve(float s){
  float th = uP[0] + (uP[1]-uP[0])*s;
  float r  = axBez(uP[2], uP[3], uP[4], s);
  float y  = uP[5] + (uP[6]-uP[5])*s + uP[7]*sin(3.14159265*s);
  return vec3(r*sin(th), y, r*cos(th));
}
float axCap(float s, float e){
  float f = 1.0;
  float a = uP[21], b = uP[22];
  if (s < a){ float t = 1.0 - s/max(a,1e-5); f *= pow(max(1.0 - t*t, 1e-5), e); }
  if (s > 1.0-b){ float t = (s-(1.0-b))/max(b,1e-5); f *= pow(max(1.0 - t*t, 1e-5), e); }
  return f;
}
float axHalfWidth(float s){ return axBez(uP[8], uP[9], uP[10], s) * axCap(s, 0.5); }
float axHalfThick(float s){ return uP[14] * axCap(s, 0.11); }

void axBlade(out vec3 pos, out vec3 nrm){
  float s = aS;
  float e = 0.0015;
  vec3 c  = axCurve(s);
  vec3 cA = axCurve(s-e);
  vec3 cB = axCurve(s+e);
  vec3 d  = cB - cA;
  float len = max(length(d) / (2.0*e), 1e-4);
  vec3 T = d / max(length(d), 1e-6);

  float th = uP[0] + (uP[1]-uP[0])*s;
  vec3 radial = vec3(sin(th), 0.0, cos(th));
  vec3 N0 = radial - T*dot(radial, T);
  if (length(N0) < 1e-4) N0 = vec3(0.0,1.0,0.0) - T*dot(vec3(0.0,1.0,0.0), T);
  N0 = normalize(N0);
  vec3 B0 = cross(T, N0);

  float tw = axBez(uP[11], uP[12], uP[13], s);
  float ct = cos(tw), st = sin(tw);
  vec3 N = N0*ct + B0*st;
  vec3 B = B0*ct - N0*st;

  float hw = axHalfWidth(s), ht = axHalfThick(s);
  float dhw = (axHalfWidth(min(s+e,1.0)) - axHalfWidth(max(s-e,0.0))) / (2.0*e);
  float dht = (axHalfThick(min(s+e,1.0)) - axHalfThick(max(s-e,0.0))) / (2.0*e);

  vec3 local = c + B*(hw*aProf.x) + N*(ht*aProf.y);
  float nb = aProf.z / max(hw, 1e-4);
  float nn = aProf.w / max(ht, 1e-4);
  float nt = -(dhw*aProf.x*aProf.z/max(hw,1e-4) + dht*aProf.y*aProf.w/max(ht,1e-4)) / len;
  vec3 n = normalize(nb*B + nn*N + nt*T);

  pos = uRot * local + vec3(uP[15], uP[16], uP[17]);
  nrm = uRot * n;
  vAxS = s;
  vAxFace = smoothstep(0.25, 0.95, -aProf.y);
}
`;

/* CPU mirror, for silhouette framing and attachment points. */
const _v = new THREE.Vector3(), _a = new THREE.Vector3(), _b = new THREE.Vector3();
const _T = new THREE.Vector3(), _N = new THREE.Vector3(), _B = new THREE.Vector3(), _r = new THREE.Vector3();
const _OFF = new THREE.Vector3();
const bez = (a, b, c, t) => { const ab = a + (b - a) * t, bc = b + (c - b) * t; return ab + (bc - ab) * t; };

function curveAt(p, s, out) {
  const th = p[0] + (p[1] - p[0]) * s;
  const r = bez(p[2], p[3], p[4], s);
  const y = p[5] + (p[6] - p[5]) * s + p[7] * Math.sin(Math.PI * s);
  return out.set(r * Math.sin(th), y, r * Math.cos(th));
}
function capAt(p, s, e) {
  let f = 1; const a = p[21], b = p[22];
  if (s < a) { const t = 1 - s / Math.max(a, 1e-5); f *= Math.pow(Math.max(1 - t * t, 1e-5), e); }
  if (s > 1 - b) { const t = (s - (1 - b)) / Math.max(b, 1e-5); f *= Math.pow(Math.max(1 - t * t, 1e-5), e); }
  return f;
}
function bladePoint(p, rot, s, pb, pn, out) {
  const e = .0015;
  curveAt(p, s, _v);
  curveAt(p, s - e, _a);
  curveAt(p, s + e, _b);
  _T.subVectors(_b, _a).normalize();
  const th = p[0] + (p[1] - p[0]) * s;
  _r.set(Math.sin(th), 0, Math.cos(th));
  _N.copy(_r).addScaledVector(_T, -_r.dot(_T));
  if (_N.lengthSq() < 1e-8) _N.set(0, 1, 0).addScaledVector(_T, -_T.y);
  _N.normalize();
  _B.crossVectors(_T, _N);
  const tw = bez(p[11], p[12], p[13], s), ct = Math.cos(tw), st = Math.sin(tw);
  const nx = _N.x * ct + _B.x * st, ny = _N.y * ct + _B.y * st, nz = _N.z * ct + _B.z * st;
  const bx = _B.x * ct - _N.x * st, by = _B.y * ct - _N.y * st, bz = _B.z * ct - _N.z * st;
  const hw = bez(p[8], p[9], p[10], s) * capAt(p, s, .5);
  const ht = p[14] * capAt(p, s, .11);
  out.set(_v.x + bx * hw * pb + nx * ht * pn, _v.y + by * hw * pb + ny * ht * pn, _v.z + bz * hw * pb + nz * ht * pn);
  return out.applyMatrix3(rot).add(_OFF.set(p[15], p[16], p[17]));
}

/* ----------------------------- environment ----------------------------- */
function studio(renderer) {
  const scene = new THREE.Scene();
  const box = new THREE.BoxGeometry();
  const shell = new THREE.Mesh(box, new THREE.MeshBasicMaterial({ color: new THREE.Color(0xD8D5CE).multiplyScalar(.38), side: THREE.BackSide }));
  shell.scale.set(36, 26, 36); scene.add(shell);
  const light = (color, intensity, x, y, z, sx, sy, sz) => {
    const m = new THREE.Mesh(box, new THREE.MeshBasicMaterial({ color: new THREE.Color(color).multiplyScalar(intensity) }));
    m.position.set(x, y, z); m.scale.set(sx, sy, sz); scene.add(m);
  };
  light(0xFFFDF8, 9.5, -2.4, 10.5, 2.6, 9, .3, 8);     // key softbox, high front-left
  light(0xFFF4E4, 4.2, 9.5, 4.2, 3.5, .3, 13, 10);    // warm stone bounce, right
  light(0xF2F0EB, 2.6, 0, -8, 2, 22, .3, 18);         // ivory floor bounce
  light(0x315D87, 2.0, -9.5, 2.2, -1.5, .3, 11, 11);  // signal-blue kicker, left rear
  light(0x13161B, 1, 1.8, 1.4, 11.5, 13, 13, .3);     // obsidian flag, camera side
  light(0x0B0D10, 1, -2.0, 7.0, -11, 15, 11, .3);     // obsidian flag, behind
  light(0x14171B, 1, 8.5, 9.0, -4, .3, 9, 12);
  const pmrem = new THREE.PMREMGenerator(renderer);
  const target = pmrem.fromScene(scene, .04);
  pmrem.dispose();
  scene.traverse(o => { if (o.material) o.material.dispose(); });
  box.dispose();
  return target.texture;
}

function brushedRoughness() {
  const size = 512;
  const canvas = document.createElement('canvas');
  canvas.width = canvas.height = size;
  const ctx = canvas.getContext('2d');
  ctx.fillStyle = '#9a9a9a'; ctx.fillRect(0, 0, size, size);
  for (let i = 0; i < 5200; i++) {
    const y = Math.random() * size, h = .5 + Math.random() * 1.4;
    const v = 118 + Math.random() * 74;
    ctx.fillStyle = `rgba(${v},${v},${v},${.16 + Math.random() * .3})`;
    ctx.fillRect(0, y, size, h);
  }
  const texture = new THREE.CanvasTexture(canvas);
  texture.wrapS = texture.wrapT = THREE.RepeatWrapping;
  texture.repeat.set(1, 7);
  texture.anisotropy = 8;
  return texture;
}

/* -------------------------------- mount -------------------------------- */
export function mountSculpture(canvas, opts = {}) {
  const low = !!opts.compact || matchMedia('(pointer: coarse)').matches || (navigator.hardwareConcurrency || 4) < 4;
  let compact = !!opts.compact, disposed = false;
  let W = innerWidth, H = innerHeight;

  const renderer = new THREE.WebGLRenderer({
    canvas, antialias: true, alpha: true, powerPreference: 'high-performance',
    preserveDrawingBuffer: !!opts.capture,
  });
  renderer.setClearColor(0x000000, 0);
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  renderer.toneMapping = THREE.NeutralToneMapping;
  renderer.toneMappingExposure = 1.02;
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = THREE.PCFSoftShadowMap;

  const scene = new THREE.Scene();
  const environment = studio(renderer);
  scene.environment = environment;

  const camera = new THREE.PerspectiveCamera(FOV, W / H, 1, 90);
  scene.add(camera);

  const key = new THREE.DirectionalLight(0xFFF7EC, 2.05);
  key.position.set(-5.5, 11.5, 7.5);
  key.castShadow = true;
  key.shadow.mapSize.set(low ? 1024 : 2048, low ? 1024 : 2048);
  key.shadow.camera.left = -9; key.shadow.camera.right = 9;
  key.shadow.camera.top = 10; key.shadow.camera.bottom = -8;
  key.shadow.camera.near = 2; key.shadow.camera.far = 34;
  key.shadow.bias = -.0006; key.shadow.normalBias = .022; key.shadow.radius = 2.4;
  scene.add(key, key.target);

  const fill = new THREE.DirectionalLight(0xDDE4EC, .34);
  fill.position.set(8, 2.4, 6);
  const rim = new THREE.DirectionalLight(0xC9D6E4, .85);
  rim.position.set(-7, 3.4, -6.5);
  const ambient = new THREE.HemisphereLight(0xF6F3EC, 0x8C867C, .34);
  scene.add(fill, rim, ambient);

  /* The page is the backdrop: the floor only writes depth, so roots disappear
     into the surface, and catches shadow. It never paints a colour. */
  const groundGeo = new THREE.PlaneGeometry(90, 90);
  const occluder = new THREE.Mesh(groundGeo, new THREE.MeshBasicMaterial({ colorWrite: false }));
  occluder.rotation.x = -Math.PI / 2; occluder.position.y = FLOOR; occluder.renderOrder = -10;
  scene.add(occluder);

  const shadowMat = new THREE.ShadowMaterial({ color: 0x1C1F24, opacity: .34, transparent: true, depthWrite: false });
  const ground = new THREE.Mesh(groundGeo, shadowMat);
  ground.rotation.x = -Math.PI / 2; ground.position.y = FLOOR + .004;
  ground.receiveShadow = true; ground.renderOrder = 1;
  scene.add(ground);

  const brush = brushedRoughness();
  const geometry = bladeGeometry(low ? 128 : 208);
  const pulseColor = new THREE.Color(0x5E9BDB);

  const blades = [];
  for (let k = 0; k < 3; k++) {
    const uniforms = {
      uP: { value: new Float32Array(PARAMS) },
      uRot: { value: new THREE.Matrix3() },
      uPulse: { value: new THREE.Vector2(0, 0) },
      uPulseColor: { value: pulseColor },
    };
    const material = new THREE.MeshPhysicalMaterial({
      color: 0xB4BAC1, metalness: 1, roughness: .245,
      roughnessMap: brush, anisotropy: .5, anisotropyRotation: Math.PI / 2,
      envMapIntensity: 1.18, clearcoat: .3, clearcoatRoughness: .28,
    });
    material.onBeforeCompile = (shader) => {
      Object.assign(shader.uniforms, uniforms);
      shader.vertexShader = shader.vertexShader
        .replace('#include <common>', '#include <common>\n' + BLADE_GLSL + '\nvec3 axP; vec3 axN;')
        .replace('#include <beginnormal_vertex>', 'axBlade(axP, axN);\nvec3 objectNormal = axN;')
        .replace('#include <begin_vertex>', 'vec3 transformed = axP;');
      shader.fragmentShader = shader.fragmentShader
        .replace('#include <common>', '#include <common>\nvarying float vAxS;\nvarying float vAxFace;\nuniform vec2 uPulse;\nuniform vec3 uPulseColor;')
        .replace('#include <roughnessmap_fragment>', '#include <roughnessmap_fragment>\nroughnessFactor = clamp(roughnessFactor * mix(1.0, 1.9, vAxFace), 0.04, 1.0);')
        .replace('#include <color_fragment>', '#include <color_fragment>\ndiffuseColor.rgb *= mix(1.0, 0.56, vAxFace);')
        .replace('#include <emissivemap_fragment>', '#include <emissivemap_fragment>\nfloat axD = (vAxS - uPulse.x) * 4.2;\ntotalEmissiveRadiance += uPulseColor * uPulse.y * exp(-axD * axD);');
    };
    material.customProgramCacheKey = () => 'axiom-blade';

    const depth = new THREE.MeshDepthMaterial({ depthPacking: THREE.RGBADepthPacking });
    depth.onBeforeCompile = (shader) => {
      Object.assign(shader.uniforms, uniforms);
      shader.vertexShader = shader.vertexShader
        .replace('#include <common>', '#include <common>\n' + BLADE_GLSL)
        .replace('#include <begin_vertex>', 'vec3 axP; vec3 axN;\naxBlade(axP, axN);\nvec3 transformed = axP;');
      shader.fragmentShader = shader.fragmentShader
        .replace('#include <common>', '#include <common>\nvarying float vAxS;\nvarying float vAxFace;');
    };
    depth.customProgramCacheKey = () => 'axiom-blade-depth';

    const mesh = new THREE.Mesh(geometry, material);
    mesh.customDepthMaterial = depth;
    mesh.castShadow = true; mesh.receiveShadow = true;
    mesh.frustumCulled = false;
    scene.add(mesh);
    blades.push({
      mesh, uniforms, params: new Float32Array(PARAMS),
      euler: new THREE.Euler(0, 0, 0, 'ZXY'), quat: new THREE.Quaternion(), m4: new THREE.Matrix4(),
    });
  }

  /* ------------------------------ state ------------------------------ */
  const state = {
    t: 0, cap: 0, view: [0, 0, W, H], anchors: [], connector: 0,
    px: 0, py: 0, pxTarget: 0, pyTarget: 0, dark: 0, darkTarget: 0,
    reduced: !!opts.reduced, visible: true, dirty: true,
    introStart: -1e9, pulses: [0, 0, 0], pulseStart: [0, 0, 0], holds: [false, false, false],
  };
  const weights = new Float64Array(6);
  const previous = new Float64Array(6);
  const capMix = new Float64Array([1, 0, 0]);
  const attitude = [0, 0];
  const attachments = [new THREE.Vector3(), new THREE.Vector3(), new THREE.Vector3()];
  const outline = [];
  for (let i = 0; i < 3 * 18 * 4; i++) outline.push(new THREE.Vector3());
  const renderedBounds = [0, 0, 0, 0];
  const right = new THREE.Vector3(), up = new THREE.Vector3(), forward = new THREE.Vector3();
  const target = new THREE.Vector3(), tmp = new THREE.Vector3(), centre = new THREE.Vector3();
  const camEuler = new THREE.Euler(0, 0, 0, 'YXZ');
  let draws = 0, outlineCount = 0;
  const timings = new Float32Array(120); let timingIndex = 0, timingCount = 0;

  const paths = [...document.querySelectorAll('.connections__path')];
  const dots = [...document.querySelectorAll('.connections__dot')];
  const labels = [...document.querySelectorAll('.connections__label')];

  /* Blend the six poses into each blade's parameter vector, then fold in the
     entrance. Every number is continuous, so every frame is a real pose. */
  function compose(now) {
    const introP = state.reduced ? 1 : clamp((now - state.introStart) / INTRO_MS, 0, 1);
    const emerge = 1 - Math.pow(1 - introP, 3);
    outlineCount = 0;
    for (let k = 0; k < 3; k++) {
      const b = blades[k], p = b.params;
      p.fill(0);
      for (let j = 0; j < 6; j++) {
        const w = weights[j]; if (w <= 0) continue;
        const src = POSES[POSE_NAMES[j]][k];
        for (let i = 0; i < 21; i++) p[i] += src[i] * w;
      }
      if (introP < 1) {
        const stage = clamp((emerge - k * .1) / .8, 0, 1);
        const seed = SEED[k];
        for (let i = 0; i < 21; i++) p[i] = seed[i] + (p[i] - seed[i]) * stage;
      }
      /* Rounded ends sized from the blade's own length, so a cap always reads
         as a finished terminus rather than a taper. */
      let length = 0;
      curveAt(p, 0, _a);
      for (let i = 1; i <= 10; i++) { curveAt(p, i / 10, _b); length += _a.distanceTo(_b); _a.copy(_b); }
      const capWidth = Math.max(p[8], p[10]);
      p[21] = clamp(capWidth / Math.max(length, .5), .012, .13);
      p[22] = clamp(capWidth * .92 / Math.max(length, .5), .012, .13);
      p[23] = length;

      b.euler.set(p[18], p[19], p[20], 'ZXY');
      b.quat.setFromEuler(b.euler);
      b.m4.makeRotationFromQuaternion(b.quat);
      b.uniforms.uRot.value.setFromMatrix4(b.m4);
      b.uniforms.uP.value.set(p);

      bladePoint(p, b.uniforms.uRot.value, .58, 0, 1, attachments[k]);
      for (let i = 0; i < 18; i++) {
        const s = i / 17;
        bladePoint(p, b.uniforms.uRot.value, s, 1, 1, outline[outlineCount++]);
        bladePoint(p, b.uniforms.uRot.value, s, -1, 1, outline[outlineCount++]);
        bladePoint(p, b.uniforms.uRot.value, s, 1, -1, outline[outlineCount++]);
        bladePoint(p, b.uniforms.uRot.value, s, -1, -1, outline[outlineCount++]);
      }
      for (let i = outlineCount - 72; i < outlineCount; i++) if (outline[i].y < FLOOR) outline[i].y = FLOOR;
    }
    centre.set(0, 0, 0);
    for (let i = 0; i < outlineCount; i++) centre.add(outline[i]);
    centre.multiplyScalar(1 / Math.max(1, outlineCount));
    key.position.copy(centre).add(_OFF.set(-5.5, 12, 7.5));
    key.target.position.copy(centre); key.target.updateMatrixWorld();
  }

  /* Fit the silhouette into the section's rectangle: an orthographic estimate
     followed by two perspective corrections. The subject's projected size is
     therefore set by the layout, never by the pose. */
  function frameCamera() {
    const pitch = (attitude[0] + state.py * .85) * DEG;
    const yaw = (attitude[1] + state.px * 1.5) * DEG;
    camEuler.set(pitch, yaw, 0, 'YXZ');
    camera.quaternion.setFromEuler(camEuler);
    right.set(1, 0, 0).applyQuaternion(camera.quaternion);
    up.set(0, 1, 0).applyQuaternion(camera.quaternion);
    forward.set(0, 0, -1).applyQuaternion(camera.quaternion);

    const r = state.view, pad = compact ? 12 : 18;
    const rw = Math.max(70, r[2] - r[0] - pad * 2), rh = Math.max(70, r[3] - r[1] - pad * 2);
    const rcx = (r[0] + r[2]) / 2, rcy = (r[1] + r[3]) / 2;

    let x0 = Infinity, x1 = -Infinity, y0 = Infinity, y1 = -Infinity, z0 = 0;
    for (let i = 0; i < outlineCount; i++) {
      const p = outline[i];
      const x = p.dot(right), y = p.dot(up);
      if (x < x0) x0 = x; if (x > x1) x1 = x;
      if (y < y0) y0 = y; if (y > y1) y1 = y;
      z0 += p.dot(forward);
    }
    z0 /= Math.max(1, outlineCount);
    const tanY = Math.tan(FOV * DEG / 2);
    let unit = Math.max((x1 - x0) / rw, (y1 - y0) / rh);
    let distance = (H * unit / 2) / tanY;
    target.copy(right).multiplyScalar((x0 + x1) / 2).addScaledVector(up, (y0 + y1) / 2).addScaledVector(forward, z0);
    target.addScaledVector(right, -(rcx - W / 2) * unit).addScaledVector(up, (rcy - H / 2) * unit);

    for (let pass = 0; pass < 2; pass++) {
      camera.position.copy(target).addScaledVector(forward, -distance);
      camera.near = Math.max(.5, distance - 18); camera.far = distance + 20;
      camera.updateMatrixWorld(true); camera.updateProjectionMatrix();
      let sx0 = Infinity, sx1 = -Infinity, sy0 = Infinity, sy1 = -Infinity;
      for (let i = 0; i < outlineCount; i++) {
        tmp.copy(outline[i]).project(camera);
        const x = (tmp.x + 1) * W / 2, y = (1 - tmp.y) * H / 2;
        if (x < sx0) sx0 = x; if (x > sx1) sx1 = x;
        if (y < sy0) sy0 = y; if (y > sy1) sy1 = y;
      }
      const scale = Math.min(rw / Math.max(sx1 - sx0, 1), rh / Math.max(sy1 - sy0, 1));
      distance /= scale;
      unit = 2 * distance * tanY / H;
      target.addScaledVector(right, -(rcx - (sx0 + sx1) / 2) * unit / scale)
        .addScaledVector(up, (rcy - (sy0 + sy1) / 2) * unit / scale);
      renderedBounds[0] = sx0; renderedBounds[1] = sy0; renderedBounds[2] = sx1; renderedBounds[3] = sy1;
    }
    camera.position.copy(target).addScaledVector(forward, -distance);
    camera.near = Math.max(.5, distance - 18); camera.far = distance + 20;
    camera.updateMatrixWorld(true); camera.updateProjectionMatrix();
  }

  function connections() {
    for (let k = 0; k < 3; k++) {
      const a = state.anchors[k];
      if (!a || !paths[k]) continue;
      tmp.copy(attachments[k]).project(camera);
      const x = (tmp.x + 1) * W / 2, y = (1 - tmp.y) * H / 2;
      const bend = Math.max(26, (x - a.x) * .42), alpha = state.connector;
      paths[k].setAttribute('d', 'M' + x.toFixed(1) + ',' + y.toFixed(1) + ' C' + (x - bend).toFixed(1) + ',' + y.toFixed(1) + ' ' + (a.x + bend).toFixed(1) + ',' + a.y.toFixed(1) + ' ' + a.x.toFixed(1) + ',' + a.y.toFixed(1));
      paths[k].style.opacity = alpha.toFixed(3);
      dots[k].setAttribute('cx', x.toFixed(1)); dots[k].setAttribute('cy', y.toFixed(1));
      dots[k].style.opacity = alpha.toFixed(3);
      if (labels[k]) {
        labels[k].setAttribute('x', (x + 9).toFixed(1)); labels[k].setAttribute('y', (y - 9).toFixed(1));
        labels[k].style.opacity = alpha.toFixed(3);
      }
    }
  }

  function attitudeFor() {
    let pitch = 0, yaw = 0;
    for (let j = 0; j < 6; j++) {
      const w = weights[j]; if (w <= 0) continue;
      const a = ATTITUDE[POSE_NAMES[j]];
      pitch += a[0] * w; yaw += a[1] * w;
    }
    attitude[0] = pitch; attitude[1] = yaw;
  }

  function render(dt, now) {
    if (disposed || !state.visible) return false;
    const started = opts.capture ? performance.now() : 0;
    let moving = false;

    for (let k = 0; k < 3; k++) {
      const goal = k === state.cap ? 1 : 0;
      capMix[k] = state.reduced ? goal : damp(capMix[k], goal, 9, dt);
      if (Math.abs(capMix[k] - goal) < .0002) capMix[k] = goal; else moving = true;
    }
    previous.set(weights);
    poseWeights(state.t, 0, state.reduced, weights);
    const capAmount = weights[2];
    for (let k = 0; k < 3; k++) weights[2 + k] = capAmount * capMix[k];
    for (let j = 0; j < 6; j++) if (weights[j] !== previous[j]) { state.dirty = true; break; }

    const axes = ['px', 'py', 'dark'];
    for (const axis of axes) {
      const goal = axis === 'dark' ? state.darkTarget : (state.reduced ? 0 : state[axis + 'Target']);
      state[axis] = damp(state[axis], goal, axis === 'dark' ? 4 : 6.5, dt);
      if (Math.abs(state[axis] - goal) < .0003) state[axis] = goal; else moving = true;
    }

    const introLive = now - state.introStart < INTRO_MS;
    let pulsing = false;
    for (let k = 0; k < 3; k++) {
      const u = blades[k].uniforms.uPulse.value;
      if (state.holds[k]) { u.set(.52, 1.25); continue; }
      if (introLive) {
        const p = clamp((now - state.introStart) / INTRO_MS, 0, 1);
        const stage = clamp(((1 - Math.pow(1 - p, 3)) - k * .1) / .8, 0, 1);
        u.set(stage, Math.sin(Math.PI * stage) * 1.5); pulsing = true; continue;
      }
      if (now < state.pulses[k]) {
        const span = state.pulses[k] - state.pulseStart[k];
        const f = clamp(1 - (state.pulses[k] - now) / span, 0, 1);
        u.set(f, Math.sin(Math.PI * f) * 1.7); pulsing = true;
      } else if (u.y !== 0) u.set(0, 0);
    }

    if (!moving && !pulsing && !introLive && !state.dirty) return false;
    state.dirty = false;

    compose(now);
    attitudeFor();
    frameCamera();
    connections();

    const dark = state.dark;
    key.intensity = THREE.MathUtils.lerp(2.05, 1.35, dark);
    fill.intensity = THREE.MathUtils.lerp(.34, .14, dark);
    rim.intensity = THREE.MathUtils.lerp(.85, 2.35, dark);
    ambient.intensity = THREE.MathUtils.lerp(.34, .1, dark);
    shadowMat.opacity = .34 * (1 - dark);
    for (let k = 0; k < 3; k++) blades[k].mesh.material.envMapIntensity = THREE.MathUtils.lerp(1.18, .72, dark);

    renderer.render(scene, camera);
    draws++;
    if (opts.capture) { timings[timingIndex++ % 120] = performance.now() - started; timingCount = Math.min(120, timingCount + 1); }
    return moving || pulsing || introLive;
  }

  function resize(isCompact = compact) {
    compact = isCompact; W = innerWidth; H = innerHeight;
    renderer.setPixelRatio(Math.min(devicePixelRatio || 1, compact ? 1.6 : 1.85));
    renderer.setSize(W, H, false);
    camera.aspect = W / H;
    state.dirty = true;
  }
  resize();

  return {
    setProgress(t) { const v = clamp(t, 0, 3); if (v !== state.t) { state.t = v; state.dirty = true; } },
    setCapability(k) { const v = clamp(k, 0, 2); if (v !== state.cap) { state.cap = v; state.dirty = true; } },
    setView(rect) { if (rect.some((v, i) => Math.abs(v - state.view[i]) > .01)) { for (let i = 0; i < 4; i++) state.view[i] = rect[i]; state.dirty = true; } },
    setConnections(anchors, opacity) { state.anchors = anchors; state.connector = opacity; state.dirty = true; },
    setPointer(x, y) { state.pxTarget = clamp(x, -1, 1); state.pyTarget = clamp(y, -1, 1); state.dirty = true; },
    setDark(on) { state.darkTarget = on ? 1 : 0; state.dirty = true; },
    setReduced(on) {
      state.reduced = on; state.introStart = -1e9;
      state.pulses.fill(0); state.holds.fill(false);
      state.px = state.py = state.pxTarget = state.pyTarget = 0;
      state.dirty = true;
    },
    setVisible(on) { state.visible = on; state.dirty = true; },
    jump(t) {
      state.t = clamp(t, 0, 3);
      capMix.fill(0); capMix[state.cap] = 1;
      state.dark = state.darkTarget;
      state.px = state.pxTarget = 0; state.py = state.pyTarget = 0;
      state.dirty = true;
    },
    intro(now) { if (!state.reduced) state.introStart = now; state.dirty = true; },
    pulse(k) {
      if (state.reduced) state.holds[k] = true;
      else { state.pulseStart[k] = performance.now(); state.pulses[k] = state.pulseStart[k] + 1000; }
      state.dirty = true;
    },
    release(k) { state.holds[k] = false; blades[k].uniforms.uPulse.value.set(0, 0); state.dirty = true; },
    render, resize,
    capture() { state.dirty = true; render(1 / 60, performance.now()); return canvas.toDataURL('image/png'); },
    inspect() {
      const times = [...timings.slice(0, timingCount)].sort((a, b) => a - b);
      return {
        instance: scene.uuid, pose: POSE_NAMES[weights.indexOf(Math.max(...weights))],
        progress: state.t, weights: [...weights], transition: transitionFactor(state.t),
        view: [...state.view], renderedBounds: [...renderedBounds],
        geometry: 'analytic chamfered blades', draws, compact, low,
        triangles: renderer.info.render.triangles, calls: renderer.info.render.calls,
        cpuMedianMs: times[Math.floor(times.length / 2)] || 0,
      };
    },
    dispose() {
      if (disposed) return; disposed = true;
      blades.forEach(b => { b.mesh.material.dispose(); b.mesh.customDepthMaterial.dispose(); });
      geometry.dispose(); groundGeo.dispose(); brush.dispose();
      shadowMat.dispose(); occluder.material.dispose(); environment.dispose(); renderer.dispose();
    },
  };
}
