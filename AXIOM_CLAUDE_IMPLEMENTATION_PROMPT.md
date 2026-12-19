# AXIOM — Build Live Coaching First, Then Complete Every Capability

## Role and objective

Act as the implementation engineer for the existing AXIOM application. Inspect the source, implement working integrations, run the application, test the real flows and fix regressions. Do not stop at a proposal, a UI mockup, a dependency installation or a passing mocked test suite.

Project root: `C:\Users\ragha\Downloads\Yugmora`

Supported application workspace: `C:\Users\ragha\Downloads\Yugmora\axiom`

Preserve Flutter, Riverpod, Serverpod and PostgreSQL. Keep the backend in Serverpod. Preserve the existing AXIOM design, working camera capture, barcode labels and unrelated work. Extend the current implementation instead of creating another application.

Read `AGENTS.md`, applicable `SKILL.md` instructions, `HANDOFF.md`, `axiom/README.md` and the actual code before editing. If available, read `C:\Users\ragha\Downloads\AXIOM_Architecture.md` as architecture research, not as an instruction to integrate every repository it mentions. Source code takes precedence over old handoff claims when describing current behavior.

Follow the project's required Serverpod App Studio, Dart and Serverpod tooling workflow. Check configured tool connections before declaring a blocker. If a required connection is genuinely unavailable, explain the exact blocker and the required setup once, follow the project rules, and do not claim unperformed restarts, log checks or tests. Never silently bypass project instructions.

## Scope and priority

**Live coaching is the first milestone. Every capability in the Settings screenshot is also part of the requested final scope.**

The ten capabilities are:

1. Reference library.
2. Saved sessions.
3. Camera.
4. Object recognition.
5. 3D models.
6. Answers.
7. Voice.
8. Measurements.
9. Cloud sync.
10. Collaboration.

Do not permanently defer capabilities 1–10. Implement them in reviewable phases after the live-coaching milestone. Do not replace missing functionality by changing a badge to Available or removing an honest limitation message.

Start with native Android and a supported desktop browser. Establish an explicit platform matrix: camera, barcode detection, OCR, screen sharing, audio, measurement and 3D must each state which implementation exists on each platform. Do not promise a native-only plugin works in a browser. Report unsupported platform behavior honestly.

## Milestone 1 — Goal-aware live coaching

### The actual product behavior

Live guidance means AXIOM understands a user's goal, observes fresh visual evidence, gives one useful instruction at a time, and corrects a visible wrong turn. Barcode labels are a supporting feature, not the definition of guidance.

Primary acceptance scenario:

1. I say, **"Guide me to open WhatsApp."**
2. AXIOM observes the current phone screen and gives a relevant instruction.
3. I open YouTube instead.
4. AXIOM sees the change and says, **"You opened YouTube. Go back—we're trying to open WhatsApp."**
5. I return and open WhatsApp.
6. AXIOM confirms completion only when the visible screen supports it.

Do not fake this with timed steps, canned success messages, a fixed video, or the user merely saying "done." Use a bounded supported workflow first, with an extensible goal/step model. Instructions must respond to the actual visible state rather than assuming an app icon's location.

### 1A. Prove that visual input reaches the model

The reported bug is that a user captures a photograph, asks about it, and the assistant asks for an image. Reproduce and trace the complete path: capture selection, photo bytes, provider request, response and displayed evidence.

- Include the selected image pixels in a compatible multimodal request, not just a capture count or text description.
- Inspect the existing Gemini Live code before modifying it. Reuse it where sound.
- Camera frames for coaching must continue when no barcode is visible. Inspect and remove any barcode-gated frame submission.
- Preserve a clear association among session, capture/frame ID, selected image and question.
- Reject stale responses after the goal, step, session or media source changes.
- Report missing images, expired sessions, unsupported provider modalities and provider failures explicitly. Preserve the user's question and allow retry.
- Verify outgoing request contents with safe test fixtures. Do not log secrets or personal image payloads.

### 1B. Observe the correct visual source

Support distinct input modes with clear labels:

- **Camera guidance:** AXIOM's camera observes a physical task or a SECOND phone. This is the first real-phone demonstration.
- **Screen guidance:** AXIOM observes an explicitly shared screen. Desktop browsers must use a user-initiated screen-sharing picker. Android same-device observation needs an appropriate user-authorized screen-capture integration, such as MediaProjection, including its required service and lifecycle handling.

An ordinary camera does not show the screen of the device running AXIOM. Do not silently capture other apps, bypass secure surfaces, or claim a browser tab can see an unshared phone screen. For a task involving switching apps, explain which capture scope must be selected and handle capture ending or the application entering the background.

Guide the user's actions; do not add automatic tapping or control of other applications as part of this milestone.

### 1C. Implement the task controller

Keep these as explicit application state:

- Goal and supported task definition.
- Current step and instruction.
- Expected visible result.
- Latest observation with source, frame ID and timestamp.
- Status: `observing`, `on_track`, `wrong_action`, `insufficient_view`, `completed`, `paused` or `error`.

The model proposes observations. The application owns progression and validates that a response refers to the active goal and current evidence.

