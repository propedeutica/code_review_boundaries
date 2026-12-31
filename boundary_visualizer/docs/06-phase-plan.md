# 06 — Project Phase Plan

This document outlines the sequential implementation roadmap for **Boundary Visualizer**, taking it from scaffolding through production readiness for both interactive LiveView usage and automated CI/CD release gating (Trento-compatible).

---

## Phase 0: Project Foundation & Domain Schemas
**Goal**: Initialize the Phoenix LiveView application, establish test harness & code standards, and create Ecto migrations.

- [x] **0.1. Scaffold Application**:
  - Run `mix phx.new boundary_visualizer --database postgres --live`.
  - Add core dependencies to `mix.exs`: `req`, `ueberauth`, `ueberauth_github`, `oban`, `jason`.
  - Configure assets and install npm dependencies (`cytoscape`, `cytoscape-dagre`).
- [x] **0.2. Database Migrations & Schemas**:
  - `users` (GitHub identity and session).
  - `repositories` (tracked branches, sync timestamps).
  - `pull_requests` (PR status, opened/updated timestamps, review wait time, focus items).
  - `boundary_snapshots` (JSONB components, relationships, references).
  - `test_runs` (JSONB environment, summary, results).
  - `cve_entries` (Bugzilla status, `is_open`, branch status matrix, backport commands).
  - `release_deltas` (tag comparisons, applicable vs. fixed CVEs, RPM changelog).
- [x] **0.3. Quality & CI Tooling**:
  - Configure `credo`, `dialyxir`, `sobelow`, and `excoveralls` (enforcing >=80% test coverage).
  - Add contract validators for `.review/boundaries.json`, `.review/cves.json`, and `.review/runs/*.json`.

---

## Phase 1: Ingestion Engine & Headless CLI Tasks
**Goal**: Build the core data ingestion pipeline and CLI tools to allow execution inside CI workflows.

- [x] **1.1. Review Ingestion Context (`BoundaryVisualizer.Review.Ingestion`)**:
  - Parser for `.review/` files with JSON schema validation.
  - Snapshot diff engine (detecting `added`, `modified`, `breaking`, `removed`, `impacted` nodes).
  - Test mapping validator (verifying that every modified/impacted component maps to passing tests in `latest.json`).
- [x] **1.2. PR Check CLI Task (`mix boundary.check`)**:
  - Headless runner for GitHub Actions PR checks.
  - Exits with code `0` (pass), `1` (untested boundary), or `2` (breaking contract change).
  - Generates sticky PR markdown comment summary.
- [x] **1.3. Release Gate CLI Task (`mix boundary.release_gate`)**:
  - Checks target release branch for zero pending CVE backports and passing test runs.
- [x] **1.4. Release Notes Generator (`mix boundary.release_notes`)**:
  - Generates GitHub Release Markdown and SUSE OBS `.changes` RPM changelog format.

---

## Phase 2: GitHub & Bugzilla Integrations
**Goal**: Enable server-side data synchronization and webhook event handling without browser CORS calls.

- [x] **2.1. Authentication & Authorization Architecture**:
  - Updated design: Users authenticate via Ueberauth GitHub OAuth flow (`auth_controller.ex`).
  - Updated design: Background jobs and server-side repo syncing use a Server PAT / GitHub App token (configured via environment variables) to fetch data across all org repositories. Bugzilla uses an API Key (`BUGZILLA_API_KEY`).
- [x] **2.2. GitHub REST Client Implementation (`github_client.ex`)**:
  - Implement fetching PR metadata (`created_at`, `updated_at`, `requested_reviewers`) using the server token.
  - Implement fetching reviews and compute `calculate_review_wait_time/2`.
  - Implement org repo synchronization (`list_org_repos`) using the server token.
- [x] **2.3. Bugzilla REST Client Implementation (`bugzilla_client.ex`)**:
  - Implement fetching bug records by ID (`/rest/bug?id=...`).
  - Resolve `is_open` status (`NEW`, `ASSIGNED`, `REOPENED`, `RESOLVED`, `CLOSED`).
- [x] **2.4. Webhooks & Background Sync (`Oban`)**:
  - `WebhookController`: HMAC verification (`X-Hub-Signature-256`) for `pull_request`, `pull_request_review`, and `push`.
  - `SyncWorker`: Periodic job for PR review SLA tracking and Bugzilla bug status refresh.

---

## Phase 3: Mode 1 — Day-to-Day PR Review GUI
**Goal**: Build the interactive LiveView interface for reviewing PR diffs, review urgency, and open issues.

- [ ] **3.1. Cytoscape + Dagre JS Graph Hook (`boundary_graph.js`)**:
  - `rankDir: 'LR'` directed graph canvas.
  - Node status styling (`added`, `modified`, `breaking`, `impacted`, `unchanged`).
  - Tap event push (`select_node`) and live event updates (`graph_updated`).
- [ ] **3.2. PR Review LiveView (`review_live.ex`)**:
  - Run selector dropdown and filter controls (status, language, labels).
  - PR Status & Review Aging Banner (`summary_strip.ex`) with green/amber/pulsing red SLA pills and reviewer avatars.
  - "Review Focus Items" panel (high-risk signature changes, gRPC field numbers, untested nodes).
