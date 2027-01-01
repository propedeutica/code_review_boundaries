# 03 — GitHub Authentication, Server Integrations & CI/CD Tasks

## GitHub OAuth (`router.ex` & `auth_controller.ex`)
- Routes:
  - `GET /login` — "Sign in with GitHub" page
  - `GET /auth/:provider` & `GET /auth/:provider/callback` — `Ueberauth` (`github`)
  - `DELETE /logout` — clears session
  - `POST /webhooks/github` — unauthenticated pipeline, HMAC-verified with `GITHUB_WEBHOOK_SECRET`
  - Normal LiveViews wrapped in `live_session :authenticated, on_mount: [{BoundaryVisualizerWeb.AuthHooks, :ensure_authenticated}]`
  - Admin LiveViews wrapped in `live_session :admin, on_mount: [{BoundaryVisualizerWeb.AuthHooks, :ensure_admin}]`

- Scopes: `read:user user:email read:org repo`
- Org check: If `GITHUB_ALLOWED_ORG` is set, verify membership via `GET /user/memberships/orgs/{org}` before creating the session.

### 1.1. Role-Based Access Control (RBAC) & Multi-User Setup
The application natively supports a multi-user environment where tokens are NOT shared globally.
1. **Admin Bootstrap:** The very first user to log in via GitHub OAuth automatically receives the `is_admin: true` flag in the database.
2. **Admin Privileges:** Admins can access the `/repositories` global settings, and the `/settings/users` portal to promote/demote other users. The system prevents demoting the final remaining admin.
3. **Personal Integrations:** Every user has their own `/settings/integrations` page. While background syncs use a Server PAT, individual user actions (like commenting on PRs or updating Bugzilla) rely on the OAuth token in their session and the `bugzilla_api_key` stored securely on their personal User record.

### 1.2. Future Precision Controls (Embargoes & High-Security)
As the system scales as an internal tool, more precise visibility controls will be required beyond standard GitHub repo access:

*   **Embargoed / High-Security CVEs:** Not all developers with repo access should see details of embargoed zero-days. The system will support a `visibility: restricted` flag on `cve_entries`. To view these entries, a user must belong to a specific GitHub Team (e.g., `@org/security-core`).
*   **Casual Navigators vs Core Members:** Only users mapped to core groups will be able to see embargoed Bugzilla details and backport execution commands. Casual navigators can only view the public boundary graphs.

---

## `GitHubClient` (`Req`, header `X-GitHub-Api-Version: 2026-03-10`)

### 1. Day-to-Day Pull Request Operations & Sync
- Multi-repo Support: SVMM and other large projects use multiple repositories. The server must be capable of tracking an entire organization or a configured subset (e.g., via `TRACKED_REPOS` env var or DB config). Background syncs will iterate over these repositories.
- `get_pull_request(owner, repo, number)`
  - Returns `created_at` (opened_at), `updated_at`, `state`, `draft`, `title`, `user`, `requested_reviewers`, `assignees`, `head.sha`, `base.ref`.
- `list_pull_request_reviews(owner, repo, number)`
  - Returns reviews with `state` (`"APPROVED"`, `"CHANGES_REQUESTED"`, `"COMMENTED"`), `submitted_at`, and `user`.
- `calculate_review_wait_time(pr, reviews)`
  - Computes `review_requested_at` and calculates `waiting_seconds = DateTime.diff(DateTime.utc_now(), review_requested_at, :second)`.
- `list_linked_issues_and_bugs(owner, repo, pr_body)`
  - Extracts `#123` issue links and `bsc#123456` / `boo#123456` Bugzilla references from the PR description.
- `post_pr_review_summary(owner, repo, pr_number, markdown_body)`
  - Posts or updates a sticky comment on the PR detailing boundary changes, review focus items, and test status.

