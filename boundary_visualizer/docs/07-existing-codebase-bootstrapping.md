# 07 — Bootstrapping & Documenting State on an Existing Codebase

This guide instructs an **AI Coding Agent** on how to inspect an existing repository (Go, Elixir, Rust, Protobuf/gRPC, or hybrid), discover its architectural boundaries, map test coverage, audit historical CVEs, and produce the initial `.review/` metadata from scratch.

---

## The Core Objective
When entering an existing codebase that has no `.review/` directory, your job is to establish the **architectural baseline**:
1. Identify public boundary components (APIs, gRPC methods, exported functions/structs/traits).
2. Trace caller/callee relationships (especially cross-service or cross-language bridges).
3. Discover test suites, execute them, and map test cases to boundaries.
4. Audit recent commit history for CVE and Bugzilla references across `main` and release branches.
5. Commit the baseline `.review/` folder so subsequent PRs can calculate deltas and review focus.

```text
Existing Codebase (Go, Elixir, Rust, Proto)
   │
   ├── 1. Discovery ──────► Extract public boundaries & language bridges
   ├── 2. Mapping   ──────► Trace caller-callee relationships
   ├── 3. In-Depth  ──────► Document internal state, process flows & test fix recipes
   ├── 4. Execution ──────► Run test suites (unit, regression, e2e)
   ├── 5. Audit     ──────► Scan git history for CVE / Bugzilla refs
   │
   ▼
.review/
├── boundaries.json      (All functional boundaries, deep state & relationships)
├── cves.json            (Historical & pending CVE branch matrix)
└── runs/
    ├── <timestamp>_<sha>.json (Immutable test run record)
    └── latest.json            (Current active baseline)
```

---

## Step 1: Language & Component Discovery

Run exploratory commands to determine the repository layout:

### 1.1. Identify Languages & Build Tools
```bash
# Check repository languages
ls -la mix.exs go.mod Cargo.toml proto/ package.json 2>/dev/null
```

### 1.2. Extract Functional Boundaries
Scan only **public, architectural boundaries** (do not document private helper functions):

| Language / Tech | Boundary Artifacts to Discover | How to Extract | Deterministic Component ID Format |
| :--- | :--- | :--- | :--- |
| **Protobuf / gRPC** | `service`, `rpc`, field numbers | Scan `.proto` files for `rpc <MethodName>` | `proto.package.Service/MethodName` |
| **Elixir** | Public functions in Contexts / Servers with `@spec` | Look in `lib/<app>/` (skip private functions `defp`) | `Module.function_name/arity` |
| **Go** | Exported interfaces, structs, methods | Look in `pkg/` or `internal/` exported types (`type X interface/struct`) | `package.Type.MethodName` |
| **Rust** | `pub fn`, `pub trait`, C-FFI / NIF exports | Look in `src/` for `pub fn` / `#[rustler::nif]` | `crate::module::function_name` |

#### Discovery Commands:
```bash
# Protobuf / gRPC methods
grep -E "rpc\s+[A-Za-z0-9_]+\s*\(" $(find . -name "*.proto")

# Elixir context entry points
grep -E "@spec\s+[a-zA-Z0-9_]+\(" lib/**/*.ex

# Go exported methods & interfaces
grep -E "^func\s+\([a-zA-Z0-9_*]+\)\s+[A-Z][a-zA-Z0-9_]+" pkg/**/*.go

# Rust public functions & NIFs
grep -E "pub fn\s+[a-z0-9_]+" src/**/*.rs
```

---

## Step 2: Relationship Mapping (Call Graph)

Identify where components connect across boundaries:
1. **gRPC Bridges**: Locate client call sites invoking gRPC methods (e.g. Go client calling an Elixir/Go gRPC server).
2. **Context Invocations**: Web/HTTP layer or worker calling core business domain modules.
3. **Event / Message Bus**: Publishers and consumers sharing message contracts (e.g. RabbitMQ, Kafka, PubSub).

Assign a `kind` to each relationship:
- `"grpc_call"`
- `"function_call"`
- `"implementation"`
- `"pubsub_event"`

---

## Step 3: In-Depth State Examination & Process Documentation

While high-level function signatures and RPC contracts define the surface, an agent **must go into depth** whenever examining stateful, complex, or test-sensitive components.

### 3.1. When to Perform Deep Inspection
Trigger deep inspection when a component has:
1. **Internal State**: GenServer, `gen_statem`, agent, worker pool, or stateful Go/Rust struct with mutex/channels.
2. **Multi-Step Execution**: Coordinated processes with side effects (DB transactions, cache invalidations, external gRPC/HTTP calls, RabbitMQ messages).
3. **Failing or Flaky Tests**: Components whose test runs fail or require specific mocks/sandboxes.
4. **Complex Invariants**: Business rules that must hold across transitions (e.g. rate limits, token TTLs, concurrency limits).

