# AXIOM — Handoff

Static marketing site for a fictional enterprise-technology brand, **AXIOM**. Its signature is a real-time Three.js sculpture called **Continuum**: a brushed-metal ribbon that rises out of the ivory page and folds into an open rounded diamond.

Written 2026-12-18 at the end of a Claude Code session. Read the code before trusting any detail here.

---

## 1. Location, stack, versions

| | |
|---|---|
| Project root | `C:\Users\ragha\Downloads\Yugmora` |
| Version control | **None.** Not a git repository; every change is uncommitted. Suggest `git init` plus a baseline commit before the next upgrade. |
| Stack | Plain HTML + CSS + ES modules. No build step, no package.json, no node_modules. |
| 3D | Three.js **0.169.0**, loaded through an importmap from `https://unpkg.com/three@0.169.0/build/three.module.js` |
| Fonts | Google Fonts: **Archivo** 500/600/800 (display), **Inter** 400/500 (UI) |
| Runtime needs | WebGL2 for 3D (otherwise a static still); network access for unpkg and Google Fonts |
| Tooling seen on the machine | Python (serves the site), Node (syntax checks only), Pillow 13 (used once to encode the WebP stills) |

### Run
```powershell
python -m http.server 5173 --bind 127.0.0.1
```
Then open http://127.0.0.1:5173/. The same command is in `.claude/launch.json` (config name `axiom`).

**Cache busting.** `python -m http.server` sends no no-cache headers, so the browser may serve stale files. When you edit a file, bump its query string:
- `index.html` → `assets/css/site.css?v=13` and `assets/js/main.js?v=10`
- `main.js` → `import('./sculpture.js?v=16')`

---

## 2. Files and responsibilities

| File | Role |
|---|---|
| `index.html` (~210 lines) | All content as real HTML. Contains the stage (fixed background layer: veil, `<picture>` fallback still, `<canvas id="scene">`), header and nav, right-rail section index (`nav.index`), and four sections: `#hero`, `#systems`, `#capabilities`, `#begin` (Contact; holds the form and the footer). Each section has an empty `<div class="slot …" data-slot aria-hidden="true">` that reserves the sculpture's space. |
| `assets/css/site.css` (~1040 lines) | Design tokens, stage, header, buttons and links, type, the four sections, threads row, ledger, form, reveal and mask animations, breakpoints, reduced motion, forced colours. |
| `assets/js/main.js` (~330 lines) | Page choreography: scroll progress, dark-theme switch, nav `aria-current`, reveals, ledger accordion, Connect/Reason/Control threads, form validation, pointer input, measuring the slots, mounting the 3D. |
| `assets/js/sculpture.js` (~890 lines) | Everything 3D: geometry, materials, baked surface relief and shadow, lights, camera solving, render loop. Exports `mountSculpture()`. |
| `assets/img/continuum-wide.webp` (2400×1500), `continuum-compact.webp` (682×1477) | Static fallback stills captured from the live scene (hero, arrival state). |
| `.claude/launch.json` | Preview server config (python http.server, port 5173). |
| `CLAUDE.md` | **Currently 0 bytes on disk** (changed at 23:01; the cause is unknown and it was not emptied deliberately in-session). It used to hold the design rules summarised in §9. Ask the user before restoring it. |

---

## 3. Page structure and design identity

- **Palette:**
  - ivory `#F2F0EB`, near-black `#101010`, graphite `#292929`, gray `#777570`
  - small text `--muted #5F5D59` (meets AA contrast on ivory)
  - brushed silver for the metal
  - the Contact section switches to a dark theme: `html.is-dark`, paper `#0B0B0B`
- **Hero (01):**
  - eyebrow "● Enterprise Intelligence ——"
  - h1 "Complexity. / Mastered." (`.display--hero`, masked line rise)
  - lede "Intelligence built for enterprise.", CTA **Explore** (→ `#systems`), link **Talk to engineering** (→ `#begin`, focuses the email field)
  - threads row `nav.threads` with three links:
    - **Connect** → `#systems`
    - **Reason** → `#capabilities`, opens the Reason item, moves focus to it
    - **Control** → `#capabilities`, opens the **Govern** item, moves focus to it
  - foot "01 / 04 … Continuum"
