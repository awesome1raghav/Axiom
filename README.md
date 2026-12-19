# AXIOM

[Open the deployed app](https://axiomla.serverpod.space/)

AXIOM is a Flutter camera and live-coaching demo backed by Serverpod 4.2 and PostgreSQL.

The supported App Studio workspace is [`axiom/`](axiom/), containing the Flutter app, generated client and Serverpod backend. Open that folder in Serverpod App Studio. Read [`axiom/DEPLOYMENT.md`](axiom/DEPLOYMENT.md) for deployment status, setup and remaining limitations.

The root HTML, CSS and JavaScript preserve the original Three.js landing-page project. The `.github` workflows inside `axiom/` are templates for using that workspace as a repository root; they do not run automatically from this parent repository.

Local passwords, API keys, generated builds and database runtime files are excluded from Git. Configure `geminiApiKey` in Serverpod Cloud passwords and restart the deployed server to enable the shared AI service.
