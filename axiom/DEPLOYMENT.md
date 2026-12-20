# AXIOM — Serverpod Cloud demo release

## Latest published release — December 20, 2026

- Commit: `7e19cbf419402c9c5b1be180b5973d15ec050377`, pushed to existing GitHub main without force.
- Project: `axiomla`; deployment: `e3bc9255-f0f2-49e2-976d-cb17e30cc1a9`; build and rollout successful.
- Website: https://axiomla.serverpod.space/.
- Cloud startup applied `20261219231552487-workspace_packages` and `20261220003403238-local_reconstruction` with migrations enabled.
- Public verification: matching release JavaScript, correct API configuration, functioning database-backed status, sample GLB/viewer assets available, and private workspace/package/lot/reconstruction/provider endpoints reject unsigned-in requests with 401.
- Shared package evidence, sample 3D inspection and session voice tools are published. TripoSR inference is **local-PC only**; no Cloud GPU worker exists and generation uploads are disabled on the Cloud UI.
- User accepted publishing before manual acceptance. Real-phone, real-provider, signed-in Cloud and own-photo reconstruction checks remain pending. See HANDOFF.md for implementation gaps and test evidence. Earlier local-only sections below are historical development notes.

No user credentials, private captures, Python environment, model weights or local worker token were included. Smoke results: ignored `.local/verification/publish-axiom-smoke.json`.

## Current publication candidate

The user authorized publishing the reviewed steps 2–4 and local TripoSR integration on December 20, 2026. Required additive migrations: `20261219231552487-workspace_packages` and `20261220003403238-local_reconstruction`. The release includes the sample catalogue GLB viewer and voice tools. Manual real-phone, OCR, real Gemini and signed-in reconstruction checks remain pending.

TripoSR inference runs on the developer PC only. Production disables its loopback worker adapter, and the Cloud UI refuses generation uploads. Publishing this app does not create a GPU generation service. Private local files, model weights, Python environment, test credentials and worker token must never enter the source commit or deployment archive. No Cloud GPU provisioning is included in this release.

## Local review boundary

Steps 2–4 are local only. The user deferred deployment until all implementation steps are ready. Do not publish or push as part of this review. The Cloud release recorded below remains unchanged. Local review passed 70 backend tests and a web release build; the latest app test totals are in HANDOFF.md. Real-provider and real-phone checks remain pending.

Before final acceptance, address the shared form's typed-barcode workflow, retention of original OCR text after edits, and reopening private crops in the evidence UI. Existing authorized crop read APIs do not by themselves complete that UI workflow. App Studio's Flutter preview needs restarting after its earlier dev-compiler crash; automated tests and a release build do not prove the current preview is running correctly.

## Step 4 (local, unpublished): push-to-talk voice tools

Publishing it adds the `lots` endpoint. There is no migration and no new password. Voice needs a Gemini key, either saved to the account in Settings or the server's `geminiApiKey`.

After publishing, check on a phone, signed in:

1. Scan the demo EAN (code 1 on `docs/demo-scan-codes.png`) in Live guidance.
2. Open the TA-1 session and tap **Start voice**. When it reads VOICE READY, hold **Hold to talk**, say "Which lot expires first?", then release.
3. The spoken answer must match the on-screen **STORED LOT RECORDS** text: DEMO-A1, 2027-03-31, demo data. If you confirmed an earlier package date in a shared workspace, that package comes first.
4. Hold and say "Show what the coupling connects to": the 3D tab opens, the coupling is blue and the drive shaft amber, and the voice names the drive shaft and the assembly drawing.
5. While not holding the button, talking must get no reply (the mic is muted).
6. Note how many seconds pass between releasing the button and the reply.

## Step 3 (local, unpublished): 3D reference model

Publishing it adds no migration and no passwords. It adds the bundled `ta1-rev-a.glb` and the viewer page. The page loads Three.js 0.169.0 from unpkg, as the website does.

After publishing, check on a phone and on a computer:

1. **Library → Training Assembly TA-1** reads "Reference complete". Choose **Open a session**, then the **3D** tab.
2. The model appears within a few seconds, with the "revision is not confirmed" caution. Drag to orbit and pinch to zoom.
3. **Explode parts**: the five parts move apart. **Assemble** brings them back.
4. Tap the orange coupling: its sheet shows "Connects to · Drive shaft" and the assembly-drawing source. Close it: the coupling is blue, the shaft amber, the rest faded.
5. Tap the empty background: nothing opens.
6. With the phone offline and the app freshly opened, the 3D tab shows "The 3D model did not load" with **Try again**, not an endless spinner.

## Step 2 (local, unpublished): shared packages and printed dates

Publishing it adds migration `20261219231552487-workspace_packages` (four new tables; nothing dropped) and two endpoints (`workspaces`, `package`). No new passwords. Close-up photos go to the existing `private` storage. That is the database fallback unless a Cloud storage bucket is configured, so keep the 2 MB cap.

After publishing, check with two phones (or a phone and a computer) signed in to **different** AXIOM accounts:

