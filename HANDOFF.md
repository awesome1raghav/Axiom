# AXIOM release handoff — current deployment candidate

## Published release (2026-12-20)

**GitHub main:** `7e19cbf419402c9c5b1be180b5973d15ec050377` (includes previously local commits `380b321`, `410fda4`, `b9a44ef`). Normal fast-forward push; no force-push. **Cloud project:** `axiomla`. **Deployment:** `e3bc9255-f0f2-49e2-976d-cb17e30cc1a9`. Cloud build and rollout succeeded. Public site: https://axiomla.serverpod.space/.

Cloud startup reported `applyMigrations: true` and applied `20261219231552487-workspace_packages` and `20261220003403238-local_reconstruction`. This release publishes shared package evidence, sample catalogue 3D viewer, voice tools and the local-generation UI/backend. **TripoSR inference still runs only on this PC. Cloud disables generation uploads and has no GPU worker.** No Cloud GPU provisioned or private local photographs uploaded.

Public checks passed: Web/config HTTP 200, correct HTTPS Cloud API, exact served JavaScript SHA-256 match to the release bundle, sample TA-1 GLB HTTP 200 with valid header, viewer HTML HTTP 200 with generated-mesh mode, database-backed `access.status=true`, and HTTP 401 for anonymous `workspaces.mine`, `package.list`, `lots.expiryOrder`, `reconstruction.latest` and `providerConnection.status`.

Uploaded archive reviewed: 265 entries, both migrations present, no local environment/weights/test-account files/passwords/private captures/worker token found. Evidence remains ignored in `.local/verification/`: `axiom-publish-7e19cbf.log`, `publish-axiom-archive-check.json`, `publish-axiom-runtime.json`, `publish-axiom-smoke.json`.

The user explicitly accepted publishing before manual tests. **Not verified:** signed-in Cloud workflows, real phone OCR/camera/3D interaction, multi-user UI streaming, real Gemini speech/tool selection, or a user's photo through the signed-in reconstruction UI. Prior automated results: 192 Flutter tests, 78 backend tests; actual local chair generation measured separately. The implementation gaps listed below remain. Earlier “local only/not deployed” sections describe the earlier development state and are superseded by this publication record for code availability, not for verification claims.

## Publication requested (2026-12-20)

User now explicitly authorized committing/pushing and deploying this current build despite pending manual tests; this supersedes earlier local-only publication instructions. Target remains GitHub `main` and existing Serverpod Cloud `axiomla`. Real provider keys, private captures, GPU weights/environment and worker token stay excluded. The Python reconstruction worker remains local only; the Cloud app disables generation uploads and explains that a local signed-in server is required. Do not describe Cloud 3D generation as working. Existing pending phone, OCR, Gemini and signed-in reconstruction checks remain pending. Release result and commit will be recorded here after rollout.

## Local TripoSR integration (2026-12-20; uncommitted, not deployed)

User authorized the reduced single-model scope because time is limited. Installed TripoSR only; no SF3D comparison, Cloud hosting, paid service or real Gemini/Groq/SerpApi calls. Photos go only through the development server and authenticated loopback worker. The Flutter UI refuses generation uploads to a Cloud API hostname; the Serverpod worker adapter is disabled outside development.

- GPU verified: NVIDIA RTX 5050 Laptop, 8151 MiB, driver 592.82. Isolated Python 3.11 environment at `.local/triposr/venv`, PyTorch 2.7.1+cu128 / torchvision 0.22.1+cu128. Source `.local/triposr/source` is official TripoSR commit `107cefdc244c39106fa830359024f6a2f1c78871`. All weights, environment files, token, logs and generated models are ignored by Git.
- Actual inference passed on the upstream chair sample. Preview settings: GPU neural inference, CPU scikit-image marching cubes adapter, extraction resolution 128, vertex colours. No native CUDA extension compilation. Result: 20,468 triangles, 10,232 vertices, 410,344-byte GLB, finite bounds and vertex colours. These checks do not establish reconstruction fidelity for arbitrary objects.
- First self-test including weight downloads/loading: 173.39 s. Persistent HTTP worker first job after cached downloads: 19.11 s compute / 20.19 s round trip. Warm second job: **2.69 s compute / 4.09 s round trip**, peak PyTorch GPU allocation 1869 MB. Sample-specific measurements, not a guarantee for user photos. Evidence: `.local/verification/triposr-worker-smoke.json` and `triposr-real-generation.log`.
- Worker runs hidden on `127.0.0.1:8766`, authenticated using ignored `.local/triposr/worker.json`; unauthenticated health returns 401. One running + one queued inference; bounded metadata and model size. Launcher: `axiom/tools/triposr/start-local.ps1`; reproducible setup: `setup-local.ps1`. It is running now but is not an automatic startup service.
- Server: `ReconstructionEndpoint` start/latest/status/model, sign-in required, session logging disabled. Private account+session ownership, unique owner+request ID, input digest conflict checks, 7 MB photo limit, 20 jobs/account, 15-minute timeout, private saved GLB storage, 100k triangle / 8 MB output limits. No image bodies or model bytes in custom database rows. Lost responses replay a request; confirmed failures allow a fresh request. Cloud cannot access this worker.
- Migration `20261220003403238-local_reconstruction`: additive `axiom_reconstruction_job` table, created/applied locally through Serverpod MCP. No Cloud migration applied. Generated APIs include both `reconstruction` and existing `workspaces`; App Studio's watcher can temporarily omit endpoints while source is half-written, so regenerate after edits settle and inspect protocol.yaml before testing.
- App: 3D tab for sessions without a catalogue model shows **AI-generated approximation**. Choose a photo or use the latest cached session capture, press **Generate 3D preview**, poll progress, reopen latest saved model. Account change destroys private UI state. Generated unnamed meshes can orbit/zoom/reset; catalogue selection, connections, explode and measurement claims are disabled. Existing TA-1 reference viewer remains separate.
- Verification: **78 backend tests** passed, including authenticated ownership, duplicate/conflict behavior, private retrieval, invalid input and loopback transport. **192 app tests** passed, including generated unnamed-mesh behavior and the updated no-reference journey. Web release build passed. Analysis reports existing style notices only (two backend, five Flutter). Recent 25 server log entries had no failed operations. No real AI provider keys used.
- Still pending: actual signed-in app → Serverpod → worker → rendered model with a user photo. The ignored old local throwaway account's credentials were rejected (`invalidCredentials`); no password reset or bypass attempted. Worker HTTP and GPU generation passed separately; API ownership/storage tests use test authentication. App Studio DTD remains `{}` after hot restart, so no live driver/browser rendering is claimed. Restart the Flutter preview in App Studio, sign in to local AXIOM, then test a new no-reference account session's 3D tab. No phone verification.
- Reduced-scope limitations: no GPU cancellation, deletion UI, automatic worker startup, textured UV baking or semantic part segmentation. Failed jobs count toward the initial local 20-job quota. Worker restart loses unfinished jobs; persisted private model bytes remain. No integration commit, push or deployment performed in this phase.

Usage and setup: `axiom/tools/triposr/README.md`. Research retained in `axiom/docs/IMAGE_TO_3D_RESEARCH.md`.

Final local serving check: rebuilt and staged `axiom_server/web/app`, MCP hot restart succeeded, Web HTTP 200 and served JavaScript hash matches the final staged bundle; anonymous `reconstruction.latest` returns 401. The final build succeeded after the preview retry changes. The warm worker remains running. These are local release checks, not a signed-in rendered-model demonstration.

## Local review of steps 2–4 (2026-12-20)

User requested local commits only: **do not push, deploy, change Cloud configuration or use real provider keys**. The live release remains step 1 (`a04aa33`); the work below is local. Steps 2–4 and the session-loading fix are committed together as `380b321` because they share generated API and dependency files. The user's edited Step 2 prompt is separate commit `410fda4`. Both are local on `codex/publish-axiom`, not pushed.

