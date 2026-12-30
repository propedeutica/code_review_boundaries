# 04 — LiveViews, UI Workflows & Real-Time PubSub

The Boundary Visualizer GUI is organized around three primary operational workflows:

---

## Workflow 1: Day-to-Day PR Review (`review_live.ex`)
Assists engineers, leads, and reviewers in evaluating incoming Pull Requests:

### A. PR Status & Aging Banner (`summary_strip.ex`)
- **PR Identification**: Number, title, author, base/head branch pills.
- **Timing & Aging Badges**:
  - `Opened`: e.g. `"Opened 3d ago by @dev"`.
  - `Last Updated`: e.g. `"Updated 45m ago (commit a1b2c3d)"`.
  - `Waiting for Review`: Displays elapsed time since review requested.
    - `< 24h`: Emerald pill (`"Waiting: 4h"`)
    - `24–48h`: Amber pill (`"Waiting: 1d 4h"`)
    - `> 48h`: Pulsing rose pill (`"Waiting: 3d 2h — Stale"`)
  - `Pending Reviewers`: Avatars of requested reviewers who haven't approved yet.
- **Open Bugs & Issues Strip**:
  - Count of linked GitHub issues and Bugzilla bugs.
  - Highlights blockers: `[3 Open Issues | 1 Critical Bugzilla Bug (#234567)]`.

### B. What Needs Detailed Review ("Focus Items")
- A dedicated **"Review Focus"** panel highlights components with high-risk changes:
  - Breaking API or function signature changes (e.g. arity changes, changed return types).
  - Protobuf/gRPC field number changes or new error status codes.
  - Components with **missing or failing regression/E2E tests**.
  - Impacted callers spanning language bridges (e.g. Go client calling Elixir gRPC server).

### C. Boundary Diff Canvas (Cytoscape + Dagre Hook)
- Directed graph of all components in the PR:
  - `added`: emerald solid border (`#10b981`)
  - `modified`: amber solid border (`#f59e0b`)
  - `breaking`: red solid 2px (`#ef4444`)
  - `impacted`: amber dashed 2px (`#d97706`)
  - `unchanged`: dimmed slate (`#64748b`)
- Selecting any node opens the **Boundary Drawer** (`boundary_drawer.ex`).

### D. `boundary_drawer.ex` (4 Tabs)
1. **Boundary Diff**:
   - Exact type change: `previous_type → current_type`.
   - gRPC `rpc_type`, field numbers, status code diffs.
   - Impacted neighbor nodes and downstream callers.
2. **Deep State & Process Flow (In-Depth Inspection)**:
   - **Internal State Schema**: Struct fields, types, and active state invariants (e.g. `%State{session_cache: map(), active_connections: int}`).
   - **Process Execution Flow**: Step-by-step numbered sequence showing actions and side effects (DB writes, pubsub broadcasts).
   - **State Machine Transitions**: Interactive diagram/table of valid state transitions (`from → event → to [guard]`).
   - **Error Contract**: Exhaustive listing of error tuples/codes, root causes, and rollback semantics.
   - **Quality & Invariants**: Concurrency model, locks, and invariants that must be preserved.
3. **Tests & Quality Diagnostics**:
   - Mapped test suites: `e2e_real_life`, `regression`, `contract`, `unit`.
   - Passing vs. failing status with execution duration.
   - Exact shell command to rerun locally + failure stack traces.
   - **Fix Recipe & Pitfalls**: Step-by-step instructions for fixing test failures (mocks, Ecto sandbox modes, environment variables).
4. **Traceability & Open Bugs**:
   - Linked Bugzilla CVEs and bugs with real-time status: `[BUG #234567: OPEN - ASSIGNED]` or `[BUG #234567: RESOLVED - FIXED]`.
   - Linked GitHub issues (Open / Closed).

---

## Workflow 2: Release Creation & CVE Accounting (`release_delta_live.ex`)
Used when creating a release tag (e.g. `v1.4.1 → v1.4.2`):

### A. Tag & Version Bump Selector
- Dropdowns for `from_tag` and `to_tag`.
- Package version bump summary table (e.g. `trento-web: 1.4.1 -> 1.4.2`).

### B. CVE Scope & Accounting Panel
Three distinct views of CVE security posture:
1. **CVEs Fixed in this Release**:
   - CVE ID + Bugzilla ID + Summary.
   - Commit SHA resolving the CVE.
   - Verified test run link proving the vulnerability is resolved.
2. **CVEs Applicable to this Scope**:
   - Full list of CVEs affecting the packages included in this release.
3. **CVEs Still Open / Unresolved**:
   - Highlights any known vulnerabilities in these packages that remain unpatched, with their Bugzilla severity (`critical`, `major`).

### C. Release Artifacts Generator
- **"Copy Release Notes (Markdown)"**: Formatted for GitHub Releases (grouped by feature, bugfix, security).
- **"Copy OBS / RPM Changelog"**: Formatted for SUSE Open Build Service `.changes` files with GPG author header and `bsc#` Bugzilla references.

---

## Workflow 3: Release Backport & Branch Matrix (`cve_matrix_live.ex`)
Tracks CVE fixes across release branches (`main` vs `release` vs `release-1.3`):

### A. Backport Matrix Table
- **Rows**: Each CVE / Bugzilla ticket.
- **Columns**:
  - **CVE / Bugzilla ID**: Severity badge + Open/Closed status dot.
  - **`main`**: Fix commit link or `"Fixed in main (No commit ref)"` pill.
  - **`release` (current)**: Status (`fixed`, `pending_backport`, `not_affected`).
  - **`release.x` (maintenance)**: Status + Backport PR link (`#215`).
  - **Actions**: One-click copy for `cherry_pick_command` (`git cherry-pick -x <sha>`).

### B. Backport Gaps Filter
- Quick filter: `[ All | Pending Backports Only | Open Bugs Only ]`.
- Flags CVEs that are fixed in `main` but still exposed on active production release branches.

---

## Real-Time PubSub Topic: `"repo:#{repo_id}"`
Broadcasts updates across open browser tabs:
- `{:pull_request_updated, pr}` (refreshes PR metadata and aging clock)
- `{:review_status_changed, pr}` (updates reviewer list and focus items)
- `{:snapshot_updated, snapshot}` (redraws graph canvas)
- `{:cve_updated, cve_entry}` (updates backport matrix and open bug badges)
- `{:release_synced, release_delta}` (refreshes release changelog and CVE lists)
