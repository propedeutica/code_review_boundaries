# Boundary Visualizer

[![Elixir](https://img.shields.io/badge/Elixir-1.18-purple.svg)](https://elixir-lang.org)
[![Phoenix LiveView](https://img.shields.io/badge/Phoenix%20LiveView-1.8-orange.svg)](https://phoenixframework.org)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-blue.svg)](https://www.postgresql.org)
[![Docker Compose](https://img.shields.io/badge/Docker%20Compose-v2-2496ED.svg)](https://docs.docker.com/compose/)
[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE)

> **Architectural contracts, real-time PR diff visualization, test coverage mapping, and automated CVE backport gating for multi-repository engineering teams.**

---

## What is Boundary Visualizer?

**Boundary Visualizer** is a multi-user web application and CI/CD automation platform built in **Elixir / Phoenix LiveView**. It solves one of the hardest problems in modern software development: **safely reviewing and releasing changes across interconnected services without breaking architectural contracts or shipping unpatched vulnerabilities.**

Whether your team builds in **Go, Elixir, Rust, or Protobuf/gRPC**, Boundary Visualizer parses source-controlled contracts inside each repository's `.review/` directory to construct an interactive, live-updating dependency and contract graph.

```text
┌─────────────────────────────────────────────────────────────────────────────┐
│ 1. Day-to-Day Review GUI (Phoenix LiveView + Cytoscape)                    │
│    • Interactive directed graph canvas showing exact boundary modifications │
│    • Real-time PR review SLA aging alerts (<24h, 24–48h, >48h stale)       │
│    • High-risk "Focus Items" (breaking arities, changed gRPC field numbers) │
│    • Live Bugzilla issue tracking and linked GitHub traceability            │
└──────────────────────────────────────┬──────────────────────────────────────┘
                                       │ Shared Postgres & .review/ State
                                       ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ 2. CI/CD & Release Automation (Headless CLI / Reusable Action)              │
│    • PR Contract Gate: Asserts every modified node has passing test runs    │
│    • Release Gate: Verifies zero pending CVE backports on release branches  │
│    • Automated Changelogs: Generates GitHub Releases & OBS/RPM .changes     │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Why Boundary Visualizer?

In fast-moving codebases and microservice ecosystems:
1. **Breaking changes slip into production:** Modifying a function signature in Elixir, adding a field number in Protobuf, or changing an internal GenServer state schema can break downstream callers without obvious compile-time errors.
2. **Untested changes get merged:** Code coverage metrics tell you how many lines ran, but not whether the **modified boundary contract itself** was verified by a passing test.
3. **PR review latency accumulates:** Reviewers don't know which PRs are aging out of SLA or which specific files require deep scrutiny.
4. **CVE backport tracking is painful:** Teams maintain multiple maintenance branches (`main`, `release`, `release-1.x`). Tracking which commits patch which Bugzilla CVEs across branches often requires tedious manual spreadsheets.

**Boundary Visualizer bridges all of this into a single, unified workflow.**

---

## Key Features

### 🔍 Interactive PR Review Canvas (Mode 1)
- **Directed Boundary Graph**: Renders components as a directed acyclic graph (DAG) colored by status:
  - 🟢 **Added** (`#10b981`) — New service endpoints or modules.
  - 🟡 **Modified** (`#f59e0b`) — Backward-compatible changes.
  - 🔴 **Breaking** (`#ef4444`) — Function arity changes, changed return tuples, deleted RPC methods.
  - 🟠 **Impacted** (`#d97706` dashed) — Callers affected across language boundaries (e.g. Go client calling Elixir gRPC server).
  - ⚪ **Unchanged** (`#64748b`) — Surrounding context nodes.
- **4-Tab Boundary Inspection Drawer**: Clicking any graph node slides out deep contextual insights:
  1. **Boundary Diff**: `previous_type -> current_type`, gRPC RPC method types, status codes, and field number diffs.
  2. **Deep State & Process Flow**: Internal state schemas, state machine transitions (`from -> event -> to`), and error contracts.
  3. **Tests & Diagnostics**: Mapped test suites (`e2e`, `regression`, `unit`), execution status, local rerun commands, and step-by-step fix recipes.
  4. **Traceability & CVEs**: Linked Bugzilla bugs with live status pills and GitHub issue links.
- **SLA Aging Clock**: Real-time timer indicating elapsed wait time since review request:
  - `< 24h`: Emerald pill (`Waiting: 4h`)
  - `24–48h`: Amber pill (`Waiting: 1d 3h`)
  - `> 48h`: Pulsing rose pill (`Waiting: 3d 2h — Stale`)
- **Review Focus Bar**: Automatically highlights high-risk items requiring detailed engineering review.

### 🛡️ CI/CD Gates & Release Gating (Mode 2 & 3)
- **PR Check (`mix boundary.check`)**: Exits with code `1` if any modified component lacks a passing test in `.review/runs/latest.json`, or code `2` on breaking contract changes.
- **Release Gate (`mix boundary.release_gate`)**: Fails deployment or release tagging if any CVE affecting the target branch remains in `pending_backport` status.
- **Automated Changelog (`mix boundary.release_notes`)**: Automatically generates formatted GitHub Release notes or Open Build Service (OBS) `.changes` RPM changelogs from resolved CVE entries.

### 🔒 Enterprise Multi-User RBAC & Zero-CORS Architecture
- **Zero Browser CORS Calls**: All communication with GitHub and Bugzilla runs server-side via `Req`.
- **Admin Bootstrapping**: The first team member to log in via GitHub OAuth is automatically granted the global Admin role.
- **Personal Integrations**: Each developer maintains their personal Bugzilla API key in `/settings/integrations`, ensuring bug updates and comments are properly attributed to the individual.

---

## How It Works

Tracked repositories check in a lightweight `.review/` directory at their root:

```text
your-repository/
└── .review/
    ├── boundaries.json     # Component interfaces, gRPC RPCs & type signatures
    ├── cves.json           # Tracked CVEs, Bugzilla IDs & branch status matrix
    └── runs/
        └── latest.json     # Test execution results mapped by component ID
```

### 1. `.review/boundaries.json` Example
```json
{
  "version": "1.0.0",
  "repository": "CodeReview/boundary_visualizer",
  "branch": "feature/grpc-auth",
  "pull_request": { "number": 142, "title": "Add gRPC Auth Bridge" },
  "components": [
    {
      "id": "AuthService.Login",
      "language": "proto",
      "type": "grpc_method",
      "status": "modified",
      "file": "proto/auth.proto",
      "field_number_changes": [{ "field": "token_ttl", "old_number": null, "new_number": 3 }],
      "review_focus": {
        "requires_detailed_review": true,
        "reasons": ["gRPC field number added"]
      }
    }
  ],
  "relationships": []
}
```

### 2. `.review/cves.json` Example
```json
{
  "version": "1.0.0",
  "entries": [
    {
      "cve_id": "CVE-2026-9876",
      "bugzilla_id": 234567,
      "summary": "Improper token validation in gRPC auth bridge",
      "severity": "critical",
      "is_open": false,
      "bugzilla_status": "RESOLVED",
      "resolution": "FIXED",
      "branches": {
        "main": { "status": "fixed", "commit_sha": "d4e5f6", "fixed_without_cve_ref": true },
        "release": { "status": "pending_backport", "backport_pr": 215, "cherry_pick_command": "git cherry-pick -x d4e5f6" }
      }
    }
  ]
}
```

---

## Quickstart

### Option A: Run with Docker Compose (Recommended)

Requires **Docker Engine `>= 20.10.0`** and **Docker Compose `>= v2.0.0`** (Compose file format `3.8`).

```bash
# 1. Start the web application and PostgreSQL database
docker compose up -d --build

# 2. View logs
docker compose logs -f web
```

- **Web UI:** [`http://localhost:4000`](http://localhost:4000)
- **Health Check:** [`http://localhost:4000/api/health`](http://localhost:4000/api/health) (runs read-only `SELECT 1` against PostgreSQL)

### Option B: Run Locally with Native Elixir

**Prerequisites:** Elixir `>= 1.17`, Erlang/OTP `>= 27`, PostgreSQL `>= 14`, Node.js `>= 20`.

```bash
cd boundary_visualizer

# Setup dependencies, run database migrations, and build assets
mix setup

# Launch Phoenix server
mix phx.server
```

---

## Reusing an Existing PostgreSQL Database

You do not need to run the bundled database container. Boundary Visualizer connects to any existing PostgreSQL instance via `DATABASE_URL`:

```bash
DATABASE_URL="ecto://<USER>:<PASSWORD>@<HOST>:<PORT>/<DATABASE_NAME>"
```

On container boot, `entrypoint.sh` automatically executes:
```bash
bin/boundary_visualizer eval "BoundaryVisualizer.ReleaseTasks.migrate()"
```
This applies only the application's tables without touching any other tables in your existing database.

- **Host PostgreSQL (`localhost:5432`):** Use `host.docker.internal:5432` with `--add-host=host.docker.internal:host-gateway`.
- **Existing Docker Container:** Connect `web` to your database's Docker network and set `DATABASE_URL="ecto://postgres:pass@<container_name>:5432/<db_name>"`.
- **Cloud / Remote Database (AWS RDS):** Set `DATABASE_URL="ecto://user:pass@remote-host:5432/dbname?ssl=true"`.

---

## HTTPS & Production Deployment

- **Reverse Proxy TLS Termination (Recommended):** Deploy behind Caddy, Nginx, Traefik, AWS ALB, Cloudflare, or Kubernetes Ingress. The proxy handles TLS termination and forwards traffic with `X-Forwarded-Proto: https`. Phoenix automatically enables HSTS, rewrites URLs to `https://`, and upgrades LiveView WebSockets to `wss://`.
- **Direct Container TLS:** Mount your certificate and private key, and set `SSL_CERT_PATH="/app/certs/server.crt"` and `SSL_KEY_PATH="/app/certs/server.key"`.
- **Health Check Safety:** `/api/health` is excluded from forced SSL redirects so load balancers don't hit 301 redirect loops on HTTP probes.

---

## Environment Variables

| Variable | Description | Example |
| :--- | :--- | :--- |
| `DATABASE_URL` | PostgreSQL connection URL | `ecto://postgres:postgres@localhost/boundary_visualizer_dev` |
| `SECRET_KEY_BASE` | Secret key for session encryption | `mix phx.gen.secret` |
| `PHX_HOST` | Hostname for production URLs & SSL | `boundary.your-company.com` |
| `PORT` | HTTP port to listen on | `4000` |
| `GITHUB_CLIENT_ID` | GitHub OAuth App Client ID | `Ov23li...` |
| `GITHUB_CLIENT_SECRET` | GitHub OAuth App Secret | `9a8b7c...` |
| `GITHUB_ALLOWED_ORG` | *(Optional)* Restrict login to org members | `your-org-name` |
| `GITHUB_TOKEN` | Service PAT for background sync | `ghp_...` |
| `GITHUB_WEBHOOK_SECRET`| Secret for GitHub webhook HMAC verification | `random_secret_string` |
| `BUGZILLA_INSTANCE_URL`| Bugzilla REST API v1 endpoint | `https://bugzilla.suse.com/rest` |

---

## Headless CI/CD Tasks

Run these CLI tasks in GitHub Actions or any CI/CD pipeline:

```bash
# 1. Validate PR boundaries and ensure every changed component has passing tests
mix boundary.check --boundaries .review/boundaries.json --run .review/runs/latest.json

# 2. Assert zero pending CVE backports before tagging a release
mix boundary.release_gate --cves .review/cves.json --run .review/runs/latest.json --branch release

# 3. Generate release notes and SUSE OBS RPM changelogs
mix boundary.release_notes --cves .review/cves.json --branch main --format markdown
mix boundary.release_notes --cves .review/cves.json --branch release --format rpm_changes
```

---

## Testing & Quality Assurance

```bash
cd boundary_visualizer

# Run full precommit suite (compiles with warnings-as-errors, formats code, runs all tests)
mix precommit

# Run ExUnit tests
mix test

# Run strict Credo code quality analysis
mix credo --strict

# Run Sobelow security audit
mix sobelow
```

---

## Documentation Index

Detailed architectural specs and schemas are available in [`boundary_visualizer/docs/`](boundary_visualizer/docs/):

1. [`docs/01-architecture.md`](boundary_visualizer/docs/01-architecture.md) — Operational modes, stack, and module layout.
2. [`docs/02-schemas.md`](boundary_visualizer/docs/02-schemas.md) — Ecto migrations and exact `.review/` JSON contracts.
3. [`docs/03-auth-and-integrations.md`](boundary_visualizer/docs/03-auth-and-integrations.md) — GitHub OAuth, Bugzilla REST client, and webhooks.
4. [`docs/04-ui-and-graph.md`](boundary_visualizer/docs/04-ui-and-graph.md) — LiveViews, Cytoscape/Dagre DAG canvas, and PubSub.
5. [`docs/05-agent-workflow.md`](boundary_visualizer/docs/05-agent-workflow.md) — Agent protocol for maintaining `.review/` files.
6. [`docs/06-phase-plan.md`](boundary_visualizer/docs/06-phase-plan.md) — Implementation roadmap and phase checklist.
7. [`docs/07-existing-codebase-bootstrapping.md`](boundary_visualizer/docs/07-existing-codebase-bootstrapping.md) — Bootstrapping existing repositories.
8. [`docs/08-deployment.md`](boundary_visualizer/docs/08-deployment.md) — Production deployment, HTTPS, and containers.
9. [`docs/09-documentation-standards-for-ai.md`](boundary_visualizer/docs/09-documentation-standards-for-ai.md) — Documentation standards.
10. [`docs/10-state-machines.md`](boundary_visualizer/docs/10-state-machines.md) — State machine specifications for critical workflows.
11. [`docs/11-ecosystem-relationships.md`](boundary_visualizer/docs/11-ecosystem-relationships.md) — Cross-repo dependencies and gRPC contracts.

---

## License

Licensed under the [Apache License, Version 2.0](LICENSE).