Review fixes:
- Session lookup failures no longer automatically retry indefinitely. Missing deep links show a signed-out/not-found explanation, Back to sessions and Sign in / Try again. Tests exercise these states and explicit retry.
- Renamed the workspace endpoint file to `workspaces_endpoint.dart` to match `WorkspacesEndpoint`. Regeneration otherwise silently dropped `workspaces` from the client and server. Regenerated APIs now include it; generated code was not hand-edited.
- Added row locks to single-use invitation redemption, date review and crop attachment. Crop attachment cannot overwrite a concurrent review using a stale row. Multi-process contention still needs a dedicated stress check.
- Shared package page state is recreated on account change, clearing cached workspace names, invitations and drafts. Added a sign-out privacy regression. Late camera/save callbacks now check that the page is still mounted.
- Malformed part-tool arguments return an error rather than throwing a cast exception.

Verification: 70 backend tests passed; **191 app tests passed**. Web release build succeeded. Backend analysis has two string-interpolation style notices; Flutter has five pre-existing style notices, no errors. Local passwords, App Studio credentials, private verification files and rebuilt `axiom_server/web/app` are ignored and untracked. The credential scan found no matches in the proposed source changes. Plugin registrant sources and generated Serverpod APIs are required source files and are included.

Architecture gaps retained explicitly: the shared package form currently accepts barcode text instead of receiving a scan directly; edited OCR text is saved as manual text without separately retaining the original OCR output; saved crop bytes have a member-authorized read endpoint, but cards currently only show that a crop is stored and do not reopen the image. These are implementation gaps, not completed acceptance checks. The GLB is an authored sample, not licensed CAD or proof of a real machine's revision.

Still unverified: real ML Kit recognition and camera picker on a phone; crop upload through the UI; two live account browsers receiving workspace updates; native WebView touch picking/offline handling; real Gemini recognition, tool choice, spoken output, push-to-talk and latency; and Cloud acceptance for steps 2–4. No real provider calls were made during this review. App Studio hot restart returned success, but the Flutter DTD is empty and recent logs retain the earlier dev-compiler crash, so no new preview interaction is claimed. Restart the Flutter preview in App Studio before manual checks; the runner was not stopped.

Release review: inspected the step 1 models, resolver, ownership checks, duplicate request handling, scanner integration and additive migration. Re-ran **169 Flutter tests and 45 backend tests**, all passed. Backend analysis is clean; Flutter reports five existing style notices and no errors. Local test-account details remain only in ignored `.local/verification/`; passwords and App Studio credentials are excluded from Git. Corrected the claim that a barcode prefix guarantees a fixture cannot collide with a real product; demo records remain explicitly labelled. Step 2 (shared workspaces and printed-date evidence) is now implemented locally, committed locally as `380b321` and not published; see the step 2 section below. Cloud publication succeeded; authenticated camera-driven acceptance checks remain pending as detailed below.

## Step 4: push-to-talk voice tools (local only; commit `380b321`, not published)

**Status (2026-12-20):** implemented and checked with automated tests and a local UI check. **No live Gemini speech was tested:** no real key was used, as the user previously chose to skip live-provider tests. Committed locally as `380b321`; not deployed, no database change.

- **Server:** new `LotsEndpoint` (`lots.expiryOrder(gtin?)`, sign-in required; `lib/src/endpoints/lots_endpoint.dart`), with wire models `LotExpiryAnswer` and `LotExpiryEntry` (`lib/src/models/voice/`).
  - Without a GTIN it uses the caller's most recently scanned product (step 1 observations).
  - It orders registry lots (marked demo where they are) plus package dates that a member of one of the caller's workspaces **confirmed** (step 2). Pending reviews, other people's workspaces and manufacturing dates are excluded.
  - Month-only dates sort from the 1st, and an order involving one in the same month is called uncertain.
  - It returns a fixed `statement` that always ends by saying these are stored records, not proof of what the user holds.
- **App:** `core/voice/session_voice_tools.dart` declares two Gemini Live function tools and handles them.
  - `which_lot_expires_first` calls the server and returns its statement, which the instruction says to read word for word; the model never computes dates.
  - `show_part_connections` resolves a part by ID or name (or "this" means the selected part), selects it, switches to the **3D** tab (which highlights documented `connectsTo` links), and returns connections and sources from the catalogue.
  - `LiveVoiceSession.endUserTurn()` sends `realtimeInput.audioStreamEnd` on button release.
- **UI:** `features/workspace/session_voice_bar.dart` sits under the tab switch in identified sessions.
  - **Start voice** connects using the same credential path as live guidance: a server token from the saved or server Gemini key, or the development key.
  - Then **Hold to talk**: the microphone is muted except while held, and pressing it interrupts any speech in progress.
  - It shows what was heard and spoken. Lot answers also appear on screen as **STORED LOT RECORDS**, with each entry, its source and any issues. A part request shows "Showing … in 3D".

Automated checks:
- **70 server tests**, including 6 new: nothing scanned; demo lots in order from the last scan; member-confirmed package dates included and pending ones excluded; outsider workspaces excluded; month-precision uncertainty; unknown and unreadable product numbers.
- **187 Flutter tests**, including 6 new: verbatim lot statement and on-screen record; sign-in and server failures; coupling → Drive shaft with sources; "this" uses the selected part; unknown parts refused; instruction content; push-to-talk sends no audio while muted and ends the turn on release; a model tool call round-trips through the session. These use fakes and do not prove Gemini picks the tools for real speech.
- The journey test briefly failed because the full-height idle bar pushed content off screen; the idle bar is now one compact row.

Local browser check (signed out, sample TA-1 session): the compact voice bar appears under the tabs and the 3D model still renders below it. Signed-out `lots.expiryOrder` returns HTTP 401. **Start voice was not pressed** (it would use a real key).

**Not verified:** real Gemini Live recognition, tool choice and spoken answers; microphone push-to-talk on a phone; latency.

The previously reported endless session spinner is fixed by the local review above.

## Step 3: 3D reference model with explode and connections (local only; commit `380b321`, not published)

**Status (2026-12-20):** implemented and checked in the local web build against the local server. Committed locally as `380b321`; not deployed. No database change.

- **Model:** `axiom_flutter/assets/models/ta1-rev-a.glb` (28 KB) is a simplified model of the sample Training Assembly TA-1, revision A.
  - It was authored for AXIOM from the catalogue description by `axiom/tools/models/make_ta1_glb.py`, which is deterministic (rerunning it gives identical bytes). There is no third-party content, and it is not CAD.
  - Each mesh node is named with its catalogue component ID and carries its authored exploded offset in `extras.explode`. `asset.extras.modelVersion` is `ta1-rev-a-1`.
- **Catalogue:** server `inspection_catalog_data.dart` and the signed-out fixtures now mark TA-1 `complete`, with `modelAsset: assets/models/ta1-rev-a.glb` and `modelNodeName` on each of the five parts. Connections and sources still come only from the catalogue's documented relations and sources, never from the geometry.
- **Viewer:** `assets/viewer/viewer.html` uses Three.js 0.169.0 (`GLTFLoader`, `OrbitControls`). It loads the same pinned CDN build as the website, so the first view needs internet; the model itself is bundled.
  - Host: an iframe on web (`core/spatial/model_viewer_host_web.dart`; only messages from that iframe are accepted) and `webview_flutter` on Android/iOS (`model_viewer_host_io.dart`). Desktop builds say the viewer is unavailable.
  - Dart sends the GLB bytes to the page, so no file URLs are needed on phones. The page reports `ready`, `loaded` (node names, model version), `tap` and `error`. A 15 s timeout reports an unreachable library instead of spinning.
- **Controller:** `core/spatial/spatial_model_controller.dart`. A part is selectable in 3D only if the loaded file has a node matching the catalogue's `modelNodeName`. Catalogue parts missing from the model are listed. Taps on unknown nodes or empty space open nothing. The highlight shows documented `connectsTo` relations in both directions.
- **UI:** in a session's **3D** tab, `features/workspace/spatial_model_panel.dart`:
  - Orbit and zoom; **Explode parts** / **Assemble**; **Reset view**.
  - Tapping a part selects it everywhere and opens the existing part sheet (relations and sources from the server). The part turns blue and its documented connections amber, with a caption saying so.
  - Without a confirmed revision, a caution says the rev A model is for orientation only. A model credit says it is simplified and not for measurements. Load failures show **Try again**.