- **Systems (02):** "Your estate, resolved." and strata list (Record / Motion / Decision). Sculpture on the **left**, copy on the right.
- **Capabilities (03):** "Order, by design." and ledger accordion: **Unify / Reason / Govern** (`button.ledger__btn[data-cap=0|1|2]`, `aria-expanded`, regions `#cap-unify` / `#cap-reason` / `#cap-govern`). Copy left, sculpture **right**.
- **Begin / Contact (04):** dark theme. Sculpture in a slot above the row "Begin." plus the form (`#access-form`, `#email`, `#access-note` with role=status). Footer inside the section.
- **Form:** validation only; it **does not send data anywhere**.

---

## 4. Sculpture: API and geometry (`sculpture.js`)

### API
`mountSculpture(canvas, { compact, reduced, capture })` returns:

| Method | Purpose |
|---|---|
| `setLayout(frames)` | One frame per section: `{ rect:[x0,y0,x1,y1] (viewport px when the section is centred), pitch, yaw (deg), ax, ay (0–1 alignment inside rect) }`. Each frame is solved to a camera that fits the ribbon outline into `rect`. |
| `setProgress(t)` | `t` in [0,3], damped internally (λ 4.6). |
| `setResolve(m)` | Morph 0 = arrival (UNRESOLVED) → 1 = RESOLVED diamond; damped (λ 5). |
| `jump(t, m)` | Snap without damping. |
| `setShift(px)` | Vertical `camera.setViewOffset`, so the image travels with the page (see §5). |
| `setAttach(bool)` | Compact mode: camera snaps to the nearest section's frame, no interpolation. |
| `setPresence(0..1)` | Ribbon alpha and its baked shadow; used to dissolve during compact hand-overs. |
| `setPointer(x, y)` | −1..1, damped small orbit around `ANCHOR`: ±1.8° yaw, ±1.1° pitch. |
| `setDark(bool)` | Damped light change; surface relief fades out; floor runs blend toward black. |
| `setReduced(bool)` | Forces m = 1; no intro, no pointer response, no pulses. |
| `setVisible(bool)` | Pause flag. |
| `intro()` | Arrival effect, about 2.9 s. |
| `pulse(k, screenX?)` | Graphite signal along lower channel k ∈ {0,1,2}, from the given screen x into strand k. |
| `release(k)` | Ends a held pulse (reduced motion only). |
| `resize()` | Recompute renderer size and framing. |
| `capture()` | Returns a PNG data URL; needs `capture: true`. |

### Geometry (all procedural; no imported models)

- **The loop.**
  - The diamond path is a rounded square (`LOOP_H` 1.72, corner `LOOP_R` 0.62) rotated 45°; `DIAMOND(u)` samples it by arc length from the bottom corner.
  - `loopPoint(S, u)` applies the state `S`: tilt, yaw, drift (z-shear along u), sx/sy.
  - Strand frames come from `framesFor()`; the roll (twist) is `rollAt()` and fades to 0 at the base.
- **Three strands (k = 0, 1, 2).**
  - Each strand is the loop offset along its binormal by `(k−1)·(WS+gap)`. The gap widens toward the base (`baseness(u)`) and the strands lift apart there, which forms the layered base folds.
  - Cross-section `PROFILE` is a stadium: width `WS` 0.24, thickness `THICK` 0.05, fully rounded edges.
- **Floor runs.**
  - Each strand gets a Hermite run in (`L_IN` 3.4) and out (`L_OUT` 3.0) that settles from height `YB` to −`SINK` (0.12) below the floor.
  - Run endpoints and tangents are **identical in both states**, which is what keeps the strands aligned with their channels.
- **Morph.**
  - `buildStrands(UNRESOLVED)` becomes the base positions; `buildStrands(RESOLVED)` becomes the single morph target (`morphAttributes.position/normal`).
  - **There are only these two shapes.** Anything not on the A→B line needs new geometry or a vertex shader.
- **Per-vertex attributes:**
  - `aTone`: inner faces of the loop are darker and rougher
  - `aS`: arc length along the strand, used by pulses and the sweep
  - `aStrand`: k
  - `aAO`: fake ambient occlusion by height
  - `aRun`: 0→1 as a run sinks; the fragment colour blends to `uPaper` so the strand dissolves into its channel
