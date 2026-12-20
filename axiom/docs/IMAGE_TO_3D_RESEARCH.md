# Photo and video to 3D: research for AXIOM

Research checked against official repositories, inference scripts and licence files on 2026-12-20. This is source inspection, not an AXIOM GPU benchmark. No dependencies, model weights or hosted services were installed or called. No application code changed.

## Recommendation

Start by benchmarking **TripoSR** as a permissively licensed, modest-memory baseline. Compare **Stable Fast 3D** when textured GLB quality is important and its community licence is acceptable. Evaluate **TRELLIS.2** on a separate 24 GB-or-larger NVIDIA worker if the first two do not meet visual quality targets.

For reconstructing the object actually photographed from multiple angles, evaluate **COLMAP + OpenMVS** separately. For interactive inspection of known machinery, continue using a matched reference model with documented components. Generated appearance does not establish product identity, hidden mechanisms, dimensions, revision or assembly procedure.

These are different goals: single-image generation completes unseen geometry using learned assumptions; multi-view reconstruction uses correspondences across actual photographs. Neither automatically produces an engineering assembly.

## Repository comparisons

### 1. TripoSR — preferred first baseline

[Repository and README](https://github.com/VAST-AI-Research/TripoSR), [inference code](https://github.com/VAST-AI-Research/TripoSR/blob/main/run.py), [MIT licence](https://github.com/VAST-AI-Research/TripoSR/blob/main/LICENSE).

Single image to mesh. README reports about 6 GB VRAM with default settings and sub-0.5-second generation on an A100; that is an upstream claim, not end-to-end AXIOM latency. The script supports CPU fallback, OBJ or GLB, background removal, extraction chunking and optional texture baking. Smaller extraction chunks trade speed for memory. Native torchmcubes/CUDA compilation is an installation concern. Its relatively direct pipeline and MIT code/model release make it a useful baseline, without establishing that it will preserve fine mechanical detail.

### 2. Stable Fast 3D — textured GLB candidate

[Repository](https://github.com/Stability-AI/stable-fast-3d), [inference code](https://github.com/Stability-AI/stable-fast-3d/blob/main/run.py), [licence](https://github.com/Stability-AI/stable-fast-3d/blob/main/LICENSE.md).

Single-image meshes with UVs and material predictions. README specifies about 6 GB VRAM, gated Hugging Face weights, and experimental Windows/MPS support. The script exports GLB and exposes texture resolution, remeshing and vertex-count controls. These are useful for a mobile viewer. The Stability Community licence differs from MIT: it includes attribution, commercial registration and revenue-related provisions. It remains an approximation of unseen surfaces.

### 3. TRELLIS.2 — detailed generation on larger hardware

[Repository](https://github.com/microsoft/TRELLIS.2), [example/export code](https://github.com/microsoft/TRELLIS.2/blob/main/example.py), [licence](https://github.com/microsoft/TRELLIS.2/blob/main/LICENSE).

Image-to-3D with PBR material output. Official prerequisites specify Linux and at least 24 GB NVIDIA VRAM. README timings are approximately 3/17/60 seconds for 512/1024/1536 resolutions on H100, not consumer-GPU estimates. Code/model are MIT; dependencies have separate terms. The example exports GLB with one-million-face decimation target and 4096 textures: reduce and validate output for phones. This is a quality-oriented benchmark candidate, not the lowest-resource starting point.

### 4. SPAR3D — useful control over the generated backside

[Repository](https://github.com/Stability-AI/stable-point-aware-3d), [inference script](https://github.com/Stability-AI/stable-point-aware-3d/blob/main/run.py), [licence](https://github.com/Stability-AI/stable-point-aware-3d/blob/main/LICENSE.md).

Adds generated/editable point-cloud conditioning to the SF3D approach. The README's roughly 6 GB figure disagrees with the script's stated 10.5 GB default / roughly 7 GB low-VRAM mode. Treat required memory as unresolved until measured on a pinned revision and configuration. Windows and MPS are experimental. Community-licence terms apply. Worth evaluating if backside editing is valuable; not my first AXIOM integration because it adds workflow and memory uncertainty.

### 5. Hunyuan3D-2.1 — substantial shape/material pipeline

[Repository](https://github.com/Tencent-Hunyuan/Hunyuan3D-2.1), [licence](https://github.com/Tencent-Hunyuan/Hunyuan3D-2.1/blob/main/LICENSE).

Separate shape and texture stages. README states 10 GB for shape, 21 GB for texture and 29 GB combined. Setup includes custom rasterization and rendering components. The current custom community licence has territorial exclusions, including EU, UK and South Korea; do not assume Apache/MIT terms. Capable candidate for an asset-generation service, but hardware and licensing make it a less straightforward default for AXIOM.

### 6. SAM 3D Objects — objects within cluttered photographs

[Repository](https://github.com/facebookresearch/sam-3d-objects), [setup](https://github.com/facebookresearch/sam-3d-objects/blob/main/doc/setup.md), [demo](https://github.com/facebookresearch/sam-3d-objects/blob/main/demo.py), [licence](https://github.com/facebookresearch/sam-3d-objects/blob/main/LICENSE).

Uses an image and object mask; supports shape, appearance and layout reconstruction. Official setup requires Linux and at least 32 GB NVIDIA VRAM, with gated checkpoint access. The basic demo saves Gaussian splats as PLY, so do not assume its default output drops into AXIOM's GLTFLoader. SAM licence terms and dependency terms need review. Interesting for selecting an object in a busy scene; too heavy for the initial low-resource prototype.

### 7. InstantMesh — alternative generated-view pipeline

[Repository](https://github.com/TencentARC/InstantMesh), [inference code](https://github.com/TencentARC/InstantMesh/blob/main/run.py), [licence](https://github.com/TencentARC/InstantMesh/blob/main/LICENSE).

Combines generated views and mesh reconstruction. The inference script uses a diffusion stage with default 75 sampling steps and exports OBJ assets, requiring conversion for AXIOM's GLB path. Repository code is Apache-2.0; inspect the complete checkpoint/dependency licences separately. It is an alternative comparison candidate, but has more stages than the proposed lightweight baseline. Generated views are not additional real observations of the object.

### 8. COLMAP + OpenMVS — multi-photo reconstruction

[COLMAP](https://github.com/colmap/colmap), [capture/reconstruction tutorial](https://colmap.github.io/tutorial.html), [COLMAP licence](https://colmap.github.io/license.html), [OpenMVS](https://github.com/cdcseacave/openMVS), [OpenMVS licence](https://github.com/cdcseacave/openMVS/blob/master/LICENSE).

COLMAP estimates camera poses and scene geometry from overlapping images. OpenMVS turns camera poses and sparse geometry into dense reconstruction and textured meshes. This better matches a deliberate walk-around capture than a single-image generator. Requires capture quality control and mesh conversion/optimization for AXIOM. COLMAP is new-BSD, with independently licensed dependencies; OpenMVS is AGPL-3.0. Reconstruction quality, time and metric scale must be tested; textureless, reflective or obscured surfaces remain difficult.

### 9. gsplat — scene appearance, a separate rendering path

[Repository](https://github.com/nerfstudio-project/gsplat), [trainer](https://github.com/nerfstudio-project/gsplat/blob/main/examples/simple_trainer.py).

Apache-2.0 CUDA Gaussian-splatting library. The trainer accepts COLMAP-style datasets. Useful for exploring captured scenes, but splats are not component-separated meshes. Integrating it would require a splat rendering path and would not supply documented part connections or assembly offsets. Defer unless photorealistic scene exploration becomes a product goal.

## Changes AXIOM would need

Local source inspection found that viewer.html indexes only meshes with `userData.componentId`, and SpatialModelController fails when the reported parts list is empty. A generated GLB generally lacks those catalogue IDs. File-format compatibility alone therefore does not make generation plug-and-play.

Proposed design:

1. Flutter captures an image and lets the user select/crop the object. A multi-view mode would capture a separate guided image set.
2. Serverpod authorizes a private reconstruction job, stores input references and records model/version, settings, provenance and status.
3. A separate Python inference worker processes the job. Keep model initialization warm and queue heavy work; do not run it synchronously inside a normal request.
4. Optimize and validate a self-contained GLB, enforce file/texture/triangle limits, and store the result privately. Resolve authorization again when delivering it.
5. Add a generated-model viewer mode with orbit/reset/zoom that accepts ordinary mesh nodes. Disable catalogue part claims and exploded assembly controls until genuine component mappings exist.
6. Show “AI-generated approximation” or “multi-view reconstruction” provenance. Do not relabel this evidence as a verified equipment model.

Use private job IDs and worker authentication, idempotent submission/retry, cancellation, timeouts and per-account quotas. Explicitly obtain permission before transmitting captures to an external processing service. Existing Gemini, Groq and SerpApi keys do not themselves provide a reconstruction worker.

## Benchmark before choosing

Use the same consented image set for each candidate: a matte textured object, thin mechanical part, shiny phone, package with small text, and an object held in a cluttered scene. Include actual views of each object's back for evaluation, without supplying them to single-image runs.

Record hardware, pinned commit, checkpoint, configuration, cold/warm initialization, preprocessing, inference, mesh/texture export, optimization, peak VRAM, upload/download, and viewer load time separately. Check held-out-view similarity, missing holes/thin parts, text distortion, disconnected geometry, GLB validity, file size and phone interaction. Do not compare H100 headline timings with laptop end-to-end measurements.

Suggested product targets, not measured results: a useful warm preview within 15 seconds, optimized GLB below roughly 10 MB, and smooth interaction on the target phone. Adjust targets after real measurements. A fast but misleading model fails the inspection use case.

No candidate was executed in this research. The next concrete work is a small TripoSR-vs-SF3D benchmark behind an adapter, not integrating every repository or replacing the reference catalogue.
