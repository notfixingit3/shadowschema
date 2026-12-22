# Changelog

All notable changes to this project will be documented in this file.

## [Unreleased]

### Security
- **Go module vulnerability fixes:** Updated `github.com/getkin/kin-openapi` (`0.140.0` → `0.154.0`), `golang.org/x/net` (`0.55.0` → `0.65.0`), `github.com/andybalholm/brotli` (`1.2.1` → `1.3.0`), and `github.com/klauspost/compress` (`1.18.6` → `1.20.5`), along with transitive updates (`github.com/santhosh-tekuri/jsonschema/v6` `6.0.2` → `6.0.3`, `golang.org/x/sync` `0.24.0` → `0.25.0`, `golang.org/x/sys` `0.49.0` → `0.51.0`, `golang.org/x/text` `0.41.0` → `0.45.0`), resolving all 11 called `govulncheck` vulnerabilities while keeping `go.mod` on `go 1.26.5` and `Dockerfile` on `golang:1.26-bookworm`.
- **Dashboard npm audit fixes:** Ran `npm audit fix` in `dashboard/` (updating locked `baseline-browser-mapping`, `brace-expansion`, `browserslist`, `cross-spawn`, `fast-uri`, `serialize-javascript`, `terser`, and supporting data packages), reducing vulnerabilities from 11 (1 critical, 3 high, 6 moderate, 1 low) to 4 upstream moderate advisories (`workbox-build` → `glob`/`minimatch`).
- **MCP npm audit fixes:** Ran `npm audit fix` in `mcp/` (updating locked `@modelcontextprotocol/sdk` `1.29.0` → `1.32.2`, `@hono/node-server`, `body-parser`, `cross-spawn`, `fast-uri`, `hono`, `ip-address`, `proxy-addr`, and `qs`), reducing vulnerabilities from 10 (2 critical, 5 high, 3 moderate) to 1 (`zod` v4 major, since resolved below).
- **CI vulnerability scanning:** Added `govulncheck ./...` (with `actions/setup-go` on `go-version: 'stable'` + `check-latest: true` so stdlib checks stay current) and a `dashboard` CI job (`npm ci`, `npm audit --audit-level=high`, `npm run build`) to `.github/workflows/ci.yml`.
- **MCP `zod` v4 upgrade:** Updated `zod` `3.25.76` → `4.6.7` in `mcp/` (PR #24, merged as `0cc3a78`), fixing GHSA-mrhx-c7xc-m3w5 and taking `npm audit` in `mcp/` to 0 vulnerabilities. `zod` is only used for MCP tool input schemas in `mcp/src/server.ts` (no v3→v4 breaking APIs), and `@modelcontextprotocol/sdk` 1.32.2 supports `zod ^3.25 || ^4.0`. Verified with `tsc --noEmit`, `npm run build`, unit tests (21/21), and live-proxy integration tests (all 36 proxy-backed MCP tool calls and `npm run test:integration`, 6/6) with behavior matching Zod 3.
- **CVE scanning workflow:** Added `.github/workflows/security.yml` (pinned Trivy filesystem and image scans for the server, dashboard, and MCP images, plus `govulncheck`) running on PRs and pushes to `main` and weekly on Mondays.
- **Trivy/govulncheck fixes for the CVE scanning workflow:** `go.mod` `go 1.26.5` → `1.26.12` (clears the Go standard library findings; docs updated to 1.26.12+). The server image no longer ships NodeSource Node.js 20/npm; `/generate-sdk` now runs a checksum-verified `openapi-generator-cli` 7.28.0 jar with the JRE (embedded Guava `32.1.3` → `33.7.2-jre` and handlebars `4.3.1` → `4.5.2` swapped for patched jars), falling back to `npx` for local development. The MCP image removes the bundled npm/npx/corepack/yarn after the build step (the runtime only runs `node`). The dashboard image runs `apk upgrade --no-cache` on top of `nginx:1.29-alpine` to pick up patched Alpine packages.

### Changed
- **Go toolchain alignment:** Aligned `go.mod` (`1.26.5`), `Dockerfile` (`golang:1.26-bookworm`), `README.md`, and `CONTRIBUTING.md` on Go 1.26.5+ (matching the `1.1.3-beta.8` baseline without moving to Go 1.27).
- **Dependencies:** Updated `github.com/jackc/pgx/v5` (`5.10.0` → `5.13.0`), `modernc.org/sqlite` (`1.52.0` → `1.64.0`), dashboard `vite` (`8.0.16` → `8.4.2`) and `vite-plugin-pwa` (`1.3.0` → `2.0.0`), and script dependencies `playwright` (`1.61.0` → `^1.65.2`, locked `1.66.0`) and `ws` (`8.21.0` → `^8.23.1`, locked `8.23.2`).
- **Docker & CI:** Updated `nginx` (`1.27-alpine` → `1.29-alpine`) in `Dockerfile.dashboard` and `docker-compose.yml`, and bumped GitHub Actions (`actions/setup-go` v5 → v7, `actions/upload-artifact` v4 → v7, `actions/download-artifact` v4 → v8, `docker/metadata-action` v5 → v6, `docker/setup-buildx-action` v3 → v4).

### Fixed
- **go-mitmproxy 1.9.6 compatibility:** Renamed `f.WebScoket` to `f.WebSocket` in `main.go` (`WebSocketMessage` hook) to match the upstream `Flow.WebSocket` field rename introduced in `github.com/lqqyt2423/go-mitmproxy` v1.9.3+ (updating to `v1.9.6`).
- **SDK generation hygiene:** Run `openapi-generator-cli` with `cmd.Dir = tmpDir` in `internal/spec/sdk.go` so `openapitools.json` is not left in the working tree.
- **Formatting:** Formatted all Go source and test files with `gofmt`.

## [1.1.3-beta.11] - 2026-07-08

### Fixed
- **CI gosec:** Scope CA cert I/O under `os.Root`, clamp WebSocket opcode cast, document bounded HAR multipart parse (build workflow green again).
- **CI multi-arch Docker:** Build dashboard on `$BUILDPLATFORM` so Vite/lightningcss does not need arm64-musl optional deps under QEMU; cross-compile proxy with `TARGETOS`/`TARGETARCH`.
- **CI proxy tests:** Use `SHADOWSCHEMA_CERT_DIR` for mitmproxy CA path and wait for the proxy to accept connections before dialing.
- **Workflows:** `setup-go` reads version from `go.mod` instead of hardcoding 1.22.

## [1.1.3-beta.10] - 2026-07-08

### Added
- **Multi-arch Docker images:** CI publishes `linux/amd64` + `linux/arm64` for proxy and dashboard (QEMU + Buildx).
- **Host-scoped Auth Vault:** Credentials stored per request host; `/vault?host=` and MCP `host` filter; parent-target filters include subdomain tokens; replay prefers host-specific then global.
- **Dashboard GraphQL panel:** Expandable operations tab with variables + last response.
- **Dashboard modules:** Split helpers into `dashboard/modules/` (`highlight`, `graphql`, `websocket`, `vault`).
- **Vault redaction modes:** `/vault` redacts token values by default; `?include_values=1` for secrets. MCP defaults to redacted.
- **Secret-safe SDK generation:** Strips vault payloads, last samples, WS frames, and GraphQL op payloads before OpenAPI Generator.
- **Multi-sample observation:** `x-hit-count`, `x-status-histogram`, `x-payload-samples` (last 5), `x-param-stats`.
- **Required / typed params:** Query params infer integer/bool/uuid; `required` after consistent observation (≥3 hits).
- **Session diff:** `GET|POST /sessions/diff` and MCP `shadowschema_session_diff`.
- **OpenAPI validate:** `GET|POST /validate-spec` and MCP `shadowschema_validate_spec`.
- **HAR import:** `POST /import-har`, dashboard **📥 HAR**, MCP `shadowschema_import_har`.
- **GraphQL operation index:** `x-graphql`, `x-graphql-operations`, `x-graphql-operation-names`.
- **Explore 2.0 (MCP):** `networkidle`, seed URLs, click selectors, allow_hosts.
- **Request body capture:** `x-last-request-body` + requestBody schema; replay uses request bodies only.
- **Real status codes:** Including empty `204` and 4xx/5xx with bodies.
- **Richer path templating:** ULID, ObjectId, undashed UUID, snowflake, hashes, base64url tokens; OpenAPI path params + `servers`.

### Fixed
- **Unique path param names:** `/users/1/posts/2` → `/users/{id}/posts/{id2}` (no duplicate `{id}`).
- **Vault host filter:** Parent targets (e.g. `example.com`) resolve credentials captured on subdomains (`api.example.com`).
- **Session switch/create data loss:** Flush in-memory spec to DB before creating or switching sessions.
- **Vault write failures:** Logged at warn level instead of silently ignored.
- **Export API auth:** Tokens accepted only via `Authorization: Bearer` or `X-ShadowSchema-Token` (query-string tokens rejected).
- **Dashboard XSS hardening:** Endpoint paths, params, and discovered domains use `textContent` instead of unescaped `innerHTML`.

### Changed
- **Default export omits secrets:** Security schemes without token values; use `?include_secrets=1` or `/vault`.
- **Host matching:** Exact host / subdomain rules (no substring false positives).
- **Session APIs:** Proper 4xx/5xx on create/switch/delete failures.
- **CORS:** Restricted allowlist (not `*`); compose binds MITM/export to `127.0.0.1`.
- **MCP:** Version `0.4.1` — 20 tools.
- **Compose:** MITM (`38080`) and export (`38081`) bound to localhost only.

## [1.1.3-beta.9] - 2026-07-08

### Added
- **HAR import:** `POST /import-har` accepts HAR 1.2 JSON (raw or multipart). Maps matching entries into the active session (schemas, vault, path dedupe). Dashboard **📥 HAR** button and MCP `shadowschema_import_har`.
- **GraphQL operation index:** GraphQL POSTs get `x-graphql`, `x-graphql-operations`, and `x-graphql-operation-names` (operationName, type, fields, variables, last response).
- **Explore 2.0 (MCP):** `networkidle` default wait, `seed_urls`, `click_selectors`, `same_origin_only`, `allow_hosts`, SPA frame navigation hooks, click counters.
- **Request body capture:** Intercepted request bodies stored as `x-last-request-body` with inferred `requestBody` schemas; replay scripts use request bodies only.
- **Real status codes:** Endpoints keyed by observed HTTP status (including empty `204`); 4xx/5xx with bodies mapped for error schemas.
- **Richer path templating:** ULID, Mongo ObjectId, undashed UUID, snowflake IDs, SHA hashes, and high-entropy base64url tokens; path parameters declared on OpenAPI operations.
- **OpenAPI `servers`:** Specs include `https://` base URL from the primary session target.
- **Export auth/CORS:** Optional `SHADOWSCHEMA_EXPORT_TOKEN`; restricted CORS origins (not `*`); compose binds `:38080`/`:38081` to `127.0.0.1`.
- **Auth vault coverage:** Cookie, Set-Cookie, CSRF/session headers (`X-Access-Token`, `X-CSRF-Token`, etc.).
- **Schema merge improvements:** Array item merging, nullable fields, `oneOf` on type conflicts, string `format` hints (uuid, date-time, email, uri).

### Changed
- **Default export omits secrets:** `/export-map` no longer embeds `x-shadowschema-vault` token values; use `?include_secrets=1` or `/vault`. Security schemes are still emitted.
- **Host matching:** Target domains use exact host / subdomain rules (no substring matching).
- **Session APIs:** Create/switch/delete return proper 4xx/5xx on failure instead of silent 200.
- **MCP:** Version `0.3.1` → tools expanded through later betas.

## [1.1.3-beta.8] - 2026-07-08

### Changed
- **Proxy Engine**: Migrated the core proxy engine from `elazarl/goproxy` to `go-mitmproxy`, bringing native support for HTTP/2 multiplexing and WebSocket frame interception.
- **CA Management**: Added automated migration logic to convert legacy `ca.crt` / `ca.key` files to the new `mitmproxy-ca-cert.pem` / `mitmproxy-ca.pem` names on startup, preserving trusted browser/OS certificate stores.
- **Go Standard Library**: Upgraded the project to compile with Go 1.26.5, resolving standard library vulnerabilities (GO-2026-5856, GO-2026-4970).

## [1.1.3-beta.7] - 2026-06-26

### Added
- **MCP docs:** Antigravity setup guide and `mcp/examples/antigravity-mcp.json` template.
- **MCP docs:** `SHADOWSCHEMA_AUTO_UPDATE` and remote-host URL guidance in agent setup docs.

### Fixed
- **MCP auto-update:** Skip quietly when the current git branch has no upstream (e.g. local-only `dev`) instead of logging `git rev-parse @{u}` failures.
- **MCP startup:** Document and recommend `node dist/index.js` instead of `npm start` as the MCP command — npm lifecycle banners on stdout break the stdio handshake and leave agents stuck on "initializing".

### Changed
- **MCP examples:** `dev-from-repo.json` and agent setup instructions now use `node dist/index.js` for all coding-agent MCP configs.

## [1.1.3-beta.6] - 2026-06-25

### Added
- **MCP Server**: Added background git auto-update and auto-compile capability, ensuring local workspace changes are automatically fetched, checked, and compiled without manual rebuilds. Enabled by default; can be disabled by setting `SHADOWSCHEMA_AUTO_UPDATE=false`.

## [1.1.3-beta.5] - 2026-06-24

### Fixed
- **Nginx Config**: Exposed missing API routes (`/health`, `/endpoints`, and `/export-replay`) to the proxy service block in `default.conf` to avoid fallback routing to the dashboard's HTML.
- **Node/ESM/Java**: Installed `default-jre-headless` and upgraded Node.js to `v20.x` in the Dockerfile to support OpenAPI SDK generation without Java missing or ESM dependency resolution errors.

## [1.1.3-beta.4] - 2026-06-24

### Fixed
- **Proxy/Tests**: Resolved `SQLITE_READONLY` race conditions during concurrent test runs by eliminating global process directory changes (`os.Chdir`), setting isolated SQLite test database paths, and introducing connection pooling serialization/PRAGMA busy timeouts.
- **Crawler**: Added the `--ignore-certificate-errors` Chromium launch argument to the Playwright crawler, enabling it to successfully bypass SSL validation in local proxy environments.

## [1.1.3-beta.3] - 2026-06-24

### Added
- **MCP server (`mcp/`):** Model Context Protocol adapter for coding agents — tools wrapping the export API for live API recon, endpoint polling, spec diff, Playwright crawl, and Python replay export.
- **Export API:** `GET /health`, `GET /endpoints`, `GET /endpoints/{path...}`, `GET/POST /export-replay`.
- **Docker:** Optional `mcp` sidecar service (`docker compose --profile mcp`).
- **Docs:** `mcp/docs/agent-setup.md`, `mcp/docs/recipes.md`, `todo.md`.

## [1.1.3-beta.2] - 2026-06-21

### Fixed
- **Proxy:** Shadow domain persistence no longer holds the global spec lock during database writes.

## [1.1.3-beta.1] - 2026-06-21

### Fixed
- **Shadow Domains:** Discovered domains are persisted per session and survive restarts and session switches.

## [1.1.3-beta.0] - 2026-06-17

Development branch opened for v1.1.3 on `dev`.

## [1.1.2] - 2026-06-17

### Added
- **Session rename:** `POST /sessions/rename` and **Rename** control in the Manage Sessions modal.
- **Dashboard QoL:** Endpoint sidebar sorted A→Z; method filter chips (All / GET / POST / WS); Vault **Copy** per credential; session **Updated** timestamps in Manage; export filenames use the session name (JSON + YAML).

### Changed
- **Hosted deployment:** Preview URL and operator stack configs removed from the public repo; private tester materials maintained outside git. Vite remote preview is opt-in via `VITE_PREVIEW_HOST`.

## [1.1.2-beta.1] - 2026-06-17

### Added
- **Session rename:** `POST /sessions/rename` and **Rename** control in the Manage Sessions modal.
- **Dashboard QoL:** Endpoint sidebar sorted A→Z; method filter chips (All / GET / POST / WS); Vault **Copy** per credential; session **Updated** timestamps in Manage; export filenames use the session name (JSON + YAML).

### Changed
- **Hosted deployment:** Preview URL and operator stack configs removed from the public repo; private tester materials maintained outside git. Vite remote preview is opt-in via `VITE_PREVIEW_HOST`.

## [1.1.2-beta.0] - 2026-06-17

Development branch opened for v1.1.2 on `dev`.

## [1.1.1] - 2026-06-17

Documentation-only stable release. No application code changes.

### Added
- **README screenshots:** Dashboard overview, endpoint detail, new session, Auth Vault, and Shadow Domains (`docs/screenshots/`).
- **Documentation:** Table of contents, architecture diagram, production checklist, troubleshooting guide, First 5 minutes walkthrough, OpenAPI export example, and Security & Data Handling section.
- **Doc tooling:** `scripts/seed-doc-demo.mjs`, `scripts/capture-doc-screenshots.mjs`, and `docker-compose.docs.yml` for local screenshot regeneration and alternate host ports.
- **CONTRIBUTING:** Release workflow and screenshot regeneration instructions.

### Changed
- **README:** Reorganized around Quick Start → Docker Deployment → Development; expanded Docker image tag guide (`:beta`, `:latest`, `:vX.Y.Z`) with stable/beta pinning examples.
- **`.env.example`:** Commented blocks for beta, pinned stable, and rolling `:latest` tags.
- **Troubleshooting:** arm64 GHCR pull errors and Docker `127.0.0.1` vs `host.docker.internal` upstream note.

## [1.1.1-beta.3] - 2026-06-17

Documentation-only release. No application code changes.

### Added
- **README screenshots:** Dashboard overview, endpoint detail, new session, Auth Vault, and Shadow Domains (`docs/screenshots/`), captured from a local Docker stack with synthetic traffic.
- **First 5 minutes** walkthrough, trimmed OpenAPI export example, and Security & Data Handling section.
- **Doc tooling:** `scripts/seed-doc-demo.mjs`, `scripts/capture-doc-screenshots.mjs`, and `docker-compose.docs.yml` (alternate host ports + arm64 local-build notes).

### Changed
- **CONTRIBUTING:** Screenshot regeneration workflow.
- **Troubleshooting:** arm64 GHCR pull errors and Docker `127.0.0.1` vs `host.docker.internal` upstream note.

## [1.1.1-beta.2] - 2026-06-17

Documentation-only release. No application code changes.

### Added
- **README:** Table of contents, architecture (mermaid traffic-flow diagram), production checklist, and troubleshooting table.
- **CONTRIBUTING:** Release workflow (`dev` → `:beta` → `main` → `:vX.Y.Z` tag).

## [1.1.1-beta.1] - 2026-06-17

Documentation-only release. No application code changes.

### Changed
- **README:** Reorganized around Quick Start → Docker Deployment → Hosted → Development. Expanded image tag guide (`:beta`, `:latest`, `:vX.Y.Z`), stable/beta pinning examples, stack layout, env vars, update/rollback, and running-image checks.
- **`.env.example`:** Commented blocks for beta, pinned stable, and rolling `:latest` tags.

## [1.1.1-beta.0] - 2026-06-17

Development branch opened for v1.1.1 on `dev`.

## [1.1.0] - 2026-06-17

Stable release of the v1.1.0 beta cycle.

### Added
- **WebSocket / WSS recon:** Upgrade detection, frame capture, directional message schemas, and dashboard inspection.
- **Auth Vault:** Automatic capture and export of auth headers/tokens from intercepted traffic.
- **SDK generation:** One-click Python, TypeScript, Go, and Rust client zips from the dashboard.
- **Docker / GHCR deployment:** Pre-built proxy and dashboard images with compose stacks for local and Traefik hosting.
- **PostgreSQL persistence:** Production Docker stacks store sessions in Postgres; SQLite remains for local dev.
- **CA cert download:** Dashboard button and `GET /ca-cert` for MITM root trust setup.
- **Test & CI hardening:** Proxy integration tests, export API coverage, `go vet`, and `gosec` in CI.

### Changed
- Dashboard serves a production Vite build behind nginx with same-origin export API proxying.
- Pure-Go SQLite driver (no CGO); CI and release binaries build without gcc.

### Fixed
- PostgreSQL `pgx` driver registration, proxy latency via debounced spec persistence, Traefik/Vite host blocking, and SDK path-traversal hardening.

## [1.1.0-beta.9] - 2026-06-17

### Fixed
- **Proxy latency:** Debounce spec persistence (default 2s) so intercepted traffic no longer blocks on a full Postgres `UPDATE` per request/WebSocket frame.

## [1.1.0-beta.8] - 2026-06-16

### Added
- **CA cert download:** Dashboard **🔒 CA Cert** button and `GET /ca-cert` export API endpoint serve `shadowschema-ca.crt` for browser trust setup.

### Changed
- Hosted deployment docs: Postgres stack layout, first-time setup, migration note from SQLite volumes.

## [1.1.0-beta.7] - 2026-06-16

### Fixed
- PostgreSQL driver registration: use `pgx` stdlib driver name so Docker/CI smoke tests connect successfully.
- Gosec G706 log-injection finding on SQLite path logging.
- CI workflow still required CGO/gcc after the SQLite driver swap.

## [1.1.0-beta.6] - 2026-06-16

### Added
- **PostgreSQL persistence:** Docker stacks now run a `postgres:16-alpine` service; the proxy connects via `DATABASE_URL`.
- **Database abstraction:** `internal/spec/database.go` supports PostgreSQL (production) and SQLite (local dev/tests).

### Changed
- Replaced CGO-based `go-sqlite3` with pure-Go `modernc.org/sqlite` for local development.
- Docker images no longer require SQLite libraries or `/app/data` volumes; only `shadowschema-certs` (CA) and `shadowschema-postgres` (sessions) persist.
- CI builds and tests run without CGO.

## [1.1.0-beta.5] - 2026-06-16

### Changed
- Root `docker-compose.yml` and README now use pre-built GHCR images (`:beta`) instead of compiling with `go run` at container start.
- Local Docker stack serves the production dashboard at `http://localhost:8080` with same-origin export API via nginx.

## [1.1.0-beta.4] - 2026-06-16

### Added
- **Docker CI:** Publishes `ghcr.io/notfixingit3/shadowschema:beta` and `shadowschema-dashboard:beta` on every push to `dev`.
- **Production Dockerfiles:** Multi-stage proxy image (pre-built Go binary + Node for SDK generation) and static dashboard image (Vite build + nginx).

### Changed
- Private hosted stack now pulls GHCR `:beta` images instead of compiling with `go run` on the server.
- Dashboard preview serves a production Vite build instead of the Vite dev server.

## [1.1.0-beta.3] - 2026-06-16

### Added
- **Go and Rust SDK generation:** Dashboard and `/generate-sdk` now support OpenAPI Generator `go` and `rust` targets alongside Python and TypeScript.

## [1.1.0-beta.2] - 2026-06-16

### Added
- **Private hosted stack:** Traefik + nginx + docker-compose deployment configs (maintained outside the public repo).
- **Vite dev proxy:** Dashboard dev server proxies export API routes to `:38081` for same-origin local development.

### Changed
- Dashboard uses same-origin API URLs (`VITE_API_URL`) so the export API works behind a reverse proxy.
- Welcome screen shows the live proxy hostname (e.g. `notfixingit:38080`) instead of hardcoded `localhost`.
- Root `docker-compose.yml` sets `GOTOOLCHAIN=auto` for Go 1.26+ module compatibility.

### Fixed
- Vite host blocking behind Traefik: nginx sends `Host: localhost` upstream; `allowedHosts` and HMR configured for HTTPS preview.

## [1.1.0-beta.1] - 2026-06-16

### Added
- **Proxy integration tests:** `main_test.go` covers port availability, JSON interception, vault capture, WebSocket upgrade registration, and discovered-domain tracking through the live MITM proxy.
- **Export API test coverage:** HTTP tests for session list/create/switch/delete, add-target, discovered domains, YAML export, CORS preflight, and SDK zip generation.
- **Spec manager unit tests:** Ignore rules, HTTP methods, non-JSON payloads, query/header capture, target matching, and `ExportJSON` file output.
- **Isolated test databases:** Spec and main tests run in per-test temp directories to avoid polluting `./shadowschema.db`.

### Changed
- Extracted `newProxyServer()` from `main()` so the proxy pipeline is testable without starting the full process.
- SDK generation moved to `internal/spec/sdk.go` with allowlisted languages and root-scoped zip reads via `os.OpenRoot`.

### Security
- CI now enforces `go vet` and `gosec` on every push and PR.
- SDK zip generation hardened against path traversal; generated files use `0600` permissions.

## [1.1.0-beta.0] - 2026-06-16

### Added
- **WebSocket / WSS Support:** Detects upgrade handshakes on target domains, maps them in the dashboard as `WS` endpoints, and tags them with `x-websocket: true` in exported OpenAPI specs.
- **WebSocket Frame Inspection:** Taps post-101 connections to capture text/binary frames, stores recent frame history (`x-websocket-frames`), and infers evolving JSON message schemas. Supports RFC 6455 fragment reassembly, control-frame capture (ping/pong/close), binary payloads, and per-endpoint live stats (`x-websocket-stats`).
- **Directional WebSocket Schemas:** Separate inbound (`x-websocket-message-schema-in`) and outbound (`x-websocket-message-schema-out`) payload shape inference.
- **Legacy Migration:** Automatically migrates older `trace`-based WebSocket entries in SQLite sessions to `get` + `x-websocket` on load.
- **SDK Safety:** OpenAPI SDK generation excludes WebSocket endpoints and reports omissions via the `X-ShadowSchema-WebSocket-Excluded` response header.
- **Vault-Aware Replay:** `/export-map` embeds captured Auth Vault credentials (`x-shadowschema-vault`) and OpenAPI `securitySchemes`; Python replay scripts auto-inject vault headers.
- **Auth Vault:** Automatic capture and dashboard review of `Authorization`, API keys, and session tokens from intercepted traffic.
- **YAML Export & SDK Generation:** One-click OpenAPI YAML export and Python/TypeScript SDK zip downloads from the dashboard.

### Changed
- WebSocket endpoints use `GET` + `x-websocket` instead of overloading OpenAPI `TRACE`.
- Dashboard WebSocket detail view shows live frame stats, a frame log, and split inbound/outbound schemas.

### Fixed
- Dashboard detail panel now scrolls back to the top when selecting a different endpoint from the sidebar.

## [1.0.0] - 2026-06-16

### Added
- **Core Engine:** Automated HTTP/HTTPS proxy using `elazarl/goproxy`.
- **Security:** Dynamic CA generation with `crypto/x509` and automatic trust bridging.
- **Routing:** Basic API path deduplication using regular expressions (`/{uuid}`, `/{id}`, `/{year}`).
- **Schema Mapping:** JSON schema inference engine capable of automated type detection and recursive schema evolution.
- **Data Persistence:** SQLite integration to persist OpenAPI specifications across restarts (`shadowschema.db`).
- **Telemetry:** Proxy intercepts and maps URL query parameters and custom HTTP headers automatically.
- **UI:** Real-time glassmorphism-styled Vite + Vanilla JS web dashboard.
- **Exporting:** OpenAPI specification management with background export server on `:38081` and CORS support.
- **Shadow Domains:** Out-of-scope domain discovery with one-click target expansion.
- **Noise Cancellation:** Regex-based ignore rules for static assets and telemetry paths.
- **Python Replay:** One-click copy of intercepted endpoints as Python `requests` scripts.

### Changed
- Moved default proxy port to `:38080` and export port to `:38081` to prevent standard port collisions.