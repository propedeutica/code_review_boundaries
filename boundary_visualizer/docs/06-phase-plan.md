# 06 — Project Phase Plan

This document outlines the sequential implementation roadmap for **Boundary Visualizer**, taking it from scaffolding through production readiness for both interactive LiveView usage and automated CI/CD release gating (Trento-compatible).

---

## Phase 0: Project Foundation & Domain Schemas
**Goal**: Initialize the Phoenix LiveView application, establish test harness & code standards, and create Ecto migrations.

- [x] **0.1. Scaffold Application**: Complete.
- [x] **0.2. Database Migrations & Schemas**: Complete.
- [x] **0.3. Quality & CI Tooling**: Complete.

---

## Phase 1: Ingestion Engine & Headless CLI Tasks
**Goal**: Build the core data ingestion pipeline and CLI tools to allow execution inside CI workflows.

- [x] **1.1. Review Ingestion Context (`BoundaryVisualizer.Review.Ingestion`)**: Complete.
- [x] **1.2. PR Check CLI Task (`mix boundary.check`)**: Complete.
- [x] **1.3. Release Gate CLI Task (`mix boundary.release_gate`)**: Complete.
- [x] **1.4. Release Notes Generator (`mix boundary.release_notes`)**: Complete.

---

## Phase 2: GitHub & Bugzilla Integrations
**Goal**: Enable server-side data synchronization and webhook event handling without browser CORS calls.

- [x] **2.1. Authentication & Authorization Architecture**: Complete. Per-user settings and global Admin roles are implemented.
- [x] **2.2. GitHub REST Client Implementation (`github_client.ex`)**: Complete.
- [x] **2.3. Bugzilla REST Client Implementation (`bugzilla_client.ex`)**: Complete.
- [x] **2.4. Webhooks & Background Sync (`Oban`)**: Complete.

---

## Phase 3: Mode 1 — Day-to-Day PR Review GUI
**Goal**: Build the interactive LiveView interface for reviewing PR diffs, review urgency, and open issues.

- [x] **3.1. Cytoscape + Dagre JS Graph Hook (`boundary_graph.js`)**: Complete. Supports LR layout, node status styling (`added`, `modified`, `breaking`, `impacted`, `unchanged`), tap selection, and real-time updates.
- [x] **3.2. PR Review LiveView (`review_live.ex`)**: Complete. Displays PR SLA aging banner (<24h, 24-48h, >48h stale), reviewer badges, open Bugzilla issue count, and review focus items.
- [x] **3.3. Boundary Drawer Component**: Complete. Interactive 4-tab inspection drawer covering Boundary Diff, Deep State & Process Flow, Tests & Diagnostics, and Traceability & Open Bugs.
- [x] **3.4. Real-time PubSub Sync**: Complete. Subscribed to `"repo:#{repo_id}"` for instant multi-user synchronization.

---

## Phase 4: SBOM Generation, Comparison & OSV CVE Integration
**Goal**: Integrate an SBOM generator, parse dependency trees, compare SBOM diffs across PRs, and map transitive dependencies to upstream CVE databases.

- [ ] **4.1. SBOM Generation & Parsing**:
  - Integrate a CI tool (e.g., `mix sbom` or `syft`) to produce `.review/sbom.json`.
  - Add schema validator in `BoundaryVisualizer.Review.Ingestion.Validator` for SBOM parsing.
- [ ] **4.2. SBOM Comparator**:
  - Implement an engine to diff the `latest.json` SBOM against the target branch SBOM.
  - Highlight added, removed, and upgraded packages within the PR review GUI.
- [ ] **4.3. Vulnerability Data Source Integration (`osv_client.ex`)**:
  - Create a client for `https://api.osv.dev/v1/query` to check components against known CVEs.
- [ ] **4.4. Bugzilla Correlation Worker**:
  - Create an Oban worker (`SbomVulnerabilitySync`) that cross-references found CVEs against Bugzilla to find existing tracking tickets.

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