Automated checks: **181 Flutter tests**, including 5 new:
- The committed GLB's nodes match every TA-1 catalogue part and have non-zero explode offsets.
- `ready` sends the model, and `loaded` is checked against the catalogue.
- Selecting the coupling highlights only the shaft.
- Unknown and empty taps are ignored.
- Viewer errors, a missing file and an unsupported host are reported.

One screen test was updated: TA-1 now reads "Reference complete". **64 server tests** pass.

Local browser check (web release bundle on `:8082`, signed-in test account):
- Library → TA-1 shows "Reference complete"; opened a session; in the **3D** tab the GLB rendered with the revision caution.
- **Explode parts** separated all five parts along their authored offsets.
- Tapping the coupling in the exploded view opened its record: "Connects to · Drive shaft", source "Training Assembly TA-1 — assembly drawing (sample)", unverified, rev A.
- After closing the sheet, the coupling was blue, the shaft amber and the other parts faded, and the composer read "About coupling".
- No browser console errors; no server errors.

**Not verified:** Android/iOS WebView rendering and touch picking, offline behaviour on a device, and anything on Cloud.

## Step 2: shared workspaces and printed-date evidence (local only; commit `380b321`, not published)

**Status (2026-12-20):** implemented and checked against the local server and database. Committed locally as `380b321`; not deployed, no Cloud migration. Scope: `axiom/docs/STEP_2_IMPLEMENTATION_PROMPT.md`.

- **Models** (`axiom_server/lib/src/models/workspace/`):
  - `Workspace`.
  - Server-only `WorkspaceMember` (owner/member, unique workspace+user).
  - Server-only `WorkspaceInvite` (single use, 48 h, only a SHA-256 hash of the 10-character code is stored).
  - `PackageObservation`: workspace, app-generated package ID (unique per workspace), author, capture/receipt times, barcode/GTIN/lot (barcode only), barcode date, original printed text, source `ocr`/`manual`/`barcode_only`, OCR engine, all `DateCandidate`s, server proposal (kind, precision), issues, `pending_review`/`confirmed`, confirmed kind/date/precision, reviewer, version, private crop path.
  - `WorkspaceEvent` for the stream, and the `WorkspaceFailure` exception.
- **Migration** `20261219231552487-workspace_packages`: additive only (four tables plus indexes). Created and applied locally through the MCP tools.
- **Endpoints:**
  - `workspaces`: create, mine, createInvite (owner only), join, removeMember.
  - `package`: submitDateObservation, reviewDateObservation, uploadCrop, readCrop, list, watch.
  - Every call checks membership on the server. A non-member gets `not_found`, so cannot tell whether a workspace exists. Personal sessions and step 1 scan observations are unchanged and stay owner-private.
  - The endpoint class is `WorkspacesEndpoint` in `workspaces_endpoint.dart`; the matching filename is necessary for reliable API generation.
- **Dates** (`lib/src/scan/printed_date.dart`):
  - Kinds come from cues: EXP/EXPIRY → expiry; USE BY → use_by; BEST BEFORE/BBE/BB → best_before; MFG/MFD/PROD/PKD → manufactured. A cue on the line above also counts. No cue → `unknown`, never proposed.
  - Formats: year-first, day+month-name, month-name+year, numeric d/m/y, and m/y.
  - `03/04/2027` keeps both readings and gets no value.
  - Month/year stays month precision. Impossible dates (31/04, 29/02 outside leap years) are dropped.
  - The proposal is made only when there is one unambiguous use date.
  - Barcode, registry and printed dates that disagree are all kept, with an issue for each.
  - Nothing is confirmed without `reviewDateObservation`, which needs the current version: a stale edit is refused, and a repeated identical review is harmless. Confirming never changes product-wide or lot-wide data.
- **Retries:** a retry with the same package ID returns the stored record. The same ID with different evidence or a different author is refused. Two packages with the same GTIN stay separate.
- **Crops:** stored with `session.storage` in the existing **private** storage (database-backed fallback locally). JPEG/PNG/WebP only, checked by magic bytes, at most 2 MB. Author only, once. Members read through `readCrop`. No base64 in rows; no public URL.
- **Stream:** `package.watch` checks membership when you subscribe and again before every event. A removed member receives `revoked` and the stream ends.
- **App:**
  - **Home → Shared packages** (`/shared`, `features/shared/shared_evidence_page.dart`): create or join a workspace; the owner creates a join code and hands it over in person (AXIOM sends nothing).
  - **New package** starts a fresh package ID. Optional barcode and format; **Take a close-up of the date** (image_picker); printed text.
  - **Save for review**: retrying keeps the same ID, and the photo is attached at most once.
  - A live evidence list where each card shows the original text, proposal, issues and lot as "unknown" when the barcode has none, with **I checked the package — confirm this date** / **Correct the confirmed date**.
  - Text recognition is behind `core/ocr/text_recognizer.dart`. On Android/iOS it uses Google ML Kit on-device Latin recognition (`google_mlkit_text_recognition`). In the browser and on desktop it plainly says recognition is unavailable and asks for the date to be typed. Recognised text is recorded as `ocr` only while unedited.

Automated checks (not device evidence):

- **64 server tests**, including 19 new.
  - Date rules: cues, ambiguity, month precision, month names, leap days, MFG vs EXP, line-above cue, conflicting expiries, reviewed-date validation.
  - Acceptance: one GTIN, two packages, two different confirmed dates; both visible to a second member, refused for a third account (list, review, submit).
  - Retry replay and conflicts; duplicate and stale reviews.
  - Ambiguous, partial and missing dates; barcode/registry/printed conflicts.
  - Crop rules (author-only, type check, member read, outsider refused); owner-only single-use invites; member removal.
  - The member stream delivers events; outsiders are refused.
  - Personal scans stay private.
- **176 Flutter tests**, including 7 new: retry reuses the package ID, New package makes a new ID, photo upload retried without resubmitting, OCR-vs-manual source, stale review reloads, live upsert and revoke, honest unsupported recogniser. Analysis is clean for all new code.

Local browser check (web release bundle on `:8082`, real local server and database, local test account):

- Signed out: a sign-in prompt.
- Created a workspace and a single-use join code.
- Saved demo EAN `2001234000017` with typed `USE BY 03/04/2027`: product resolved, lot "unknown", both readings flagged, no date proposed.
- Confirmed as Use by 2027-04-03: the card turned CONFIRMED, and the original text and the ambiguity note stayed.
- No server errors.

**Not verified:**

- ML Kit recognition on a real phone.
- The camera picker on a device.
- Crop upload from the UI. The server path is covered by tests.
- Two live browsers watching the same workspace. Covered by the integration stream test only.
- Anything on Cloud.

Note: during development App Studio's Flutter dev compiler crashed on a half-written file. Hot restarts after that did not reload the app; restart the Flutter app in App Studio before using its preview. The staged release bundle in `axiom_server/web/app` is current.

Before publishing step 2: Cloud applies the new migration on deploy. The private storage uses the database fallback unless a Cloud bucket is configured. Then run the phone checks in `axiom/DEPLOYMENT.md` (Step 2 section).

## Step 1 of the architecture plan: scan to Serverpod (published; Cloud acceptance checks pending)

**Status (2026-12-20):** published commit `a04aa33` to https://axiomla.serverpod.space/ in deployment `0c0df50a-ebe2-4f0d-91ff-0ee6bdeda65e`. Cloud build and rollout succeeded with migration `20261219220806248-scan_registry` included. Public checks passed: HTTP 200, correct Cloud API URL, exact JavaScript bundle hash match, working database-backed API, and HTTP 401 for unsigned-in resolve/confirm calls. The production browser restored the signed-in app account and opened the live scanner. Signed-in camera-driven scan resolution, duplicate handling and confirmation are pending the user presenting a demo code; those behaviors passed local automated and synthetic-camera checks. No real-phone success is claimed.

What exists now:

