# 02 — Database Migrations & `.review/` Contracts

## Ecto Migrations (PostgreSQL)
Use `jsonb` (`:map` / `{:array, :map}`) for flexible contract fields.

### 1. `users`
- `github_id` (unique string/bigint), `login`, `name`, `avatar_url`, `email`, timestamps.

### 2. `repositories`
- `owner`, `name`, `default_branch`, `tracked_branches` (`{:array, :string}`), `last_synced_at`, timestamps.

### 3. `pull_requests` (Day-to-Day PR Status & Focus)
- `repository_id` (references `repositories`, on_delete: :delete_all)
- `number` (integer)
- `title` (string)
- `state` (string: `"open"`, `"closed"`, `"merged"`)
- `draft` (boolean, default: false)
- `author` (string)
- `opened_at` (utc_datetime: GitHub `created_at`)
- `updated_at` (utc_datetime: GitHub `updated_at`)
- `review_requested_at` (utc_datetime: earliest unfulfilled review request or latest commit push)
- `review_status` (string: `"pending_review"`, `"changes_requested"`, `"approved"`, `"not_requested"`)
- `requested_reviewers` (`{:array, :string}`)
- `assignees` (`{:array, :string}`)
- `labels` (`{:array, :string}`)
- `linked_issues` (`{:array, :map}`: issue number, title, state, bugzilla_id)
- `open_bugs_count` (integer, default: 0)
- `review_focus_items` (`{:array, :map}`: components requiring detailed review due to breaking signatures, gRPC field numbers, or missing tests)
- Computed virtual fields:
  - `waiting_for_review_duration`: seconds elapsed since `review_requested_at`
  - `waiting_for_review_formatted`: humanized string (`"2d 5h"`, `"45m"`)
  - `review_urgency`: `:normal` (<24h), `:warning` (24–48h), `:stale` (>48h)
- Timestamps.

### 4. `boundary_snapshots`
- `repository_id` (references `repositories`)
- `pull_request_id` (references `pull_requests`, nullable)
- `branch`, `commit_sha`
- `meta` (`:map`: tool version, author, message)
- `references` (`:map`: pr_number, bug_ids, cve_ids)
- `components` (`{:array, :map}`: includes `review_priority`: `:high` (breaking/untested), `:medium`, `:low`, and optional `deep_inspection` `:map`)
- `relationships` (`{:array, :map}`)
- `process_docs` (`{:array, :map}`: detailed markdown guides for complex processes)
- `inserted_at`.

### 5. `test_runs`
- `repository_id` (references `repositories`)
- `run_id` (unique string)
- `commit_sha`, `branch`, `executed_at`
- `environment` (`:map`: os, arch, versions)
- `summary` (`:map`: total, passed, failed, skipped, duration_ms)
- `results` (`{:array, :map}`)
- Timestamps.

### 6. `cve_entries` (CVE Accounting & Release Backports)
- `repository_id` (references `repositories`)
- `cve_id` (string, e.g. `"CVE-2026-9876"`)
- `bugzilla_id` (integer)
- `summary` (string)
- `severity` (string: `"blocker"`, `"critical"`, `"major"`, `"normal"`, `"minor"`)
- `bugzilla_status` (string: `"NEW"`, `"ASSIGNED"`, `"REOPENED"`, `"RESOLVED"`, `"VERIFIED"`, `"CLOSED"`)
- `resolution` (string, nullable: `"FIXED"`, `"WONTFIX"`, `"DUPLICATE"`, etc.)
- `is_open` (boolean)
- `visibility` (string: `"public"`, `"restricted"`. Used for embargoed vulnerabilities).
- `bugzilla_last_change_time` (utc_datetime)
- `affected_packages` (`{:array, :map}`: package name, ecosystem, vulnerable_ranges)
- `branch_status` (`:map`):
  ```elixir
  %{
    "main" => %{"status" => "fixed", "commit_sha" => "d4e5f6", "fixed_without_cve_ref" => true},
    "release" => %{"status" => "fixed", "commit_sha" => "a1b2c3", "fixed_in_tag" => "v1.4.1"},
    "release-1.3" => %{
      "status" => "pending_backport",
      "commit_sha" => nil,
      "backport_pr" => 215,
      "cherry_pick_command" => "git cherry-pick -x d4e5f6"
    }
  }
  ```