1. Account A: **Home → Shared packages** → create a workspace → **Create a join code**.
2. Account B: enter the code → **Join workspace**. A third account must not see anything of A's workspace.
3. On A, tap **New package**, enter barcode `2001234000017`, take a close-up of a printed date and save. On Android, check the text is marked as recognised by ML Kit, then correct it if needed. In a browser, the page says recognition is unavailable; type the date.
4. A second **New package** with the same barcode and a different date: two separate cards.
5. B's list updates by itself. B confirms one date; A sees **CONFIRMED** after reloading or live.
6. Type `USE BY 03/04/2027`: both readings are flagged and nothing is proposed until a person chooses.
7. Turn on airplane mode, tap Save: an error appears. Turn it off and retry: still one card.

## Published scan-to-server release (step 1)

Published commit **`a04aa33`** in deployment **`0c0df50a-ebe2-4f0d-91ff-0ee6bdeda65e`**. Build and rollout succeeded with migration **`20261219220806248-scan_registry`** included (four new tables; nothing existing is dropped). No new passwords or secrets were needed. Demo records are created automatically on the first authenticated scan.

Verified: 169 Flutter tests and 45 backend tests; public Web HTTP 200, matching release bundle, correct HTTPS API configuration, a working database-backed API, and HTTP 401 for signed-out scan resolution and confirmation. The signed-in production scanner opens. Camera-driven authenticated resolution/duplicate/confirmation checks are still pending a presented demo code. Physical-phone and real GS1-label tests remain pending. Evidence: `.local/verification/scan-release-cloud-smoke.json`.

Step 2 is implemented locally and not yet published; see **Step 2 (local, unpublished)** below.

After publishing, check on a phone:

1. Open https://axiomla.serverpod.space/ in the phone's browser, choose **Try AXIOM**, and sign in under Settings.
2. Open `axiom/docs/demo-scan-codes.png` full screen on a computer (or print it).
3. Open **Live guidance** and allow the camera.
4. Code 1: the label appears at once, then the card turns from **LOCAL READING · CHECKING THE SERVER** to **SERVER RESULT · AWAITING YOUR REVIEW**, with the demo product, **Registered lots: DEMO-A1, DEMO-B2**, and "Not known" for lot and expiry.
5. Code 2, then code 3: the same product resolves to lot DEMO-A1 (2027-03-31) and lot DEMO-B2 (2027-09-30).
6. On code 2, tap **I checked this — confirm observation**; the card reads **CONFIRMED BY YOU**.
7. Code 4: no Continue button until you confirm; then **Continue to Training Assembly TA-1, demo unit 001** opens a saved inspection.
8. Code 5: unknown product with GTIN `00036000291452` and no invented lot or date. Code 6: invalid, with no confirm button.
9. Turn on airplane mode, show a new code: **SERVER UNREACHABLE** and the label stays. Turn it off and tap **Retry now**.
10. Hold one code in view for 10 seconds: it must still be one observation (one result card, no repeats).
11. Sign out and scan: **LOCAL READING ONLY**, nothing sent.


## Saved provider connections

Sign in to an **AXIOM app account**, then connect Gemini, Groq and SerpApi once in Settings → AI services. Connections and the selected text provider restore after refresh, app reopen, or signing in on another device. Sign-out clears this device's connection state while retaining the encrypted account records. Settings supports replacement and deletion of each saved key.

Credentials stay on the backend: `axiom_provider_key` stores AES-256-GCM ciphertext and the app receives connection metadata only. Encryption uses the `cryptography` package with account/provider authenticated data. The independent 32-byte base64 **`providerVaultKey`** lives in Serverpod passwords, outside the database and Git. It was configured separately for local development and Cloud. **Keep that secret stable and backed up securely**; replacing it without re-encrypting existing records makes them unreadable. Deleting a key removes its active database record; database backup retention is managed separately. Credential endpoints require sign-in and disable session logging. Live uses ephemeral tokens, so saved Gemini keys never need to be sent back to the app.

Migration `20261219214332470-provider_vault` creates the credential table. Publish with migrations enabled. Tests passed: 158 Flutter and 19 backend, plus 23 final focused Flutter checks. Real provider validation still requires the user's one-time key entry. Provider quota, expiry and revocation can still require reconnecting a key.

Published successfully in deployment `e7d60b7e-0df8-4066-9f92-7650fedfad87` from commit `3409ef2`. Public verification confirmed HTTP 200, the exact release bundle, a working database-backed API, and HTTP 401 for unsigned-in access to saved-connection status. The user's live key-save/provider validation remains their final setup step.

## Published deployment