- **Models** (`axiom_server/lib/src/models/scan/`): `ScanProduct` (one GTIN, stored as 14 digits with leading zeros), `ProductLot` (many lots per GTIN; date-only `YYYY-MM-DD` expiry/best-before), `EquipmentRecord` (found by its QR/label payload), server-only `ScanObservation` (owner, client request ID, raw payload, what was read, links, `pending_review`/`confirmed`), plus wire types `ScanResolution`, `ScanEvidence` and the `ScanFailure` exception.
- **Migration** `20261219220806248-scan_registry`, created and applied locally through the Serverpod MCP tools. It only adds four tables and their indexes (unique GTIN, unique GTIN+lot, unique label, unique owner+request ID).
- **Endpoint** `ScanEndpoint` (`requireLogin`): `resolveScan(requestId, rawPayload, format, scannedAt)` and `confirmObservation(observationId)`. The server re-reads every payload itself with `lib/src/scan/gs1.dart`, which is a byte-identical copy of the app's `core/live/gs1.dart` (a server test fails if they drift). Retail EAN/UPC never yields a lot or date. Invalid codes are stored as evidence but yield nothing and cannot be confirmed. Results list evidence with provenance (`barcode`, `registry`, `demo_registry`) and plain "not known" statements. A code/registry expiry disagreement is reported as an issue. Date status (`expired`/`today`/`upcoming`) is judged on the UTC date at receipt.
- **Idempotency and ownership:** the app generates one random request ID per scan and reuses it on every retry. The same owner + ID returns the stored result (`replayed: true`); the same ID with a different payload is refused (`conflict`). IDs are scoped per account; another account can neither read nor confirm an observation (`not_found`). Concurrent duplicates are settled by the unique index. 2000 observations per account cap.
- **Demo seed** (inserted on first scan, idempotent; labelled demo everywhere): product GTIN `02001234000017` (EAN-13 `2001234000017`, synthetic demo identifier; its prefix does not guarantee global uniqueness) with lots `DEMO-A1` (exp 2027-03-31) and `DEMO-B2` (exp 2027-09-30); equipment label `AXIOM:EQ:TA1-DEMO-001` → library reference `ref-ta1`.
- **App:** `core/scan/scan_lookup.dart` (one shared, per-account duplicate guard for the app run; retries 2 s / 5 s / 15 s with the same request ID, then a Retry button; signed-out codes are held locally and sent after sign-in; refused codes are not retried; confirmation only via an explicit call). `features/scan/scan_result_card.dart` shows the server answer under the reading, visibly separate from the on-camera label (LOCAL READING · CHECKING / SERVER UNREACHABLE / LOCAL READING ONLY / SERVER RESULT · AWAITING YOUR REVIEW / CONFIRMED BY YOU). Equipment shows **Continue to …** only after **I checked this — confirm observation**; continuing creates an account session with the reference and a user-confirmed evidence item.
- **Printable test codes:** `axiom/docs/demo-scan-codes.png` (6 codes: retail demo, lot A, lot B, equipment, unknown UPC, invalid check digit). Codes 2–4 are Code 128 carrying bracketed GS1 text or the label text; a production GS1-128 label with FNC1 is handled by the same rules but was not physically tested.

Automated checks (not device evidence): server analysis clean; **45 server tests** passed, including 26 new (GS1 copy identity, retail vs GS1, leading zeros, leap/day-00/month/century date boundaries, expiry-today boundary, duplicate replay, request-ID reuse conflict, malformed requests, invalid code, unknown product, same GTIN two lots, registry mismatch, unregistered lot, equipment, explicit owner-only confirmation, cross-account isolation). **169 Flutter tests** passed, including 11 new (one request per code under repeated detections, retry keeps the request ID, retry limit then manual Retry, signed-out hold then send, refused not retried, no confirmation without the explicit call, invalid not confirmable, shared guard, card states, equipment continue only after confirmation). Flutter analysis has only pre-existing style notices.

Local browser check (synthetic camera feed, real decoder, real local server and database, a throwaway local test account): signed out → local label only, zero scan requests; signed in → demo EAN resolved with both lots and explicit unknown lot/expiry; ~10 s of continuous detection → exactly one request; lot A and lot B resolved to different registered expiries; confirmations sent only on button presses; equipment continued into a saved TA-1 session only after confirmation; with scan requests blocked → "SERVER UNREACHABLE", local label kept, Retry then resolved the unknown UPC as `00036000291452`. Server log showed no errors. **Not verified:** a physical phone camera, a printed or real GS1-128 label, and the full signed-in scan/confirmation sequence on Cloud. Cloud publication and public endpoint/access checks have since passed as recorded above.

Remaining checks: present a demo code to the signed-in production scanner to verify Cloud resolution, duplicate handling and explicit confirmation, then run the physical-phone steps in `axiom/DEPLOYMENT.md`. Step 2 is implemented locally; see below.


**Secure persistence is live:** published commit `3409ef2` in Cloud deployment `e7d60b7e-0df8-4066-9f92-7650fedfad87`. Build and rollout succeeded. Public checks passed: Web HTTP 200, exact JavaScript bundle hash match, correct HTTPS API configuration, database-backed `access.status=true`, and anonymous `providerConnection.status` rejected with HTTP 401. Local server also remains available. Evidence: `.local/verification/vault-cloud-smoke.json`. User must sign in to an AXIOM app account and connect each key once; prior browser-memory keys cannot be recovered after refresh. No real user provider credentials were used for these checks.

Secure connection persistence update: Gemini, Groq and SerpApi can now be saved to an authenticated AXIOM account. The new server-only `StoredProviderKey` table stores AES-256-GCM ciphertext via the established `cryptography` package, bound to account and provider using authenticated data. The independent `providerVaultKey` is a 32-byte base64 Serverpod password; local and Cloud values were independently generated and never printed or committed. Account endpoints disable session logging, verify keys before saving, return metadata only, enforce authentication and ownership, and support replacement/deletion and text-provider selection. All empty-key answer/search requests resolve the account's key server-side; Live issues an ephemeral token from the saved Gemini key. Flutter restores metadata after sign-in/reopen, clears state on sign-out/account change, ignores late restores, and exposes retry on restore failure. No provider keys are saved to browser storage. Existing memory-only connections need a one-time re-entry after signing in.

Migration `20261219214332470-provider_vault` adds only the credential table and unique account/provider index; generated through Serverpod MCP and applied locally. Full suites passed **158 Flutter tests and 19 backend tests**; final Settings/saved-connection/routing checks passed another 23 focused tests after the last wording and disposal changes. Changed Flutter code and server analysis are clean. Tests cover re-opening, selected provider, sign-out/late restore, failed deletion, metadata-only routing, encrypted database storage, account isolation, deletion, replacement, and refused anonymous access. Provider validation used fixtures; no real user credentials were entered by the agent. Deployment verification must confirm the new Cloud release before claiming this is live.

Photo-provider and Evidence fixes: connecting Groq previously made it active for both text and photo requests, even with a Gemini key present. Photo questions now route to Gemini independently; text uses the selected configured provider and SerpApi remains search-only. Signed-in callers may use the server-managed Gemini connection. The photo note describes a pending attachment rather than claiming successful transmission. Settings distinguishes text and photo routing. Failed questions have explicit retry controls. The Evidence view fixes the missing web-reference header, makes source URLs openable (with copy fallback on failure), includes web references in the Reference filter, reports filtered record counts, and removes repeated identity warnings while retaining one clear caveat. Product listings outrank social reviews in provisional suggestions; no identity guarantee is implied. Full Flutter regression suite passed **153 tests**, including three-provider routing and an Evidence screen regression. Provider tests use fixtures, not real API keys.

Reference approval update: visual-search results now automatically select a provisional web reference (preferring non-accessory titles over cases/covers when available). The screen waits for **Approve reference and continue**, with manual alternatives and skip preserved. Approval saves the listing title and source URL as user-approved, unverified evidence; it does not invent a catalogue entry, a 3D model, object identity, or revision verification. Search still begins with the explicit photo-sharing action. Three new tests cover ranking/unsafe URLs and the actual search-to-approval widget flow; the full Flutter suite passed 149 tests. Updated code analysis reports no errors; existing live-screen style notices are unrelated. Real SerpApi requests were not made in these fixture tests.