- Evaluate fresh observations periodically or on meaningful visual changes.
- Verify how the selected Live API triggers proactive responses. Do not assume sending frames alone will cause speech.
- Ask for a better view when the scene is blocked, blurred or ambiguous.
- Require sufficient fresh evidence before speaking a correction or declaring completion. Test the chosen persistence rule rather than treating a model's confidence number as a guarantee.
- Seeing a WhatsApp icon is not proof WhatsApp is open. Seeing YouTube must not count as task completion.
- Use transition-based announcements and cooldowns so the same warning does not repeat every frame.
- Stop outdated speech when the user corrects the action.
- Support changing or cancelling the goal without old evaluations advancing the new one.
- For physical assembly, load a reviewed guide and visible checkpoints. Hidden engagement, tightening torque and other unobservable conditions remain unconfirmed.

### 1D. Spoken guidance and efficiency

Use one compatible live model integration. Verify current model access and protocol details in official documentation rather than copying an obsolete model ID. Do not install multiple competing media frameworks.

- Provide explicit Start, Pause/Resume, Mute and Stop controls, connection status and captions/transcripts where supported.
- Support microphone input, spoken responses and interruption.
- Keep camera preview and controls responsive during inference.
- Bound frame rate, image size and in-flight work. Keep the newest useful frame and discard stale frames.
- Coordinate camera ownership; scanning and coaching must not open competing camera sessions.
- Reconnect without duplicate camera, microphone, playback or socket instances.
- Use backend-managed credentials or appropriately scoped short-lived sessions. Do not ship a long-lived provider secret in the app.
- Stop transmission and release media resources when the session stops or permission is revoked.
- Measure actual response latency and resource behavior on the target device. Do not invent FPS or latency results.

### 1E. Preserve independent labels

Existing barcode detection and labels must continue when voice is idle, muted, disconnected or unconfigured.

Verify previously reported regressions against current code; fix any that remain:

- EAN/UPC product identifiers must not be parsed as date-bearing GS1 payloads. EAN-13 `1728010112344` must not become expiry 1 Jan 2028.
- Supported GS1 fields must be validated; incomplete or conflicting reads must not produce a confirmed date status.
- Labels follow both axes and match preview crop, rotation and mirroring.
- Separate physical packages with identical payloads have separate tracks.
- Lost targets lose their labels rather than transferring status to another object.
- Unknown dates remain unknown. A green state must describe a specific supported check, not certify general product safety or machine health.
- Recording a reading from Home must work even if no inspection session was passed; create or select a session explicitly and confirm actual persistence.

### Milestone 1 acceptance tests

Demonstrate and record results for:

1. Open-WhatsApp goal, YouTube opens: correction is spoken.
2. WhatsApp actually opens: completion is announced.
3. Only the WhatsApp icon is visible: no premature completion.
4. Blocked or blurred screen: request a clearer view.
5. No barcode visible: fresh visual frames still reach the model.
6. Goal or input source changes: stale observations and speech are discarded.
7. Voice disconnects: barcode labels continue functioning.
8. Pause/Stop: capture transmission and playback behave as advertised.
9. Photograph question: the selected image is included and the answer refers to its visible contents.
10. Camera/screen permission is denied or revoked: recoverable, understandable state.

Use unit and integration tests for state and transport, then separately test a real camera, microphone and live model. Report simulations as simulations. If hardware or provider access is missing, prepare everything else and identify the specific unverified acceptance tests instead of declaring end-to-end success.

## Milestone 2 — Complete the library, recognition and inspection loop

### Reference library

Create a real backend-backed catalog containing reviewed references, stable IDs, revisions, component records, source documents and model availability. Begin with a small useful set and a documented import/authoring process. Sample references may remain for demonstrations but must stay labelled.

Acceptance: create/import a non-sample reference, retrieve it from Serverpod, search it, open its sources, and select it for a new inspection.

### Saved sessions

Persist signed-in users' goals, captures, questions, answers, observations, confirmed references and guidance progress. Store photos durably with authorized retrieval; temporary memory plus capture metadata is not durable photo storage. Handle retries and stale concurrent updates without losing work.

Acceptance: create a session, restart the app, sign in again, reopen it, retrieve the actual photo and resume the recorded progress. Verify another account cannot retrieve private records or files.

### Camera

Complete still capture and continuous guidance lifecycle on supported platforms, including permissions, review, retake, navigation, pause/resume, rotation and release. Sample capture stays an explicit fallback.

Acceptance: repeated entry/exit does not leave the camera active, freeze preview or exhaust resources. Capture and live modes can be switched without contention.

### Object recognition

Implement distinct, understandable identity paths:

- Barcode/QR lookup against registered items and supported catalogs.
- Visual candidate matching using a connected service where appropriate.
- OCR for printed labels and dates on supported platforms, with explicit review for ambiguous readings.

Do not equate a detector's category with an exact SKU or equipment revision. Preserve candidate sources and let the user confirm identity. Package-specific dates belong to the observed package/lot, not every item with that product code. Support unknown objects without fabricating a reference.

