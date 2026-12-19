# AXIOM — Prioritized Implementation Scope

This replaces the earlier plan to integrate every repository. Extend the existing Flutter, Riverpod, Serverpod and PostgreSQL application in `axiom/`. Preserve unrelated work. Implement the following priorities in order.

## 1. Fix chat after a photo capture or upload

Reproduce the reported failure before claiming its cause. Trace photo selection, temporary photo availability, question submission, provider configuration, the Serverpod request and response rendering.

The inspected answer path currently sends text context without image pixels. Add a supported multimodal request through Serverpod so a question about a photo includes the selected image. A provider that cannot accept images must show that limitation explicitly. Preserve questions and display actionable failures rather than leaving the composer waiting indefinitely.

Verify that a real provider receives the intended image, that a reply appears, and that missing credentials, unavailable photos, network failures and retries are handled. Use test fixtures for automated checks and explicitly distinguish them from live-provider verification.

## 2. Add independently running object labels

While the camera is active, locate supported visible objects and draw labels above their tracked bounds. Keep detection, tracking and status presentation independent of chatbot configuration, question submission and audio playback. Do not require an AI conversation to display a label.

Account for camera rotation, mirrored previews, crop/scale transforms and object identity across frames. Update labels as objects move. Hide or mark labels as lost when the target disappears or tracking becomes unreliable; do not attach an old object's status to a new object.

For packaged products, resolve identity from a barcode or confirmed reference. Obtain the package-specific date from a suitable GS1 payload, reviewed OCR result or confirmed record. A product identifier alone does not establish its expiry date. Calculate the date status independently of the language model.

Use clear states such as `Date unknown`, `Date needs review`, `Expires in 4 days` and `Date checked`. A green state must describe the specific check performed, not certify general food safety or machine condition. Machine labels must be based on the registered asset and documented inspection criteria.

First verify one supported product and one registered machine. Test multiple similar packages, changed targets, blocked views and camera permission denial.

## 3. Connect efficient live spoken guidance

Inspect the applicable official examples and choose one live-media approach. Prefer Gemini Live initially; evaluate the official Flutter integration against LiveKit only where a separate media worker is justified. Avoid installing competing frameworks together.

Coordinate camera ownership so scanning and live guidance do not start conflicting camera sessions. Sample/compress frames, bound queued work and discard stale frames. Support start/stop, microphone controls, spoken output, interruption and connection recovery. Measure latency and resource use on the target phone before claiming performance.

Keep object labels operational when the conversation is idle, disconnected or unavailable. After media transport works, demonstrate guidance for one reviewed kit with a few visible checkpoints. The assembly controller owns step advancement; model observations do not automatically confirm hidden or ambiguous conditions.

## Deferred scope

Broader inventory, multiuser galleries, extensive GLB libraries, exploded component views, NFC, external sensors, custom-model training and shared AR anchors follow the three priorities above. Existing repositories in `AXIOM_Architecture.md` are candidates and references, not a requirement to integrate every one.

## Execution prerequisite

`axiom/AGENTS.md` requires access to both Serverpod and Dart MCP tools before app implementation. These connections were not exposed in this chat when this scope was prepared. No application code or dependencies were changed for this request. Once those tools are available, begin with priority 1 and verify each priority before moving on.