**Cloud update:** At the user's explicit request, published the current demo to the existing **axiomla** project. Deployment `661b50e3-79d7-4f81-a9f0-d839759c704c` completed Cloud build and rollout successfully. Web: `https://axiomla.serverpod.space/`; API: `https://axiomla.api.serverpod.space/`. Starter trial ends January 19, 2027. `axiom/axiom_server/scloud.yaml` now links this checkout and pins Dart 3.14.3. Cloud request limit is 10 MiB. The Cloud password name check found **no `geminiApiKey`**; shared AI features still require that password and a server restart. The older "not published" statements below describe the pre-deployment state.

Public checks passed: Web HTTP 200, correct HTTPS API configuration, served JavaScript SHA-256 matches the release, and the database-backed `access.status` returns true. Evidence: `.local/verification/cloud-smoke.json`. Browser visual access was unavailable; do not claim deployed camera/voice or real-provider verification. Local server remained available during publication.

The user requested wrapping up the current fixes for Serverpod Cloud publication. Further work on all ten capabilities is paused for this demo release. See `axiom/DEPLOYMENT.md` for publication steps and exact limitations.

Changes in this release:

- Hardened `core/live/coaching.dart`: contradictory goal/conflict reports and an explicitly wrong foreground app cannot complete the WhatsApp/YouTube workflow. Reused frame IDs cannot satisfy repeated confirmation. Source changes clear old observations.
- Hardened `coach_loop.dart`: Stop cancels pending frame checks; old tool responses cannot unlock a newer checked frame or cancel its timeout. Delayed startup checks and frame-grab errors are handled.
- Hardened `live_voice.dart`: repeated Start and Stop during pending microphone permission cannot create late/duplicate sessions. Pause clears playback and rejects late audio/new turns; async microphone setup cannot restart pumps after Stop.
- Guarded camera-frame delivery after pause, source switch, disposal and sharing cancellation. Frozen web video frames are not repeatedly submitted as fresh camera observations.
- Photo-loading failures now become visible failed answers instead of escaping before the answer error handler.
- Server-managed Gemini requests and Live tokens require sign-in. User-supplied development keys remain an explicitly labelled existing fallback.
- Increased development/staging/production request limits to 10 MiB to fit the existing 7 MiB image limit and JSON overhead. Updated the optional Docker builder to Dart 3.14.4; the lockfile requires Dart >=3.14. Added Docker exclusions for secrets/local runtime data.

Validation: Flutter and Serverpod analysis clean; **146 Flutter tests and 16 backend tests passed**. New tests reproduced seven failures before fixes, then covered late Stop/Start, stale tool responses, wrong-app completion, repeated frame IDs, pause/playback, photo-load failure and anonymous shared-token access. Model/camera/audio tests use explicit fixtures; no real-provider or physical-device success is claimed. No schema changes or new migration.

The Flutter web release build succeeded and is staged in `axiom/axiom_server/web/app`. Serverpod MCP hot restart completed. Local Web and runtime API configuration returned HTTP 200, and the served `main.dart.js` SHA-256 matches the staged release. Recent backend and Flutter logs showed no errors. The local app remains running at `http://127.0.0.1:8082/`; Cloud publication has not been performed.

The configured `serverpod` and `dart` MCP servers are accessible through the local CLI stdio bridge (`tools/mcp_local.py`). App Studio's screenshot API returned the mobile landing preview. The configured Flutter web-server target did not expose a usable Flutter inspector/driver connection; do not confuse a successful MCP tool listing with a verified driver flow.

Remaining scope: actual Google Live/device verification, Android same-device sharing, durable photos, imported reference catalog, inspection GLB viewer, calibrated measurements, deployed two-client sync and collaboration. The older sections below describe earlier stages and must not override this release status or the current source.

---

# AXIOM implementation status

The supported app is now the Serverpod App Studio workspace in `axiom/`. The original static artwork remains in the parent repository. The earlier standalone Flutter/Shelf prototype is archived under `.local/legacy-prototype/`, outside the app and submission export.

## Hackathon build

- `axiom_flutter` provides the Flutter landing page, conditional Three.js bridge, Riverpod run and leaderboard state, and the native sensors_plus tilt challenge.
- `axiom_server` provides the Serverpod 4.2.0 access, motion, and scoreboard endpoints plus email sign-in and web hosting. The generated migration `20261219080431595` adds the motion and access tables to PostgreSQL.
- `axiom_client` contains the generated typed calls. Regenerate from the server models and endpoints. The Flutter web bundle lives in the ignored `axiom_flutter/build/web` directory and is staged into `axiom_server/web/app` by the web build workflow.
- Local browser address is http://127.0.0.1:8082/. Port 8080 is the Serverpod API. This Windows project uses an isolated PostgreSQL 17 instance on 127.0.0.1:8090. The development and integration test databases are separate. Local database files and credentials are ignored.
- Flutter 3.50.3 / Dart 3.14.3. Riverpod 3.5.0, sensors_plus 7.1.1 and Three.js 0.169.0.

The Serverpod analyzer, five tests against PostgreSQL and the Flutter rankings widget test passed. The Flutter web release compiled. Browser checks at 1440×900 and 390×844 exercised the landing sculpture, Pocket Lab navigation, the public leaderboard, and the mobile still with WebGL disabled. Access status and rankings returned HTTP 200 through the generated client. Flutter analysis passed after the fallback layout fix.

Cloud project selection and publication require the user's Cloud sign-in. The web release takes its API hostname from Serverpod at runtime. A confirmed Cloud API URL is required before preparing a phone build for the live application. Flutter's device check found no Android handset. The Android SDK contains platform-tools only. The debug APK attempt stalled in Gradle and was stopped. Physical tilt, Android packaging, and cross-device Cloud verification remain pending. GitHub repository creation redirected to sign-in. See `axiom/README.md` for the physical phone demo and submission checks.

## Spatial inspection copy

The web landing page introduces object inspection at `/` and `/home` on desktop and mobile. **Try AXIOM** opens the inspection workspace at `/workspace`. The copy follows a sample capture through manual reference selection, part exploration and evidence review. The native app opens directly in the workspace, with a Home button to reach the landing page.

## Inspection repositories

- **Settings → Sign in to save sessions** uses the existing Serverpod account. New signed-in sessions are private to that account. Signed-out drafts stay in memory and are never uploaded automatically.
- `ReferenceCatalogEndpoint` serves the sample library. Flutter uses the bundled sample catalog if the server is unreachable. `InspectionEndpoint` stores session details, questions, observations and capture metadata in PostgreSQL. The wire models omit photograph data and device file paths. Session saves include the stored version so stale edits cannot overwrite newer work. The session list refreshes after writes and polls every 30 seconds while subscribed.
- `lib/core/serverpod/` contains the Flutter repository adapters and domain mapping. Serverpod generates the typed client from `lib/src/models/inspection/` and `lib/src/endpoints/inspection_endpoint.dart` in the server package. Apply migration `20261219114354232` through the Serverpod runner.
- Answers look up short part-description questions in the sample catalog and preserve the sample label. Sync is private access through the same account. Invitations, live AI, automatic object recognition and the inspection 3D viewer remain unavailable. The website's Continuum sculpture has its own renderer.

Local validation covered 54 Flutter tests, seven Serverpod tests, the Flutter web release build and the staged preview at `http://127.0.0.1:8082/`. PostgreSQL tests covered capture metadata, questions and observations, reopening with a fresh session, account isolation, stale-write rejection and deletion. The running API returned three catalog references and HTTP 401 for a signed-out private session request. Browser sign-in, physical devices and Cloud deployment were outside these checks. Development registration codes are logged by the local Serverpod email provider.

## Camera and dictation

- **Scan → Allow the camera** opens a live preview through Flutter's `camera` plugin. Take a still, review it, and attach it to a new or existing inspection. The scan releases the camera when it holds a photo or leaves the screen. Camera access uses video only. Sample capture remains available after denial or when a device has no supported camera.
- Photos remain in an account-scoped memory cache for the current app run. Closing AXIOM, switching accounts or deleting the inspection clears the relevant photos. Serverpod receives the existing typed capture metadata.
- The question composer's microphone opens a dictation sheet. **Start dictation** invokes the OS or browser speech service through `speech_to_text`. **Use this text** copies the transcript into the editable question composer. AXIOM receives the text from the recognizer and saves a question when the user sends it.
- On the web, use localhost or HTTPS and a browser with the required media and speech APIs. The browser or OS may use online speech recognition. Android and iOS permission declarations are in their standard app files.