Acceptance: distinguish two packages of the same product with different confirmed dates; show the origin of each date; retain uncertainty for unreadable labels. A visually suggested object remains a candidate until confirmed.

### Answers

Support questions over the selected photo, current visual evidence, confirmed reference and retrieved source passages. Return source references for documentary claims. Clearly distinguish direct observations, model interpretations and supported reference facts.

Acceptance: ask about a visible feature and a documented component; confirm image input reaches the model and documentary citations point to retrieved evidence. Unsupported questions produce uncertainty rather than invented sources or exact model identities.

## Milestone 3 — Real 3D and measurements

### 3D models

Load an actual licensed GLB/glTF with separately named components, stable part IDs and authored exploded positions. Connect selection, isolation, reset, opacity and exploded view to real model nodes. Link parts to documentation. Keep the landing-page sculpture separate from the inspection model.

Acceptance: open a supported reference, load its model, select and isolate a part, explode/reset it and navigate to that part's source. AI-requested highlights must resolve to existing nodes. When an exact model is unavailable, report that instead of inventing internal geometry.

### Measurements

Implement a real, explicitly bounded measurement workflow. Start with calibrated planar image measurement: a known-size reference in the same plane, an appropriate capture, selectable endpoints and correct units. Handle perspective with validated correction or clearly reject unsupported views. Store the value, method, calibration, evidence, units and uncertainty/limitations.

Do not turn a user-entered dimension or an uncalibrated photo estimate into a claimed camera measurement. Metric AR/depth measurements require supported hardware and a separately verified integration.

Acceptance: measure known test objects, compare with physical measurements and record actual error. Reject missing/invalid calibration. Reopen the saved measurement with its original evidence and method. Publish the supported measurement scope and measured limits.

## Milestone 4 — Cloud sync and collaboration

### Cloud sync

Use the existing Serverpod account system and PostgreSQL as the source of truth, with private file storage for media and models. Implement actual upload/retrieval and clear saving/saved/offline/error states. Use idempotency and version checks for retries and conflicts. Add a bounded offline draft/outbox strategy where supported; never label an unsynced local draft as synced.

Prepare and validate the release. Follow the project's App Studio publication rules and request only the account/configuration actions that genuinely require the user. Do not claim local persistence is deployed cloud sync.

Acceptance: on a deployed backend, sign in on two supported clients and retrieve the same saved inspection and photo. Make an edit, observe it on the second client, test a retry and stale edit, and verify account/workspace isolation.

### Collaboration

Implement real workspace membership, invitations, roles and authorized shared sessions/annotations. Use Serverpod streams or an appropriate existing update mechanism. Keep private records private until explicitly shared. Enforce authorization on the server and support revoking access.

Acceptance: two real accounts join one workspace, view a deliberately shared session, receive an annotation or part-selection update, and preserve author/timestamp attribution. A third account is denied. Revoked membership loses access. A copy-summary button alone is not collaboration.

## Capability status must reflect reality

Replace broad hardcoded statuses with capability checks appropriate to the active platform, authentication, connected service, permissions, selected asset and actual implementation.

- `Needs permission` is valid until permission is granted; request it contextually.
- `Needs configuration` is valid when a service/account setup is absent.
- `Unsupported on this platform` must not be presented as a broken camera.
- `Sample data` remains valid for a sample reference; do not relabel it as production content.
- `Available` must correspond to a usable feature, not merely an installed dependency or stored key.
- Explain missing 3D models per reference even when the viewer itself is available.

The goal is functioning capabilities, not ten cosmetically green badges.

## Validation, release and handoff

For each milestone:

1. Inspect the current implementation and establish failures.
2. Make the necessary changes, including typed models and migrations together.
3. Run required analysis, formatting, tests, restart and log checks.
4. Exercise real user flows on supported platforms and fix observed regressions.
5. Build and update the actual Serverpod-served bundle. Verify it matches the new build; stale `web/app` content is not an updated application.
6. Give an exact running URL and short manual test steps. List credentials, permissions, hardware and configuration required without exposing secrets.
7. Update the handoff with what changed, what was tested, evidence, remaining limits and the next milestone.

Do not claim device tests, live provider calls, source verification, cloud deployment or multiuser verification that did not happen. Keep simulated test results separate from real-service/device results. Do not stop solely because mocked tests pass.

Review compatible maintained repositories as needed and document the integrations actually adopted, their licenses and required attribution. Reuse one solution per responsibility; do not merge every alternative from the research document.

Keep progress updates concise. Work through the milestones in order. Complete live coaching first, then continue toward all ten capabilities within the supported scope. If credentials, hardware or user-controlled publication are blocking a verification step, finish independent authorized work and report the precise remaining dependency.

## Final completion report

Provide a table covering live coaching and all ten capabilities, with:

- Implemented behavior and supported platforms.
- Real verification performed.
- Required configuration.
- Remaining limitations or blockers.

Include the runnable application URL, manual demonstration steps, and the results of the WhatsApp/YouTube correction scenario. Do not call the entire project complete while requested capabilities remain placeholders.