### 3.2. What to Document in `deep_inspection`
For each deep component, populate the `deep_inspection` object:

```json
{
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
        "tokens must be signed with RS256",
        "session_cache keys must be valid UUIDs"
      ]
    },
    "process_flow": [
      {
        "step": 1,
        "action": "Validate credentials hash against Accounts.User in PostgreSQL",
        "side_effects": ["DB read via Ecto.Repo"]
      },
      {
        "step": 2,
        "action": "Generate signed JWT with RS256 and expiration ttl",
        "side_effects": []
      },
      {
        "step": 3,
        "action": "Insert active session into state.session_cache and broadcast login event",
        "side_effects": [
          "State mutation in GenServer memory",
          "Phoenix.PubSub broadcast on topic 'users:auth'"
        ]
      }
    ],
    "state_transitions": [
      {
        "from": ":unauthenticated",
        "event": "{:login, creds}",
        "to": ":authenticated",
        "guard": "valid_credentials?(creds) == true"
      },
      {
        "from": ":unauthenticated",
        "event": "{:login, creds}",
        "to": ":locked",
        "guard": "failed_attempts >= 5"
      }
    ],
    "error_contract": [
      {
        "return": "{:error, :invalid_credentials}",
        "cause": "Password hash does not match stored bcrypt hash in DB",
        "http_status": 401
      },
      {
        "return": "{:error, :account_locked}",
        "cause": "5 consecutive failed login attempts reached; requires admin unlock",
        "http_status": 423
      }
    ],
    "quality_and_testing": {
      "test_suite": "test/accounts/auth_server_test.exs",
      "test_command": "mix test test/accounts/auth_server_test.exs:88",
      "mocking_requirements": [
        "Mox.expect(Accounts.MockHasher, :verify, fn _, _ -> true end)"
      ],
      "sandbox_mode": "Ecto.Adapters.SQL.Sandbox.mode(BoundaryVisualizer.Repo, :manual)",
      "common_test_pitfalls": [
        "GenServer process retains state between tests if registered globally; use start_supervised! with unique name",
        "Fails with key_usage_mismatch if OTP 27.1 is run against hex certificates; verify OTP >= 27.2",
        "Async tests fail if DB sandbox is not shared with GenServer PID via Sandbox.allow/2"
      ],
      "fix_recipe": "1. In setup block, call Ecto.Adapters.SQL.Sandbox.checkout(Repo).\n2. Allow the AuthServer GenServer PID to share the DB sandbox: Ecto.Adapters.SQL.Sandbox.allow(Repo, self(), auth_server_pid).\n3. If testing lockouts, pass `failed_attempts: 4` in initial state opts to test boundary condition."
    }
  }
}
```

---

## Step 4: Test Suite Discovery & Baseline Run

Find all test suites and classify them by layer:

| Suite Type | Definition | Discovery Patterns |
| :--- | :--- | :--- |
| **`unit`** / **`contract`** | Fast in-memory tests verifying function specs or schemas | `*_test.exs`, `*_test.go`, `*_test.rs` |
| **`regression`** | Tests preventing recurrence of specific past bugs or edge cases | Tests matching `*regression*`, `@tag :regression`, or bug ticket names |
| **`e2e_real_life`** | End-to-end tests involving running containers, DBs, or real gRPC calls | `test/e2e/**`, integration suites, docker-compose tests |

### Execute & Record:
Run the tests locally using the standard repository toolchain:
```bash
# Elixir
mix test

# Go
go test -v ./...

# Rust
cargo test
```

Parse the test output into the `.review/runs/` format. **Rule**: Never mark any test `"passed"` unless you executed it in the current session.

---

## Step 5: Historical CVE & Bugzilla Audit

Audit the repository's Git history and security advisories:

```bash
# Find commit messages referencing CVEs or Bugzilla tickets
git log --grep="CVE-" --grep="bsc#" --grep="boo#" --oneline -n 50

# Inspect active release branches
git branch -r | grep -E "release|main"
```

For each identified CVE:
1. Determine if the fix commit is present on `main`.
2. Check if the commit exists on active maintenance branches (e.g. `release`, `release-1.3`).
3. If fixed on `main` but missing from a release branch, set `"status": "pending_backport"` and provide `"cherry_pick_command": "git cherry-pick -x <sha>"`.
4. If fixed on `main` without naming the CVE in the commit header, set `"fixed_without_cve_ref": true`.

