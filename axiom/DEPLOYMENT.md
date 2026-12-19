# AXIOM — Serverpod Cloud demo release

## Published scan-to-server release (step 1)

Published commit **`a04aa33`** in deployment **`0c0df50a-ebe2-4f0d-91ff-0ee6bdeda65e`**. Build and rollout succeeded with migration **`20261219220806248-scan_registry`** included (four new tables; nothing existing is dropped). No new passwords or secrets were needed. Demo records are created automatically on the first authenticated scan.

Verified: 169 Flutter tests and 45 backend tests; public Web HTTP 200, matching release bundle, correct HTTPS API configuration, a working database-backed API, and HTTP 401 for signed-out scan resolution and confirmation. The signed-in production scanner opens. Camera-driven authenticated resolution/duplicate/confirmation checks are still pending a presented demo code. Physical-phone and real GS1-label tests remain pending. Evidence: `.local/verification/scan-release-cloud-smoke.json`.

The next-phase prompt is [STEP_2_IMPLEMENTATION_PROMPT.md](docs/STEP_2_IMPLEMENTATION_PROMPT.md). Step 2 code has not been started.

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