- **Material.** One `MeshPhysicalMaterial` (metalness 1, roughness 0.62, brushed CanvasTexture roughness map, anisotropy 0.75, `transparent: true` so presence fades work), patched through `onBeforeCompile` with uniforms `uPulse`, `uPulseAmp`, `uSweep`, `uPaper`, `uPresence`. A single mesh carries all three strands, so per-strand changes must go through `aStrand` in shaders or split the mesh.
- **Surface.**
  - A cove (floor `y=0` curving to wall `z=0`, radius `R_COVE` 1.4), parameterised by surface coordinates (u = x, v = distance along the surface); domain `DOMAIN` u −30..16, v −10..14.
  - Two meshes share the geometry: a depth-only occluder (renderOrder −1), which hides strands below the surface, and a relief shader (transparent, renderOrder 2) that outputs **only alpha light and shadow**, never a colour. That is why the background is always the page.
- **Channels (`buildChannels`).**
  - 3 lower "in" channels (one per strand, ids match k), 3 tributaries, 3 "out" channels to the right, and 3 upper wall channels (`UPPER`) leading toward the top of the ribbon.
  - Only the **sunk part** of each run is carved, so no groove shows beside a raised strand.
  - They are baked **once from the RESOLVED strands** into a height canvas (U-section grooves).
- **Shadow.** Ray-marched from the strands along a soft overhead light into a half-resolution canvas, blurred. Baked once from RESOLVED and does not update with morph or pose.
- **Lights.** Procedural PMREM studio built from ivory boxes plus black flags, hemisphere, key and rim lights. Neutral tone mapping, exposure 1, transparent clear colour.
- **Quality tiers.** `low` when compact, coarse pointer, or fewer than 4 cores: nLoop 230, textures 1024, DPR ≤ 1.75. Otherwise nLoop 380, textures 2048, DPR ≤ 2. **The tier is chosen at mount and does not change on resize.**

---

## 5. Animation and scroll state (`main.js`)

- **Progress.** `measure()` stores each section's centre. `scrollProgress()` returns t ∈ [0,3] by interpolating where the viewport midline falls between centres. It is recomputed on resize, load, `fonts.ready` and a ResizeObserver on `main`.
- **Render loop.** `tick()` (one rAF loop) does all of this each frame:
  - toggles the dark theme with hysteresis (on above 2.55, off below 2.42), updates the theme-color meta, calls `setDark`
  - sets nav and index `aria-current`
  - toggles the header's `is-scrolled`
  - calls `setProgress(t)` and `setResolve(resolveFor(t))`, where `resolveFor` is a smoothstep of t/1.05; reduced motion forces 1
  - calls `placeOnPage(t)`
- **Layout frames.**
  - `layoutFrames()` measures each `[data-slot]` as it would sit with its section centred: shift = (sectionHeight − H)/2.
  - In the wide hero, x0 is pushed right of the h1 text, measured with a Range on each line, plus a gap of max(36px, 3.5vw).
  - Compact trims the slot bottom by up to 36px because the floor folds run forward.
  - Poses are the `POSE.wide` / `POSE.compact` tables; pitch and yaw are in degrees.
- **`placeOnPage(t)`:**
  - **Wide (>900px):** the camera interpolates between frames, slerping rotation and moving position on an arc around `ANCHOR` (never across the chord). `setShift(scrollResidual())` moves the image with the page only beyond the first and last centres.
  - **Compact (≤900px):** `setAttach(true)`; the camera snaps to the nearest section and `setShift(mid − centre[nearest])`, so the ribbon scrolls with its section. `setPresence` dips to 0 at the midpoint between sections (fade window ±0.16).
- **Render on demand.** The scene renders only when a damped value changes, an intro or pulse is running, or something is marked dirty. Hidden tabs pause through `visibilitychange`.
- **Pulses.**
  - Threads fire on mouse hover, `pointerdown` and focus. Repeats within 450 ms are ignored so rapid re-entry doesn't restart the pulse.
  - Ledger buttons fire on hover, focus and open (no screen x, so the pulse starts 5 units up the channel).
  - Duration is clamp(length/7.5, 1.2, 2.2) s. A pulse shows as graphite ink in the groove plus a highlight on the metal.
- **Intro.** Runs once after mount if t < 0.5. The key light lifts from 35% to full while ink blobs travel all channels and a highlight sweeps the strands.
- **Pointer.** Fine pointer plus mouse only; values are passed as −1..1.
- **Reduced motion.**
  - CSS kills animations and transitions; the masks show instantly.
  - JS gives m = 1, no intro, no pointer response; pulses become a static highlight held while hovered or focused.