- `linked_components` (`{:array, :string}`)
- `verified_tests` (`:map`)
- `bugzilla_cached_status` (`:map`)
- Timestamps.

### 7. `release_deltas` (Release Creation Snapshot)
- `repository_id` (references `repositories`)
- `from_tag`, `to_tag`
- `packages` (`{:array, :map}`: package name, old_version, new_version, change_type)
- `cves_applicable` (`{:array, :map}`: all CVEs affecting packages in this release scope)
- `cves_fixed` (`{:array, :map}`: CVEs resolved between `from_tag` and `to_tag`)
- `cves_open` (`{:array, :map}`: CVEs that remain open or pending backport in this release)
- `label_summary` (`{:array, :map}`)
- `compare_url` (string)
- `rpm_changeset` (string: pre-rendered OBS changelog format)
- `synced_at`, timestamps.

---

## Repository `.review/` Folder Layout (Source of Truth)
```text
.review/
├── boundaries.json
├── cves.json
├── sbom.json
└── runs/
    ├── <timestamp>_<short_sha>.json
    └── latest.json
```

### 1. `.review/boundaries.json` Contract
```json
{
  "version": "1.0.0",
  "repository": "owner/repo",
  "branch": "feature/user-auth",
  "commit_sha": "a1b2c3d4e5f6...",
  "generated_at": "2026-12-30T10:00:00Z",
  "pull_request": {
    "number": 142,
    "title": "Add gRPC Auth Bridge"
  },
  "components": [
    {
      "id": "auth.v1.AuthService/Login",
      "language": "proto",
      "type": "grpc_method",
      "status": "modified",
      "file": "proto/auth/v1/auth.proto",
      "rpc_type": "unary",
      "field_number_changes": [
        {"field": "token_ttl", "old_number": null, "new_number": 3}
      ],
      "status_codes": ["OK", "UNAUTHENTICATED", "RESOURCE_EXHAUSTED"],
      "review_focus": {
        "requires_detailed_review": true,
        "reasons": ["gRPC field number added", "Impacts external clients"]
      }
    },
    {
      "id": "Accounts.AuthServer.login/2",
      "language": "elixir",
      "type": "function",
      "status": "breaking",
      "file": "lib/accounts/auth_server.ex",
      "previous_type": "(String.t(), String.t()) -> {:ok, Token.t()} | {:error, :invalid_credentials}",
      "current_type": "(String.t(), String.t(), opts()) -> {:ok, Token.t()} | {:error, auth_error()}",
      "review_focus": {
        "requires_detailed_review": true,
        "reasons": ["Function arity change (2 -> 3)", "Breaking signature change"]
      },
      "deep_inspection": {
        "process_type": "gen_statem",
        "internal_state": {
          "struct": "%Accounts.AuthServer.State{}",
          "fields": {
            "session_cache": "map(user_id, session_token)",
            "active_connections": "integer >= 0",
            "retry_backoff_ms": "integer (default: 500)"
          },
          "invariants": [
            "active_connections cannot exceed pool_limit",
            "tokens must be signed with RS256"
          ]
        },
        "process_flow": [
          {"step": 1, "action": "Validate credentials hash against Accounts.User", "side_effects": ["DB read"]},
          {"step": 2, "action": "Generate JWT with expiration ttl", "side_effects": []},
          {"step": 3, "action": "Store session in GenServer state and emit telemetry", "side_effects": ["Telemetry event", "State update"]}
        ],
        "state_transitions": [
          {"from": ":unauthenticated", "event": "{:login, creds}", "to": ":authenticated", "guard": "valid_credentials?(creds)"},
          {"from": ":unauthenticated", "event": "{:login, creds}", "to": ":locked", "guard": "failed_attempts >= 5"}
        ],
        "error_contract": [
          {"return": "{:error, :invalid_credentials}", "cause": "Password hash mismatch"},
          {"return": "{:error, :account_locked}", "cause": "Exceeded max failed attempts"}
        ],
        "quality_and_testing": {
          "test_suite": "test/accounts/auth_server_test.exs",
          "mocking_requirements": ["Mox.expect(Accounts.MockHasher, :verify, ...)"],
          "sandbox_mode": "Ecto.Adapters.SQL.Sandbox.mode(Repo, :manual)",
          "common_test_pitfalls": [
            "Ensure GenServer process is restarted between tests to reset failed_attempts state",
            "Use start_supervised! rather than GenServer.start_link to avoid dangling process leaks"
          ],
          "fix_recipe": "If token validation fails with :token_expired, ensure test freeze_time mock is set prior to calling login/2."
        }
      }
    },
    {
      "id": "web.client.AuthBridge",
      "language": "go",
      "type": "struct",
      "status": "impacted",
      "file": "pkg/auth/client.go",
      "impact_reason": "Caller of auth.v1.AuthService/Login"
    }
  ],
  "relationships": [
    {
      "caller_id": "web.client.AuthBridge",
      "callee_id": "auth.v1.AuthService/Login",
      "kind": "grpc_call"
    },
    {
      "caller_id": "auth.v1.AuthService/Login",
      "callee_id": "Accounts.AuthServer.login/2",
      "kind": "implementation"
    }
  ]
}
```