The staged web build passed a browser check with a synthetic camera feed and speech recognizer. The flow opened the camera only on request, displayed the still in review and in the saved workspace, released the video tracks, and let the user send a dictated draft after inserting it into the composer. Physical camera and microphone hardware were not tested.

## Connected AI services

- In **Settings → AI services**, enter a private key and choose **Check and connect** for Gemini, Groq or SerpApi. Each check calls the selected provider. Gemini and Groq can both be connected, with one active for Ask. SerpApi is independent. The app keeps these keys in memory during the current run.
- The generated `client.assist` calls Serverpod. `AssistEndpoint` disables session logging and forwards each request to a fixed provider using the caller’s key. `ProviderRequests` turns upstream failures into safe error codes. The server stores no provider credentials. Keep hosted traffic on HTTPS.
- Ask sends the question, selected reference, parts and recorded evidence as text. Model replies are labelled generated or uncertain and stored as inferred evidence. A signed-in account without a key can still use the sample catalog lookup.
- **Scan → Use this capture → Send photo to Google Lens** uploads a resized copy to SerpApi only after the user selects that action. The app lists candidate source links and leaves the local reference and physical revision under the user’s control. The Lens results and upload ID are not stored in PostgreSQL.
- The current integration handles text questions and still-photo visual search. Live assembly guidance would add video frames and a reviewed procedure with visible checkpoints.
- The local web release passed a browser run with simulated provider responses and a synthetic camera feed. It connected all three providers, confirmed that Lens received the photo only after explicit sharing, rendered the returned source link, and displayed a generated chat reply. The 58 Flutter tests and 11 Serverpod tests passed. Live provider credentials and real results still need a check with rotated keys.

## Earlier artwork handoff

The sections below describe the artwork and the standalone deployment that preceded the Serverpod migration. For current release steps, use `axiom/README.md`.

# AXIOM — Handoff

Static marketing site for a fictional enterprise-technology brand. Its signature is **AXIOM CONTINUUM**: three machined metallic blades, rendered in real time, that carry a single cinematic sequence across all four sections.

Updated 2026-12-19, after the creative reconstruction **and** the Flutter + Dart migration.
Read the code before trusting any detail here.

**There are now two working implementations of the same site.**

| | Where | Stack | Run |
|---|---|---|---|
| Original (untouched) | repository root | HTML + CSS + ES modules, Python server | `python server.py --bind 127.0.0.1 --port 5173` |
| Migration | `axiom/` | Flutter Web + Dart backend, same Three.js renderer | see §11 |

Sections 1–10 describe the original. Section 11 describes the migration.
Neither is derived from the other at runtime: the migration has its own copy of
`sculpture.js` and `choreography.js`, so editing one does not change the other.

---

## 1. Location, stack, run

| | |
|---|---|
| Root | `C:\Users\ragha\Downloads\Yugmora` |
| Stack | Plain HTML + CSS + ES modules. No build step, no package.json, no node_modules. |
| 3D | Three.js **0.169.0** via importmap from unpkg |
| Fonts | Google Fonts: Archivo 500/600/800, Inter 400/500 |
| Git | Repository initialised; baseline commit `a73bb97`. Everything since is uncommitted. |

```powershell
python server.py --bind 127.0.0.1 --port 5173
```

`server.py` serves the site **and** a real local SQLite access inbox at `/api/access`. Plain `python -m http.server 5173` also works, but the form then correctly reports that no endpoint is configured.

**Cache busting.** The server sends no no-cache headers. After editing, bump the query string: `site.css?v=`, `main.js?v=` in `index.html`, `sculpture.js?v=` in `main.js`, `choreography.js?v=` in `sculpture.js`.

---

## 2. Files

| File | Role |
|---|---|
| `index.html` | All content as real HTML. Stage (veil, canvas, connector SVG), header, section index, four sections, each with an empty `[data-slot]` that reserves the sculpture's space and holds its static fallback `<picture>`. |
| `assets/css/site.css` | Tokens, layout, type, buttons, threads, ledger, form, breakpoints, reduced motion, forced colours. The last two blocks are the accent-distribution and magnetic-highlight layers. |
| `assets/js/main.js` | The only scheduler. Scroll progress, dark switch, slot measurement, ledger, threads, connectors, form, pointer, magnetic highlight, mount and fallback. |
| `assets/js/choreography.js` | The score: six named poses as parameter vectors, the entrance seed, camera attitudes, and the section-blend weights. |
| `assets/js/sculpture.js` | The object: blade geometry, GLSL blade evaluation, studio environment, lights, shadows, camera fitting, render loop. |
| `assets/js/continuity.js` | Frame interpolation and rectangle clamping shared by layout and the node check. |
| `assets/img/continuum-{pose}-{wide,compact}.webp` | Twelve transparent stills, one per pose per size. |
| `server.py`, `tools/` | Dev server with the access inbox; still-capture helper and the continuity check. |
| `CLAUDE.md` | **0 bytes on disk.** Its design rules are preserved in §9. |

---

## 3. The blade system — the core of the rebuild

The previous sculpture swept a fixed rounded-diamond path and animated it with rigid transforms only; every section therefore looked the same. That geometry is gone.

A blade is now a **chamfered plate swept along an analytic space curve**, evaluated entirely in the vertex shader from a 24-float parameter vector (`choreography.js`, `P`):

```
th0 th1          wrap angle around the work axis, start -> end
r0 r1 r2         radius, quadratic Bezier (swell and return)
y0 y1 bow        rise, plus a mid-span lift
w0 w1 w2         half-width, quadratic Bezier (taper)
tw0 twM tw1      roll of the section about the tangent
thick            half-thickness
ox oy oz         rigid offset
rx ry rz         rigid rotation, Euler order ZXY
cap0 cap1 len    derived each frame: rounded-end length and arc length
```

Consequences worth knowing:

- **Any two poses interpolate.** A pose is 24 numbers; blending them deforms the object continuously. There is no morph target and no mesh switch, so there is no frame at which the object is absent or duplicated.
- **The section** (`sectionProfile()`) is a flat crown, a chamfer, a fillet and a flat edge band. Creases are duplicated vertices with their own normals, which is what gives the hard highlight along each bevel. Normals are stored in the section's normalised space and rescaled per vertex, so they stay correct as the blade tapers.
- **End caps** scale half-width by `sqrt(1-t²)` over a span equal to the blade's own half-width, and thickness far more slowly. The result is a rounded, finished terminus in plan view rather than a knife edge.
- **`th0 == th1` gives a planar bracket** (the curve bows in its own plane). `bracket()` in `choreography.js` adds `ry: 90` to turn that plane toward the room. Such members need `tw ≈ 90°` as well, or the plate is seen edge-on as a wire — this was a real bug during the build.
- **`bladePoint()` in `sculpture.js` is the CPU mirror of the GLSL.** It drives silhouette framing and the Systems attachment points. **If you change one, change both.**
- Three meshes share one `BufferGeometry` and differ only by uniforms: 5 draw calls, ~40k triangles total.

### Poses
`composed` (hero, a rooted vessel) · `open` (Systems, three separated members) · `unify` (three identical members converging on one axis in exact three-fold order) · `reason` (three brackets on three depth lanes at irregular angles) · `govern` (identical members, upright, exact 120° division) · `resolved` (Contact, taller and standing clear of the floor).

Depth lanes and the three-fold divisions are what keep members from intersecting; `reason` and `govern` are deliberately separated in z.

---

## 4. Continuity, framing and scroll

- `scrollProgress()` gives `t ∈ [0,3]`; `poseWeights()` blends the two adjacent section poses with a short hold at each end, so the middle of a transition is a genuine blend of two real poses.
- Within Capabilities, `capMix` damps between Unify / Reason / Govern; selection and scroll compose rather than fight.
- `frameCamera()` fits the **silhouette** into the section's layout rectangle: an orthographic estimate, then two perspective corrections. The subject's projected size is therefore set by the layout, never by the pose — there is no big → small → big bridge. Points below the floor are clamped for framing so hidden geometry does not shrink what you see.
- Camera is a 22° long lens; attitude (pitch, yaw) is blended per pose, and the pointer adds ±1.5° yaw / ±0.85° pitch, damped.
- Compact (≤900px) keeps the sculpture in a fixed band at the top of the viewport (`--scene-shelf`) for every section, so it never disappears or shrinks on hand-over.
- `node tools/check-continuity.mjs` asserts 501 frames of finite, non-miniature, boundary-continuous framing and normalised pose weights.