- **CSS motion language** (shared easing `--ease`):
  - buttons: directional scaleX fill, arrow slide-through, inset-shadow press; the box never moves
  - threads: gradient band and top rule wipe, icon micro-motion
  - links: underline wipe and ↗ nudge
  - nav: underline and contrast
  - ledger: name slides 8px; the sign morphs
  - eyebrow: dot beacon; masked headline rise
- **Debug handle.** `window.__axiom` (the sculpture API) exists **only** with `?capture` in the URL, which also enables `preserveDrawingBuffer`.

---

## 6. Responsive behaviour

| Breakpoint | Behaviour |
|---|---|
| >1180px | Full layout, right-rail index visible |
| ≤1180px | Index hidden; systems and caps copy columns widen |
| ≤900px (compact) | Nav links hidden. Hero becomes one column: content, then slot (`clamp(250px,38svh,440px)`), then meta, threads, foot. Systems and caps: slot on top (`clamp(240px,40svh,440px)`), copy below. Begin slot `clamp(200px,30svh,360px)`. Sculpture attaches to sections as described in §5. |
| ≤560px | Smaller type, restacked strata, ledger and footer; threads 13px with 20px icons, still 64px tall |
| height ≤760px and width >900px | Hero type scales with viewport height |
| forced-colors | Stage hidden, buttons get system borders |

---

## 7. Checks actually performed (in-app browser at 1440×900, 768×1024, 375×812)

**Verified (observed):**
- Hero, Systems, Capabilities and Begin render correctly at all three sizes. Light and dark themes switch at Contact.
- Headline–sculpture clearance at rest in every section. Mid-scroll points t ≈ 0.5, 1.5, 2.5 checked on desktop after the arc-camera fix; the "Fig." captions were moved out of the sculpture's path.
- Mobile hand-over: the ribbon scrolls with its section and dissolves at the midpoint; "Begin." no longer collides on mobile.
- Strands dissolve into their channels; channels continue across the page under the threads row; upper channels appear above the headline.
- Pulses are visible and travel into the ribbon (called directly and through the Reason hover/focus); the arrival intro runs.
- Keyboard: Tab reaches the threads with a visible focus ring. Enter on Reason → `#capabilities`, Reason `aria-expanded="true"`, focus moves to the Reason ledger button.
- Hover fills on `.btn--line` (directional), `.btn--solid` and `.thread`.
- No horizontal overflow (`scrollWidth == clientWidth`) at 375 and 768.
- No console errors on the final build. The only 404s seen were for the WebP files before they existed.
- Fallback still appears when `has-3d` is removed and the canvas hidden. It also covers the CDN load time: on a cold load, `has-3d` was still false after 6 s, then true.
- `setReduced(true)` shows the resolved diamond with clearance in the hero.
- Frame timing in the preview pane: median about 32 ms both idle and while pulses and pointer motion ran. The pane appears capped near 30 fps, so this is **not** a measure of real GPU cost.
- Syntax: `node --check assets/js/main.js` passes; `sculpture.js` passes when copied to `.mjs`.

**Assumed, not verified:**
- Behaviour with the operating system's reduced-motion setting actually on (only the JS path was forced; the CSS `@media (prefers-reduced-motion)` block is untested).
- Performance and thermals on real phones and low-end GPUs; time spent baking surface and shadow at startup.
- Touch tap feedback on a real touch device (only emulated viewports).
- Screen-reader output (the structure was read through the accessibility tree only).
- Safari and Firefox rendering (only the Chromium-based pane was used).
- Fallback alignment on aspect ratios far from 16:10 (the still is cropped to cover and anchored right on wide, top on compact).
- Behaviour after `webglcontextlost` (handler drops back to the still; never triggered).

---

## 8. Known bugs, limitations, unfinished work

- **The sculpture looks too similar across sections.** This is the next task (§10). Sections differ only in camera pose and the single A→B morph, which completes by t ≈ 1.05 and then stays resolved.
- The quality tier and `compact` option are fixed at mount; crossing 900px later changes layout mode but not the geometry or texture tier.
- Relief and shadow are baked once from the RESOLVED shape. A significantly different ribbon pose leaves the shadow and grooves in the wrong place. Any future shape change must re-bake, use dynamic shadows, or keep the floor runs fixed.
- In dark mode the surface relief fades out, so the floor runs end by blending to black rather than into visible channels.
- Upper channels on mobile pass faintly behind the headline's left edge (subtle; judged acceptable, but they do cross lettering).
- Ledger pulses don't use a screen-x origin; in Capabilities the channels sit low and to the right, so those pulses can be only partly visible.
- Arrival intro runs only if the page loads near the top.
- The form is non-functional (no endpoint).
- Three.js and fonts come from CDNs: there is no offline or self-hosted copy and no SRI.
- No automated tests, linter, or build. All validation is manual.
- **Regenerating the fallback stills.** The helper server used in-session lived in a temporary scratchpad and is gone. To recapture:
  1. Load the page with `?capture` at 1600×1000 (wide) or 390×844 (compact).
  2. Wait about 6 s for the intro to finish.
  3. Run `window.__axiom.capture()` to get a PNG data URL, and save it (e.g. via a small local POST endpoint, or by pasting into a converter).
  4. Encode to WebP: wide resized to 2400px wide, compact at native size, quality about 86.