---

## Step 6: Generating the Baseline Files

Create the `.review/` directory and populate the three baseline files:

```bash
mkdir -p .review/runs
```

### 6.1. Baseline `.review/boundaries.json` Template
```json
{
  "version": "1.0.0",
  "repository": "owner/repo",
  "branch": "main",
  "commit_sha": "<current_main_sha>",
  "generated_at": "2026-12-30T12:00:00Z",
  "components": [
    {
      "id": "auth.v1.AuthService/Login",
      "language": "proto",
      "type": "grpc_method",
      "status": "unchanged",
      "file": "proto/auth/v1/auth.proto",
      "rpc_type": "unary",
      "status_codes": ["OK", "UNAUTHENTICATED"]
    },
    {
      "id": "Accounts.AuthServer.login/2",
      "language": "elixir",
      "type": "function",
      "status": "unchanged",
      "file": "lib/accounts/auth_server.ex",
      "current_type": "(String.t(), String.t()) -> {:ok, Token.t()} | {:error, term()}",
      "deep_inspection": {
        "process_type": "gen_statem",
        "internal_state": {
          "struct": "%Accounts.AuthServer.State{}",
          "fields": {
            "session_cache": "map(user_id, session_token)",
            "active_connections": "integer >= 0"
          },
          "invariants": ["active_connections >= 0"]
        },
        "process_flow": [
          {"step": 1, "action": "Validate password hash", "side_effects": ["DB query"]},
          {"step": 2, "action": "Emit signed JWT token", "side_effects": []}
        ],
        "quality_and_testing": {
          "test_suite": "test/accounts/auth_server_test.exs",
          "test_command": "mix test test/accounts/auth_server_test.exs",
          "fix_recipe": "Ensure Ecto.Adapters.SQL.Sandbox is checked out before testing."
        }
      }
    },
    {
      "id": "pkg.auth.Client.Login",
      "language": "go",
      "type": "method",
      "status": "unchanged",
      "file": "pkg/auth/client.go"
    }
  ],
  "relationships": [
    {
      "caller_id": "pkg.auth.Client.Login",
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

### 6.2. Baseline `.review/cves.json` Template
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
          "status": "pending_backport",
          "commit_sha": null,
          "cherry_pick_command": "git cherry-pick -x d4e5f6a1b2c3"
        }
      }
    }
  ]
}
```

### 6.3. Baseline `.review/runs/latest.json` Template
```json
{
  "version": "1.0.0",
  "run_id": "baseline_main",
  "executed_at": "2026-12-30T12:05:00Z",
  "branch": "main",
  "commit_sha": "<current_main_sha>",
  "environment": {
    "os": "linux",
    "arch": "amd64",
    "elixir": "1.18.1",
    "go": "1.23.4"
  },
  "summary": {
    "total": 32,
    "passed": 32,
    "failed": 0,
    "skipped": 0,
    "duration_ms": 8400
  },
  "results": [
    {
      "test_id": "test/auth/client_test.go:24",
      "suite": "contract",
      "component_id": "pkg.auth.Client.Login",
      "status": "passed",
      "command": "go test -v -run TestClientLogin ./pkg/auth/...",
      "duration_ms": 350
    },
    {
      "test_id": "test/accounts/auth_server_test.exs:12",
      "suite": "unit",
      "component_id": "Accounts.AuthServer.login/2",
      "status": "passed",
      "command": "mix test test/accounts/auth_server_test.exs:12",
      "duration_ms": 110
    }
  ]
}
```

---

## Step 7: How Agents Document State During Ongoing PRs

Once the baseline exists on `main`, an agent working on a feature branch or PR performs delta tracking:

1. **Calculate Modified Files**:
   ```bash
   git diff --name-only origin/main...HEAD
   ```
2. **Update Boundaries**:
   - Change `status` of touched components to `"added"`, `"modified"`, or `"breaking"`.
   - Trace callers in `relationships` and mark untouched dependents as `"status": "impacted"`.
3. **Populate `review_focus`**:
   - If a function arity changed, return type changed, gRPC field numbers shifted, or regression tests failed, set:
     ```json
     "review_focus": {
       "requires_detailed_review": true,
       "reasons": ["Breaking signature change", "gRPC field number added"]
     }
     ```
4. **Execute Tests & Update Runs**:
   - Run tests mapped to all `modified` and `impacted` boundaries.
   - Write `.review/runs/<timestamp>_<sha>.json` and update `.review/runs/latest.json`.
5. **Verify with CLI**:
   ```bash
   mix boundary.check --base origin/main --head HEAD
   ```
   Ensure exit code is `0` before opening or merging the PR.