---

## 5. Material, light, colour

- One `MeshPhysicalMaterial`: cool titanium (`#B4BAC1`), metalness 1, roughness 0.245, brushed roughness map, anisotropy 0.5, light clearcoat.
- Environment is a procedural PMREM studio with deliberate banding — a bright key softbox, a warm stone bounce, an ivory floor bounce, a signal-blue kicker and two obsidian flags. Warm environment against cool metal is where the dimensional separation comes from; a flat grey room produced the washed-out silver this replaced.
- Real shadows: a directional key with PCF soft shadow maps, aimed at the sculpture's own centroid each frame. The floor is two planes — a depth-only occluder (so roots vanish into the page) and a `ShadowMaterial` catcher that paints shadow and nothing else, so the page stays the backdrop.
- **Shadow casters need the displacement in `customDepthMaterial` too.** `MeshDepthMaterial` has no `beginnormal_vertex` include; the displacement goes inside `begin_vertex`.
- Colour tokens: porcelain `#F2F0EB`, warm stone `#D8D5CE`, titanium `#AAB2BC`, graphite `#292D32`, obsidian `#101216`, signal `#315D87` (lifted to `#7FA8D2` on dark). The accent marks state only — live section, selected capability, focus, connectors, the travelling pulse — and is roughly 5% of the surface.

---

## 6. Interactions

- **Pulse.** Hover, press or focus on a thread or ledger row sends a signal-blue band travelling the length of that member (`uPulse`, a Gaussian on the arc-length varying). Measured: it shifts the sculpture's mean colour from (137,139,141) to (140,152,167).
- **Entrance.** On a cold load near the top, the blades rise out of the surface from a seed pose over 2 s, staggered, each with the signal running up it.
- **Connectors.** In Systems, three SVG curves run from Record / Motion / Decision to a projected point on the matching blade, re-projected every frame.
- **Magnetic highlight.** Pointer position drives a gradient centre on buttons and threads. Nothing translates, so no hit area moves.
- **Reduced motion.** Poses snap to one representative state per section, pulses become a static held highlight, the entrance and pointer response are off, and all CSS animation is disabled.
- **Form.** Posts to the local inbox and says plainly that nothing is emailed; without the endpoint the button stays disabled and says so. No success is ever simulated.

---

## 7. Checks actually performed

In the Claude in-app browser (Chromium), against `http://127.0.0.1:5173`, after the final build:

**Observed**
- All four sections and all three capability states at 1280×800; Systems and Capabilities also at 1440×900; full page at 768×1024 and 375×812.
- Mid-transition at scrollY 400 (hero → Systems): full-size, no overlap with copy, no empty frame.
- Capability switching by click; figure caption and selected-state accent follow.
- Keyboard: Tab reaches the Reason thread with a visible focus ring and fires the pulse; Enter navigates to Capabilities, expands Reason (`aria-expanded="true"`) and moves focus to the ledger button at scrollY 1600.
- Pulse visibility measured numerically from the rendered canvas (above).
- Static fallback: `has-3d` removed at 1280×800 — hero and Capabilities stills align with the live framing.
- Reduced motion: the `prefers-reduced-motion` CSS block was extracted and applied directly, with `setReduced(true)`, at 1280×800. Content fully visible, distinct resting pose, no animation.
- No console errors on a clean load. No horizontal overflow at 1280, 768 or 375.
- 5 draw calls, 39,940 triangles, ~1 ms median CPU per rendered frame (`__axiom.inspect()` under `?capture`).
- `node tools/check-continuity.mjs` passes; `node --check` passes on all three modules.
- All twelve stills regenerated from the new geometry and decoded with Pillow.

**Not verified — assumptions**
- The OS-level `prefers-reduced-motion` setting was never actually switched on; only the rules and the JS path were exercised.
- Real phone and low-end GPU frame rate, thermals and touch hardware. The 1 ms figure is CPU time in this browser, not GPU cost on a device.
- Safari and Firefox. Only Chromium was used.
- Screen-reader output; only the accessibility tree was read.
- Non-intersection of members is by construction (depth lanes, three-fold divisions) and visual inspection, not a geometric proof.
- Forced-colors mode, WebGL context loss and restoration, and a genuinely WebGL-less browser were not re-tested after the rebuild.

---

## 8. Known limitations

- The quality tier (`low`) and `compact` are fixed at mount; crossing 900px later changes layout but not texture or segment budget.
- Three.js and fonts come from CDNs; there is no offline copy and no SRI. The stills cover the load.
- `reason` and `govern` are both three curved plates. They are distinguished by regularity, tilt and depth rather than by different vocabulary; at some camera angles the family resemblance shows.
- In dark mode the shadow fades out, so Contact reads as a floating monument. That is intended, but it means the Contact pose has no ground contact cue.
- The hero on a short mobile viewport is taller than the screen, so the foot row is below the fold at first view.
- No automated tests beyond the continuity check and syntax checks; all visual validation is manual.

### Regenerating the stills
1. `python tools/capture-stills.py` in a second terminal (needs Pillow; listens on 127.0.0.1:5174 and accepts only the twelve known names). Stop it afterwards.
2. Load `http://127.0.0.1:5173/?capture` — the origin must be `127.0.0.1`, since the helper's CORS header names it.
3. For each of the six states, click the capability, scroll the section to centre, wait, then `setView([0,0,slotW,slotH])` and POST `{name, data: __axiom.capture(), rect, width: innerWidth}` to the helper.
4. Repeat at 1440×900 (`-wide`) and 375×812 (`-compact`).

---

## 9. Design rules (from the user's former CLAUDE.md; still binding)

- Keep the palette, typography, materials and premium identity. Every page individually art-directed yet clearly part of the same site. Concise copy, generous spacing.
- Motion on every interactive element: hover, focus-visible, press, selection, loading, completion; related controls share one motion language; satisfying tap feedback on touch, without relying on hover.
- One ambitious signature motion moment per page, plus quieter microinteractions. Don't repeat the same entrance everywhere.
- Never delay navigation, hide essential content, **shift hit areas**, hijack scrolling, or trade readability for an effect.
- Motion must be smooth, interruptible and robust to rapid input. Keyboard access stays intact.
- Provide a refined reduced-motion alternative that keeps all functionality.
- Before calling work done: check desktop and mobile, every interactive state, animation performance; adapt to device capability; keep elegant fallbacks.

---

## 10. If you continue

Review the working tree against `a73bb97` first. Nothing has been committed or published; that is the user's call.

The highest-value next steps, in order: re-test forced colours and context loss after the rebuild; measure on real hardware; give `reason` a vocabulary of its own so it shares less with `govern`; and consider self-hosting Three.js to remove the CDN dependency.

---

## 11. Flutter + Dart migration (`axiom/`)

A second, complete implementation of the same site: the interface is Flutter
widgets driven by Dart state, the backend is Dart, and the original Three.js
renderer is reused unchanged through a thin interoperability adapter. The
original site at the repository root is untouched and still runs.

### 11.1 Run it

```powershell
cd C:\Users\ragha\Downloads\Yugmora\axiom\frontend; C:\Users\ragha\develop\flutter\bin\flutter.bat build web --release --no-wasm-dry-run
```

```powershell
cd C:\Users\ragha\Downloads\Yugmora\axiom\backend; dart run bin/server.dart --port 8080
```

Then open `http://127.0.0.1:8080/`. The backend serves the built app **and** the
API, so one process is enough. The two halves are still independent: the backend
runs with no front end (`--web-root` simply finds nothing), and the front end can
be served by any static server if `AXIOM_API` points at the backend
(`flutter build web --dart-define=AXIOM_API=http://127.0.0.1:8080`). With no
define it calls the origin it was served from.