- Screenshots in the Claude preview pane sometimes showed an earlier frame. That is a tool artifact, not a site bug, but it means the first screenshot after a change should be re-taken before you trust it.

---

## 9. Design rules (from the user's former CLAUDE.md; still binding)

- Keep the monochrome palette, typography, materials and premium identity. Every page should feel individually art-directed yet clearly part of the same site. Concise copy, generous spacing.
- Motion on **every** interactive element:
  - give feedback for hover, focus-visible, press, selection, loading and completion
  - related controls share one motion language
  - provide satisfying tap feedback on touch, without relying on hover
- Each page needs one ambitious signature motion moment, plus quieter microinteractions. Don't repeat the same entrance animation everywhere.
- Never delay navigation, hide essential content, shift hit areas, hijack scrolling, or trade readability for an effect.
- Motion must be smooth, interruptible and robust to rapid input. Keyboard access stays intact.
- Provide a refined reduced-motion alternative that keeps all functionality.
- Before calling work done: check desktop and mobile, every interactive state and animation performance; adapt to device capability; keep elegant fallbacks.

---

## 10. Next requested improvement — NOT implemented, NOT fully specified

The user will provide a separate master prompt. Do not start until it arrives; treat this section as orientation only.

**Problem:** the sculpture looks too similar in every section.

**Direction from the user:**
- The ribbon should visibly **open**.
- It should **separate its three ribbons**.
- It should **respond differently to Unify / Reason / Govern**.
- It should **reassemble for Contact**.
- Preserve the ivory–black–silver identity, realistic materials, accessibility (including reduced motion and keyboard) and text clearance at every viewport and animation state.

**Technical facts that will constrain any design** (observations from the code, not decisions):
- Shapes come from two baked states (UNRESOLVED/RESOLVED) blended by one morph target. New per-section states need either more morph targets (`morphAttributes` arrays and `morphTargetInfluences`) or vertex-shader deformation. Rebuilding geometry per frame would be costly.
- All three strands are one mesh. Strand-specific motion is possible in a vertex shader via `aStrand`, or by splitting into three meshes, which also affects the presence fade and transparency sorting.
- Channels and shadow are baked from RESOLVED. Keeping the floor-run endpoints fixed (they are shared today) preserves channel continuity even if the loop parts move. The shadow will drift unless it is re-baked, blended between several bakes, or made dynamic.
- The camera fitting uses the `outline` point set (both states). New shapes must be added to it, or clearance guarantees break.
- Scroll state is a single `t`; Unify/Reason/Govern state comes from ledger `aria-expanded` and `pulse(k)`. Any per-capability sculpture response needs a new API (for example a focus or selection setter) wired in `setupLedger()` / `setupThreads()`.
- Reduced motion currently forces m = 1; a new design must define composed resting states.
- Regenerate the fallback stills if the hero appearance changes.

---

## 11. Validation commands

```powershell
# serve (from project root)
python -m http.server 5173 --bind 127.0.0.1

# syntax checks
node --check assets/js/main.js
Copy-Item assets/js/sculpture.js $env:TEMP\sculpture-check.mjs; node --check $env:TEMP\sculpture-check.mjs

# confirm no git yet / start one before editing
git status
```

Manual checklist:
- Load at 1440×900, 768×1024 and 375×812.
- Scroll through all four sections and the midpoints between them; check text clearance and the dark switch.
- Hover, focus and press every control; Tab through the page; Enter on Connect, Reason and Control.
- Check the console for errors and confirm no horizontal overflow (`document.documentElement.scrollWidth === document.documentElement.clientWidth`).
- With the OS reduced-motion setting on, check the resting states.
- Remove `has-3d` to view the fallback.
- Bump the `?v=` strings after editing (§1).
