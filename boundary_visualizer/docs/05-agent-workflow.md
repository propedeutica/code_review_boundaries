# 05 — Rules for AI Coding Assistants Maintaining `.review/`

1. **Start of Session:**
   - Read `.review/boundaries.json`, `.review/runs/latest.json`, and `.review/cves.json` first.

2. **Day-to-Day: Update Boundaries & Review Focus:**
   - Document every modified Go, Elixir, Rust, or Protobuf/gRPC component.
   - Mark unchanged affected callers as `status: "impacted"`.
   - Mark breaking signature/arity changes as `status: "breaking"`.
   - Populate `review_focus.requires_detailed_review: true` for breaking changes, new gRPC field numbers, or cross-service bridge methods.

3. **Deep State & Process Inspection:**
   - Whenever a component has breaking changes, failing tests, stateful execution (GenServer, mutexes, state machines), or cross-service choreography, perform **deep inspection**:
     - Document internal state struct fields and invariants.
     - Trace step-by-step process execution flow and external side effects.
     - Document error contracts, return tuples, and state machine transitions.
     - Provide a concrete `quality_and_testing` block with mock setup, sandbox modes, known pitfalls, and test fix recipes.

4. **gRPC Bridges:**
   - Emit a `proto` `grpc_method` node between client and server with `field_number`, `rpc_type` changes, and new gRPC status codes.

5. **Boundary-Driven Tests & Quality Fixes:**
   - Map every changed/impacted boundary to `unit`/`contract`, `regression`, and (for gRPC changes) `e2e_real_life` tests.
   - Run tests and write an immutable `.review/runs/<timestamp>_<short_sha>.json` and update `.review/runs/latest.json`. Never mark a test `passed` unless executed in the current session.
   - If tests fail, document the root cause and remediation instructions in the component's `fix_recipe`.

6. **Release Creation: CVE Accounting:**
   - When tagging a release, record in `.review/cves.json` which CVEs apply and which are `fixed` in this release tag (`fixed_in_tag: "vX.Y.Z"`).
   - Ensure all fixed CVEs reference their Bugzilla ticket ID and verified test run.

7. **Release Backports:**
   - Never amend or rewrite commit history to attach a CVE ID.
   - For CVE fixes on `main`:
     - Record the commit SHA with `fixed_without_cve_ref: true`.
     - Mark target maintenance branches (`release`, `release.x`) as `status: "pending_backport"`.
     - Include the exact cherry-pick command (`git cherry-pick -x <sha>`) and backport PR number once opened.