### 2. `.review/cves.json` Contract (Release & Backport Tracking)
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
      "affected_packages": [
        {"name": "pkg/auth", "ecosystem": "go", "affected_version": "< 1.4.2"}
      ],
      "linked_components": [
        "auth.v1.AuthService/Login",
        "Accounts.AuthServer.login/2"
      ],
      "branches": {
        "main": {
          "status": "fixed",
          "commit_sha": "d4e5f6a1b2c3",
          "fixed_without_cve_ref": true
        },
        "release": {
          "status": "fixed",
          "commit_sha": "a1b2c3d4e5f6",
          "fixed_in_tag": "v1.4.2"
        },
        "release-1.3": {
          "status": "pending_backport",
          "commit_sha": null,
          "backport_pr": 215,
          "cherry_pick_command": "git cherry-pick -x d4e5f6a1b2c3"
        }
      }
    }
  ]
}
```

### 3. `.review/runs/<timestamp>_<short_sha>.json` Contract
```json
{
  "version": "1.0.0",
  "run_id": "20261230_101500_a1b2c3d",
  "executed_at": "2026-12-30T10:15:00Z",
  "branch": "feature/user-auth",
  "commit_sha": "a1b2c3d4e5f67890...",
  "environment": {
    "os": "linux",
    "arch": "amd64",
    "elixir": "1.18.1",
    "otp": "27.2",
    "go": "1.23.4",
    "rust": "1.83.0"
  },
  "summary": {
    "total": 48,
    "passed": 47,
    "failed": 1,
    "skipped": 0,
    "duration_ms": 14200
  },
  "results": [
    {
      "test_id": "test/auth/grpc_bridge_e2e_test.go:42",
      "suite": "e2e_real_life",
      "component_id": "auth.v1.AuthService/Login",
      "status": "passed",
      "command": "go test -v -run TestGRPCBridgeLogin ./test/auth/...",
      "duration_ms": 1250
    },
    {
      "test_id": "test/accounts/auth_server_test.exs:88",
      "suite": "regression",
      "component_id": "Accounts.AuthServer.login/2",
      "status": "failed",
      "command": "mix test test/accounts/auth_server_test.exs:88",
      "duration_ms": 320,
      "failure_excerpt": "** (MatchError) no match of right hand side value: {:error, :token_expired}"
    }
  ]
}
```