- Project: **axiomla**
- Web: https://axiomla.serverpod.space/
- API: https://axiomla.api.serverpod.space/
- Deployment: `0c0df50a-ebe2-4f0d-91ff-0ee6bdeda65e`
- Cloud build and rollout succeeded on December 20, 2026. Starter trial ends January 19, 2027.
- Public smoke checks passed: Web HTTP 200, runtime configuration points to the HTTPS Cloud API, published JavaScript SHA-256 matches the built release, and `access.status` successfully reads PostgreSQL. The production browser restored the signed-in account and opened the live scanner. Authenticated scan resolution/confirmation, real AI and physical-phone camera/voice checks remain pending.
- `axiom_server/scloud.yaml` links this checkout to the project and pins Dart 3.14.3. Cloud has `SERVERPOD_MAX_REQUEST_SIZE=10485760`.
- Users can save their own Gemini key in AXIOM Settings while signed in. `geminiApiKey` in Cloud passwords is an optional shared fallback, separate from private saved account keys.

Open the **`axiom` workspace** in Serverpod App Studio. Publish from that workspace, not the parent static HTML project.

## Publish

1. In App Studio, choose **Publish to Cloud**.
2. Complete Cloud sign-in and select/create the AXIOM project with PostgreSQL enabled.
3. Keep the Flutter web build and generated database migrations enabled.
4. In the Cloud project's passwords/secrets settings, configure **`geminiApiKey`** for spoken guidance. A local development password is not automatically a Cloud password. Never put the key in Flutter assets or source control.
5. Open the published **Web** address and sign in before using the server-configured AI service. The public landing page and local barcode labels do not require that shared AI key.

App Studio's Publish button is the normal update path. This first Cloud deployment was performed through the local deployment tool at the user's explicit request after the Cloud project was created.

## First checks on the published app

- Confirm `/assets/assets/config.json` contains the published HTTPS API address, not localhost or an example hostname. The server generates this route from its API configuration.
- Open **Try AXIOM → Live guidance**, or `/#/scan/live`.
- Grant camera and microphone access in a supported browser. Camera guidance observes a **second device**; desktop Screen guidance uses the browser's explicit sharing picker.
- Verify barcode labels move in both axes and continue without spoken guidance.
- Start voice, set **open WhatsApp**, and point at the second phone. Open YouTube, then WhatsApp. Confirm correction and completion using real observations. This real-model/device demonstration remains a release verification task, not something mocked tests prove.
- Pause, resume, mute, stop, deny permission and disconnect/reconnect. Check that stopped or stale media cannot continue a goal.
- Take a photograph and ask about a visible feature in Chat. Confirm a valid provider reply; a refused-key test does not prove image understanding.
- For saved inspections, create an account and check reopening. Photographs are still temporary in-memory images; only capture metadata is persisted by the current implementation.

## Technical release checks

- Flutter analyzer: no errors; five existing style notices remain.
- Serverpod analyzer: clean.
- Flutter tests: **169 passed**.
- Serverpod tests: **45 passed**, including scan resolution, request idempotency, lot/date rules, owner-only confirmation and private provider credentials.
- Flutter web release build: succeeded and staged in `axiom_server/web/app`. The served `main.dart.js` SHA-256 matches the staged release. The local Web page and generated API configuration returned HTTP 200 after the Serverpod hot restart; recent server and Flutter logs showed no errors.
- The server's 10 MiB request limit accommodates the existing 7 MiB photo payload limit plus base64/JSON overhead. If Cloud environment settings override `SERVERPOD_MAX_REQUEST_SIZE`, retain a sufficient limit there too.
- The optional Docker build now uses Dart **3.14.4**, consistent with the lockfile's minimum Dart 3.14 requirement. A Docker image build was not run locally.
- The Docker context excludes local passwords, environment files, database runtime files and App Studio metadata.
- Migration `20261219214332470-provider_vault` adds the account-owned encrypted credential table and unique account/provider index.

## Scope and remaining verification

This is a **demo release**, not completion of every capability in the master prompt.

| Capability | Current scope |
|---|---|
| Live coaching | Implemented controller and Live transport; race, stale-result and incorrect-completion regressions covered by automated tests. Real Google/device demonstration pending. |
| Camera / labels | Existing capture and barcode tracking preserved; physical hardware verification remains required. |
| Answers | Existing typed text/photo endpoints; photo-load errors now produce a visible failed answer. Real valid-key photo response pending. |
| Voice | Existing microphone/playback and Live session code; Stop/Start races and pause behavior hardened. |
| Library | Sample catalog; user-authored catalog workflow remains unimplemented. |
| Saved sessions | Account-owned PostgreSQL metadata. Durable photo uploads remain unimplemented. |
| Recognition | Barcode parsing and configured visual-search candidates; no general equipment recognizer or printed-date OCR. |
| 3D inspection | No component-model viewer yet; the landing sculpture is separate. |
| Measurements | Not implemented. |
| Cloud sync | Account-backed metadata after deployment; no durable photo sync or offline outbox. |
| Collaboration | Not implemented. |

Same-device Android screen guidance is still an unsupported stub. Native camera-to-model sampling also needs physical-device verification. Do not advertise verified Android assembly guidance from the web build alone.

The valid Gemini key, real hardware checks, Cloud account selection and final published URL must be supplied/verified in the deployment environment. Automated model observations and audio in tests are simulations, not live-provider evidence.
