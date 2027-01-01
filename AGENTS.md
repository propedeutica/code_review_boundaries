# Boundary Visualizer — Agent Entry Point

You are building a multi-user **Elixir / Phoenix LiveView** web application backed by **PostgreSQL (Ecto)** and **Phoenix.PubSub** for visualizing functional boundary changes, gRPC contracts, test coverage, release deltas, Bugzilla CVEs and bug statuses, and GitHub traceability (including PR status and review latency) across **Go, Elixir, Rust, and Protobuf/gRPC** repositories.

## Read First (in order)
1. `boundary_visualizer/docs/01-architecture.md` — Stack, dependencies, environment variables, folder layout.
2. `boundary_visualizer/docs/02-schemas.md` — Ecto migrations (including PRs and CVE statuses) and exact `.review/` JSON contracts.
3. `boundary_visualizer/docs/03-auth-and-integrations.md` — GitHub OAuth, webhooks, GitHub (PR & release APIs) & Bugzilla REST clients.
4. `boundary_visualizer/docs/04-ui-and-graph.md` — LiveViews (PR aging banner, open CVE matrix), Cytoscape/Dagre JS hook, PubSub events.
5. `boundary_visualizer/docs/05-agent-workflow.md` — Ongoing workflow for agents maintaining `.review/` files.
6. `boundary_visualizer/docs/06-phase-plan.md` — Sequential implementation roadmap and phases.
7. `boundary_visualizer/docs/07-existing-codebase-bootstrapping.md` — Instructions for bootstrapping `.review/` on an existing codebase.

## Hard Rules
- **No React / TypeScript frontend.** Keep all UI state, filtering, and drawers in **Phoenix LiveView / HEEx**. Use only a lightweight Cytoscape + Dagre JS hook for the graph canvas.
- **Zero browser CORS calls.** All GitHub and Bugzilla API calls run on the Elixir server via `Req`.
- **Never commit secrets.** Tokens live only in runtime env vars.
- **Never rewrite Git commit history** to attach a CVE ID. Use `.review/cves.json` with `fixed_without_cve_ref: true`.
- **Verify before finishing:** `mix ecto.setup`, `mix test`, and multi-tab PubSub updates must all pass.