### 2. Release & Tag Operations
- `list_releases(owner, repo)` → `GET /repos/:owner/:repo/releases`
- `compare(owner, repo, from_tag, to_tag)` → `GET /repos/:owner/:repo/compare/:from...:to`
- `list_labels(owner, repo)` → `GET /repos/:owner/:repo/labels`
- `fetch_review_file(owner, repo, ref, path)` → `GET /repos/:owner/:repo/contents/.review/:path?ref=:ref`

---

## `BugzillaClient` (`Req`, REST API v1)
- `fetch_bugs(bug_ids)`
  - `GET #{base_url}/rest/bug?id=#{Enum.join(bug_ids, ",")}&api_key=#{api_key}`
  - Returns bug details: `id`, `summary`, `status`, `resolution`, `severity`, `priority`, `assigned_to`, `last_change_time`.
- `list_open_bugs(bug_ids)`
  - Filters bug list by `is_open = status in ["NEW", "ASSIGNED", "REOPENED", "UNCONFIRMED"]`.

---

## OBS / RPM Changelog Generator (`obs_changeset.ex`)
Formats release deltas for SUSE Open Build Service `.changes` files (Trento-compatible):

```elixir
def render_rpm_changeset(release_delta, author_email) do
  # Generates standard RPM changelog block:
  # -------------------------------------------------------------------
  # Wed Dec 30 14:00:00 UTC 2026 - author@example.com
  #
  # - Release v1.4.2
  #   * Fix improper token validation in gRPC auth bridge (CVE-2026-9876, bsc#234567)
  #   * Fix race condition on session token refresh (CVE-2026-4321, bsc#234599)
end
```

---

## Mix Tasks for CI/CD Workflows

### 1. `mix boundary.check` (PR CI Pipeline)
Used in GitHub Actions PR checks:
```bash
mix boundary.check --base ${{ github.base_ref }} --head ${{ github.sha }} --pr ${{ github.event.pull_request.number }}
```
- **Checks**:
  - Validates `.review/boundaries.json` structure and syntax.
  - Detects any breaking contract changes (arities, gRPC field numbers, deleted methods).
  - Asserts that every modified/impacted component has a passing test in `.review/runs/latest.json`.
- **Exit codes**:
  - `0`: Pass.
  - `1`: Untested changed boundary.
  - `2`: Breaking change detected without deprecation notice.

### 2. `mix boundary.release_gate` (Release Pipeline Gate)
Invoked in `git-release.yaml` prior to tagging:
```bash
mix boundary.release_gate --branch release --version 1.4.2
```
- **Checks**:
  - **CVE Backport Gate**: Queries `.review/cves.json` to verify that no CVEs affecting this release branch remain in `pending_backport` status.
  - **Blocker Gate**: Confirms all linked Bugzilla bugs are `RESOLVED` / `CLOSED`.
  - **Regression Test Gate**: Asserts all E2E and regression test suites passed on the release commit.
- **Exit code**: Non-zero aborts release tagging.

### 3. `mix boundary.release_notes` (Release Notes & Changelog)
```bash
mix boundary.release_notes --from v1.4.1 --to v1.4.2 --format [markdown | rpm_changes]
```
Outputs formatted release notes for GitHub Releases or appends to `package.changes` for Open Build Service sync.

---

## Sample Reusable GitHub Actions Workflow
Create `.github/workflows/boundary-ci.yaml`:
```yaml
name: Boundary Review CI

on:
  pull_request:
    types: [opened, synchronize, reopened]
  push:
    branches: [main, release, 'release-*']

jobs:
  boundary-check:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0
      - uses: erlef/setup-beam@v1
        with:
          otp-version: "27.2"
          elixir-version: "1.18.1"
      - name: Install dependencies
        run: mix deps.get
      - name: Validate Boundaries & Test Coverage
        if: github.event_name == 'pull_request'
        run: mix boundary.check --base ${{ github.base_ref }} --head ${{ github.sha }} --pr ${{ github.event.pull_request.number }}
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
          BOUNDARY_API_SECRET: ${{ secrets.BOUNDARY_API_SECRET }}
```
