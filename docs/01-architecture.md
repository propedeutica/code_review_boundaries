# 01 — Architecture & Setup

## Dual Operational Modes
Boundary Visualizer operates in two complementary modes:

```text
┌─────────────────────────────────────────────────────────────────────────────┐
│ 1. Day-to-Day GUI (Phoenix LiveView)                                        │
│    - PR Review Dashboard & Boundary Diff Canvas                             │
│    - Review Aging & SLA Alerts (pending review, wait time)                  │
│    - Focus Area Detection (breaking changes, impacted callers, test gaps)  │
│    - Linked Bugzilla Bugs & Open Issues Monitor                             │
└─────────────────────────────────────────────────────────────────────────────┘
                                      ▲
                                      │ Shared Postgres (Ecto) & .review/ State
                                      ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│ 2. CI/CD & Release Workflow Automation (Headless CLI & Reusable Action)    │
│    - PR CI Gate: Validates boundary changes, contract BC, and test coverage │
│    - Release Gate: Checks applicable CVEs, asserts zero pending backports   │
│    - Release Notes & OBS/RPM Changelog Generator (Trento-compatible)        │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Project Setup
```bash
mix phx.new boundary_visualizer --database postgres --live
cd boundary_visualizer
cd assets && npm install cytoscape cytoscape-dagre && cd ..
```

## Dependencies (`mix.exs`)
```elixir
{:req, "~> 0.5"},
{:ueberauth, "~> 0.10"},
{:ueberauth_github, "~> 0.8"},
{:oban, "~> 2.18"},
{:jason, "~> 1.4"}
```

## Environment Variables
```bash
# GitHub OAuth & API
GITHUB_CLIENT_ID=...
GITHUB_CLIENT_SECRET=...
GITHUB_ALLOWED_ORG=your-org-name
GITHUB_API_TOKEN=...
GITHUB_WEBHOOK_SECRET=...

# Bugzilla REST API v1
BUGZILLA_INSTANCE_URL=https://bugzilla.example.com
BUGZILLA_API_KEY=...

# CI / Workflow Token (for headless uploads & gates)
BOUNDARY_API_SECRET=...
```

## Module Layout
```text
lib/boundary_visualizer/
├── accounts/
│   ├── user.ex
│   └── accounts.ex
├── review/
│   ├── repo.ex
│   ├── pull_request.ex
│   ├── snapshot.ex
│   ├── test_run.ex
│   ├── cve_entry.ex
│   ├── release_delta.ex
│   ├── ingestion.ex
│   ├── release_notes.ex
│   └── review.ex
├── integrations/
│   ├── github_client.ex
│   ├── bugzilla_client.ex
│   ├── obs_changeset.ex
│   └── sync_worker.ex
├── cli/
│   ├── runner.ex
│   ├── pr_check.ex
│   └── release_gate.ex
└── release.ex

lib/boundary_visualizer_web/
├── controllers/
│   ├── auth_controller.ex
│   ├── webhook_controller.ex
│   └── api/
│       ├── ingestion_controller.ex
│       └── release_gate_controller.ex
├── live/
│   ├── auth_hooks.ex
│   ├── review_live.ex            # Mode 1: Day-to-day PR differences & review focus
│   ├── release_delta_live.ex     # Mode 2: Release creation & CVE accounting
│   ├── cve_matrix_live.ex        # Mode 3: Backports to release branches
│   └── components/
│       ├── boundary_drawer.ex
│       ├── summary_strip.ex
│       └── upload_modal.ex
└── router.ex

lib/mix/tasks/
├── boundary.check.ex             # PR CI step
├── boundary.release_gate.ex      # Release gate step
└── boundary.release_notes.ex     # RPM / Markdown changelog generator

assets/js/hooks/
└── boundary_graph.js
```