Backend flags: `--bind` (127.0.0.1), `--port` (8080), `--data-dir` (`.local`),
`--web-root` (`../frontend/build/web`).

Versions used: Flutter 3.50.3, Dart 3.14.3.

### 11.2 Layout

```
axiom/
  frontend/
    lib/
      main.dart                     WidgetsApp (no Material), explicit pageRouteBuilder
      core/        palette, metrics, typography, theme, continuity
      interop/     sculpture_js.dart        dart:js_interop view of the adapter
      controllers/ sculpture_controller.dart, choreography_controller.dart
      widgets/     page_surface, header, hero/systems/capabilities/begin sections,
                   buttons, interactive, glyphs, layout, type_bits, thread_tile,
                   sculpture_slot, access_form
      screens/     home_screen.dart         the page, measurement and wiring
    web/
      index.html                    importmap for three, loads the adapter
      sculpture/   adapter.js, sculpture.js, choreography.js, stage.css
      img/         the twelve stills
    assets/        fonts/ (Archivo 500/600/800, Inter 400/500), img/grain.png
    test/widget_test.dart
  backend/
    bin/server.dart                 CLI, Cascade of API + static web root
    lib/api.dart                    routes, status codes, headers, origin check
    lib/inbox.dart                  SQLite access inbox, validation
    test/api_test.dart
```

`sculpture.js` and `choreography.js` under `web/sculpture/` are verbatim copies of
the originals. They were not modified for the migration.

### 11.3 How Flutter and Three.js meet

One scene, one canvas, one camera, for the life of the page.

* `adapter.js` builds a single `.ax-stage` element (canvas + connector SVG) and
  keeps it in a module-level singleton. `attach(host)` re-parents it into the
  Flutter platform-view host; re-parenting never drops the WebGL context.
* `SculptureController.registerSculptureView()` registers the view factory
  `axiom-stage` once and returns the *same* host element on every rebuild, so a
  Flutter view rebuild cannot create a second scene.
* `HomeScreen` places the stage as `Positioned.fill(IgnorePointer(HtmlElementView(...)))`,
  below the scrolling content and above the page surface.
* The adapter's surface is flat and small: `attach, init, ready, failed,
  setProgress, setCapability, setView, setConnections, setPointer, setDark,
  setReduced, setVisible, jump, intro, pulse, release, resize, renderFrame,
  inspect, dispose`. Dart calls it through `extension type AxiomSculptureJs`
  (`lib/interop/sculpture_js.dart`). Nothing in the adapter reads scroll
  position, layout or input — Flutter owns all of that.
* Rendering is driven by a Flutter `Ticker`. `renderFrame(dt)` returns whether
  the scene still has motion; after ten idle frames the ticker stops, and any
  state change wakes it. An idle page costs no frames.

**Platform-view layering (the thing that bit us).** Flutter Web splits its scene
around a platform view: everything painted before it goes into a canvas *below*
the view, everything after into an overlay *above* it. So:

* the page surface — ivory, the two studio radials, the obsidian cross-fade and
  the grain — is painted in Dart (`widgets/page_surface.dart`) **below** the
  stage;
* `stage.css` styles only the canvas and the connector overlay and keeps the
  stage transparent. It must not paint a background or a dark veil: in the
  original those were full-screen layers, and inside the platform view they
  covered the entire interface.

`index.html` keeps `flutter-view, flt-glass-pane { background: transparent }` so
the stage shows through.

**Fallback.** `init()` probes WebGL2; failing that, `SculptureController.failed`
is set, `live` stays false, and each `SculptureSlot` renders the matching still
from `web/img/`. `?nogl=1` forces that path for testing.

### 11.4 Dart-side state

`ChoreographyController` is the port of the original `main.js` loop:

* scroll → `t` in 0…3 from the section mid-points (`mid = scroll + viewportHeight/2`);
* exponential damping at 14/s (`display += (t - display) * (1 - exp(-14 dt))`);
* dark hysteresis at 2.42 / 2.55 with a 0.6 s `darkAmount` cross-fade, which
  drives both `PageSurface` and `AxiomPalette.lerp`;
* capability selection, connector opacity (`active == 1 ? max(0, 1 - |t-1|*3) : 0`),
  and `offsetForSection`.

`HomeScreen._measure()` computes section centres from `GlobalKey`s relative to
the content column, builds the four art-lane frames through the Dart port of
`visibleFrame`, and pushes connector anchors from the three Systems rows.

**Scroll views hand their children unbounded height.** Anything using `Expanded`
or `MainAxisSize.max` inside the scroll column silently became infinitely tall
and poisoned every measurement with `Infinity`/`NaN`. The rule now: a section is
either `BoxConstraints.tightFor(height:)` (desktop hero) or
`BoxConstraints(minHeight:)` with `MainAxisSize.min` inside; `AxiomWrap` centres
with `Align(heightFactor: 1)` rather than `Center`. Keep to it when adding
sections. `_measure` and `_pushAnchors` also refuse non-finite values rather
than passing them to the projector.

### 11.5 Backend parity

`GET /api/access/status` → `{"ready": true, "mode": "development", "delivery": "none"}`.
`POST /api/access` → 201 saved · 200 duplicate · 422 invalid address · 400 bad
body · 403 foreign Origin · 503 storage error. Same schema as the Python server
(`access_requests(id, email TEXT UNIQUE COLLATE NOCASE, created_at)`, address
stored case-folded, ISO-8601 UTC), same `Cache-Control: no-store` and
`X-Content-Type-Options: nosniff`, same honest copy: nothing is emailed.

The Dart backend writes its **own** database under `axiom/backend/.local/`. The
original `.local/access.db` is neither read nor modified. Point `--data-dir` at
the original directory if you ever want them to share one inbox.

On Windows, `lib/inbox.dart` loads `sqlite3.dll` and falls back to
`winsqlite3.dll`.

### 11.6 Checks actually performed (2026-12-19)

Commands:

* `flutter analyze` — no issues.
* `flutter test` — 8 tests pass (continuity frames, metrics breakpoints, palette
  cross-fade, email validation).
* `flutter build web --profile` and `--release` — both succeed.
* `dart analyze` — no issues. `dart test` — 7 tests pass, covering duplicate
  handling, four invalid addresses, non-JSON bodies, a foreign Origin, the JSON
  404 and schema persistence across a reopen.

In a real browser, at 1280×800 and 375×812, served by the Dart backend:

* hero, Systems, Capabilities and Contact all match the original's composition;
* one continuous sculpture across the whole scroll, forward **and** backward —
  scrolling to the bottom and back returns the hero to its composed pose;
* all six poses observed: composed, open, unify, reason, govern, resolved;
* connectors drawn in signal blue from the three Systems rows to the three
  blades, labelled 01/02/03;
* capability switching by click gives three distinct geometries and the captions
  Convergence / Layered context / Bounded state;
* header navigation scrolls to the right section and the index rail follows;
* the access form saved a test address (201) and reported the duplicate on the
  second submit, with the honest "no email was sent" copy both times;
* compact layout at 375×812: gallery band above the content, no nav, no overflow;
* keyboard: Tab reaches the navigation links with a visible focus underline, and
  Enter activates them;
* `?nogl=1`: the stills stand in the art lane on both the light and dark
  sections;
* no console errors on a clean load.

Not verified: the OS-level `prefers-reduced-motion` setting was never switched
on — the Dart side reads `MediaQuery.disableAnimations` and forwards it to
`setReduced`, but that path was not exercised end to end. No performance
measurement was taken on real hardware.

### 11.7 Known gaps in the migration

* Section heights are driven by measurement in a post-frame callback, so a very
  slow font load could in principle land one frame of stale geometry; `_measure`
  re-runs on every layout change.
* The grain is a 180 px noise tile at 5.5% rather than the original's SVG
  turbulence filter — visually close, not identical.
* `?nogl=1` is a test affordance in `adapter.js`; remove it if that bothers you.
* The stills are fetched over the network (`Image.network` against `web/img/`)
  rather than bundled as Flutter assets, which keeps the build small but means
  they are not available offline.
* Nothing is committed. The whole migration is uncommitted alongside the
  original's uncommitted reconstruction.
