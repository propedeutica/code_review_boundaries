# 10 — System State Machines

To ensure consistency across the application, all major entities must follow explicit, reachable state transitions. Code updates MUST NOT bypass these boundaries.

## 1. Pull Request Review State Machine

This state machine governs the lifecycle of a tracked Pull Request and dictates its SLA urgency.

**States:**
*   `open_unreviewed`: Initial state when a PR webhook is received.
*   `pending_review`: A review has been requested (via GitHub assignment). Timer begins.
*   `changes_requested`: A reviewer has submitted a blocking review.
*   `approved`: All required reviews have passed.
*   `merged` / `closed`: Terminal states.

**Transitions & Triggers:**
*   `[Webhook: opened]` → **`open_unreviewed`**
*   `[Webhook: review_requested]` → **`pending_review`** (Starts `review_requested_at` timer).
*   `[Webhook: pull_request_review (CHANGES_REQUESTED)]` → **`changes_requested`**
*   `[Webhook: pull_request_review (APPROVED)]` → **`approved`**
*   `[Webhook: synchronize (Push)]` → Checks current state. If `changes_requested` or `approved`, transitions back to **`pending_review`** because the code has changed and requires re-validation.
*   `[Webhook: closed/merged]` → **`closed`** / **`merged`** (Halts SLA tracking).

---

## 2. CVE Backport Tracking State Machine

This state machine handles cross-branch vulnerability accounting.

**States:**
*   `unresolved`: The CVE is open and no fix exists in `main`.
*   `fixed_in_main`: A commit exists in the main development branch fixing the CVE, but it is missing from a release branch.
*   `pending_backport`: A cherry-pick or backport PR exists targeting a release branch, but it is not merged.
*   `fixed_in_release`: The backport is merged, or the fix is natively included in the release branch.

**Transitions & Triggers:**
*   `[OSV / Bugzilla Sync: New CVE]` → **`unresolved`**
*   `[CI boundaries.json ingestion (branch: main)]` contains fixing commit ref → **`fixed_in_main`**
*   `[CI cves.json ingestion]` flags a backport PR number for a release branch → **`pending_backport`**
*   `[Webhook: PR Merged]` on the backport PR → **`fixed_in_release`**

---

## 3. Bugzilla Integration State Machine

Maps directly from the Bugzilla REST API status values into our local actionable states.

**States:**
*   `tracked_open`: (Bugzilla: `NEW`, `ASSIGNED`, `REOPENED`, `UNCONFIRMED`). Represents an actionable blockage.
*   `tracked_resolved`: (Bugzilla: `RESOLVED`, `VERIFIED`). The fix is believed to be complete but might not be fully closed.
*   `tracked_closed`: (Bugzilla: `CLOSED`). Terminal state.

**Transitions & Triggers:**
*   Managed by the `Oban` `SyncWorker`. The worker periodically polls the Bugzilla API for IDs stored in the `focus_items.linked_bugs` column.
*   If the upstream Bugzilla status changes, the local state transitions to match exactly.
*   **Release Gate Boundary:** A release candidate *cannot* be cut if any bug linked to the release delta is in the **`tracked_open`** state.
