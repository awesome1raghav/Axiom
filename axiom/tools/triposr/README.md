# AXIOM local TripoSR preview

This worker creates an **AI-generated approximation** for orientation, with no
documented parts, exploded assembly, connections or measurements. The first
version uses vertex colours and a 128-cell extraction grid; it does not bake
high-resolution textures. Maximum output: 100,000 triangles / 8 MB GLB.

The existing catalogue viewer stays separate. Unnamed generated meshes use an
orientation-only mode. Models are private to the signed-in account and session.

## Local setup

Use Python 3.11. This checkout's RTX 5050 is configured in an isolated environment
at `.local/triposr/venv`; PyTorch 2.7.1+cu128 and torchvision 0.22.1+cu128 support
the GPU. Install the remaining pinned packages from `requirements.txt`.
The upstream MIT repository is at `.local/triposr/source`:
https://github.com/VAST-AI-Research/TripoSR

For a fresh checkout, `setup-local.ps1` recreates the environment and pins upstream
source to `107cefdc244c39106fa830359024f6a2f1c78871`. Downloads need several GB of
disk space. `start-local.ps1` then launches the worker. No administrator install,
CUDA toolkit installation or change to system Python packages is required.

The worker adapts scikit-image CPU marching cubes to TripoSR's tensor/axis
convention, avoiding a torchmcubes CUDA/C++ extension build. Neural inference and
density evaluation run on CUDA. This deliberate substitution needs to remain
covered by geometry checks; it is not a claim of identical performance to the
upstream extension.

Run `start-local.ps1` to start the worker hidden on `127.0.0.1:8766`. This is a
local helper, not an automatically installed Windows service. It must be started
again after reboot. Keep Serverpod App Studio open. No Cloud deployment needed.

Model weights download from Hugging Face and background-removal weights download
on first generation. These outbound requests download public weights; input
photographs are processed locally. Model/cache files, private worker token,
generated files and logs stay in ignored `.local/triposr` and `.local/verification`.

Serverpod accepts this worker only in `development`, with a fixed loopback host
and port, using a private bearer token in `.local/triposr/worker.json`. The app
does not upload generation photos when its API hostname is a Cloud hostname.
The deployed app therefore cannot use this PC's worker.

## Use

1. Sign in to local AXIOM in App Studio and open an account-owned inspection
   without an available catalogue model.
2. Open **3D**. Choose a photo or use the session's latest locally held capture.
3. Press **Generate 3D preview**. The first run includes weight loading.
4. When ready, orbit/zoom the generated outside shape. **Reset view** resets it.
5. Reopening restores the latest saved job/model; a missing temporary input photo
   does not prevent reopening the saved model.

The worker runs one inference at a time with one waiting job. Server records
limit each account to 20 jobs; the worker retains metadata for 32 jobs per run.
Failures count toward this initial local limit. There is no job-deletion UI,
GPU-job cancellation, advanced scheduler or automatic worker startup in this
reduced scope. A worker restart loses unfinished jobs; saved Serverpod models
remain in private storage. Retrying a failed generation creates a fresh request;
retry after an uncertain network response reuses its request ID.

## Verification

Use `worker.py --self-test <image>` for real inference. Official chair sample
is in the upstream `examples` folder. This writes a private self-test GLB.
Fixture/API tests do not prove GPU generation; see HANDOFF.md for actual results.

## Attribution

TripoSR code and model: MIT, Tripo AI & Stability AI. Retain the upstream LICENSE
when redistributing. Other Python packages retain their respective licences.
https://github.com/VAST-AI-Research/TripoSR/blob/main/LICENSE