- [ ] **3.3. Boundary Drawer Component (`boundary_drawer.ex`)**:
  - Tab 1: Boundary Diff (side-by-side types, gRPC details, impacted callers).
  - Tab 2: Tests (commands, suite grouping, failure excerpts).
  - Tab 3: Traceability (linked Bugzilla bugs with live status pills, GitHub issues).
- [ ] **3.4. Real-time PubSub Sync**:
  - Subscribe LiveView to `"repo:#{repo_id}"` for immediate updates on PR events and snapshot uploads.

---

## Phase 4: SBOM Generation & OSV CVE Integration
**Goal**: Integrate an SBOM generator and map transitive dependencies to upstream CVE databases.

- [ ] **4.1. SBOM Generation & Parsing**:
  - Integrate a CI tool (e.g., `mix sbom` or `syft`) to produce `.review/sbom.json`.
  - Add schema validator in `BoundaryVisualizer.Review.Ingestion.Validator` for SBOM parsing.
- [ ] **4.2. Vulnerability Data Source Integration (`osv_client.ex`)**:
  - Create a client for `https://api.osv.dev/v1/query` to check components against known CVEs.
- [ ] **4.3. Bugzilla Correlation Worker**:
  - Create an Oban worker (`SbomVulnerabilitySync`) that cross-references found CVEs against Bugzilla to find existing tracking tickets.
- [ ] **4.4. CI/CD Release Gate Enforcement**:
  - Update `mix boundary.release_gate` to check for OSV-identified critical vulnerabilities without merged backports.

---

## Phase 5: Mode 2 — Release Creation & CVE Accounting
**Goal**: Build the release preparation dashboard and automated changelog tools.

- [ ] **5.1. Release Delta LiveView (`release_delta_live.ex`)**:
  - Tag selector (`from_tag` → `to_tag`).
  - Package version bump comparison table.
  - Label summary with repository hex colors.
- [ ] **5.2. Release CVE Accounting Panel**:
  - CVEs Fixed in this Release (Bugzilla link, commit SHA, verified test run).
  - CVEs Applicable to Scope (all advisories impacting changed packages).
  - CVEs Still Open / Unresolved (vulnerabilities remaining unpatched).
- [ ] **5.3. Changelog Export Tools**:
  - One-click "Copy Release Notes (Markdown)".
  - One-click "Copy OBS / RPM Changelog" (using `obs_changeset.ex`).

---

## Phase 6: Mode 3 — Release Backports & Branch Matrix
**Goal**: Build cross-branch CVE vulnerability matrix and backport tracking.

- [ ] **6.1. CVE Matrix LiveView (`cve_matrix_live.ex`)**:
  - Cross-branch matrix table (rows = CVEs, columns = `main`, `release`, `release.x`, `Bugzilla`).
  - `"Fixed in main (No commit ref)"` badge for non-invasive backport tracking.
  - Direct links to backport PRs (matching Trento's `backport-pr.yaml`).
- [ ] **6.2. One-Click Backport Actions**:
  - One-click copy for `cherry_pick_command` (`git cherry-pick -x <sha>`).
  - Filter toggle: `[ All | Pending Backports Only | Open Bugs Only ]`.
- [ ] **6.3. Backport Gate Enforcement**:
  - Integrate with `mix boundary.release_gate` to fail release candidate builds on maintenance branches if pending backports exist.

---

## Phase 7: Trento CI/CD Integration & End-to-End Hardening
**Goal**: Create reusable GitHub Action, validate against real Trento repositories, and enforce production quality standards.

- [ ] **7.1. Reusable GitHub Action (`.github/workflows/boundary-ci.yaml`)**:
  - Packaged action for Trento repos (`trento-web`, `trento-agent`, `contracts`).
- [ ] **7.2. Multi-Tab Real-time PubSub Verification**:
  - Automated tests verifying multi-user synchronization when PRs are reviewed or webhooks arrive.
- [ ] **7.3. Production Hardening**:
  - Achieve >=80% test coverage across all contexts and LiveViews.
  - Zero Dialyzer warnings, clean Sobelow security audit.
  - Complete operational documentation and Docker / Helm deployment assets.

---

## Phase 8: AI-Assisted Security & Code Reviews
**Goal**: Integrate AI agents (e.g., Gemini) to provide automated, context-aware PR reviews, verify documentation accuracy, and enforce boundary rules.

- [ ] **8.1. AI Security Review Trigger (Copilot/Gemini Bot)**:
  - React to GitHub Webhooks for PR opens/pushes by invoking an LLM with the `.review/boundaries.json` delta.
  - Ask the AI to perform a specialized security analysis on changed components (identifying new attack surfaces or untested boundaries).
- [ ] **8.2. Automated Documentation Drift Verification**:
  - Implement a stage that requires the AI to compare `.ex`/`.exs` code diffs against the `docs/` Markdown diffs.
  - If the logic changed without corresponding architecture/schema documentation updates, generate a blocking review comment requesting documentation.
- [ ] **8.3. SBOM Delta Security Audit**:
  - Pass the SBOM dependency delta to the AI reviewer to flag risky third-party package additions (e.g., unmaintained libraries or confusing package names indicative of typosquatting) before they reach the main branch.
