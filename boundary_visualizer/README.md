# Boundary Visualizer Application

This directory contains the Phoenix LiveView application for **Boundary Visualizer**.

See the main [Project README](../README.md) for full architecture, contracts, and workflow guides.

## Quick Setup

```bash
# Setup dependencies and database
mix setup

# Run the server
mix phx.server

# Run test suite & quality gate
mix precommit
```

## Documentation

Comprehensive project documentation is available in [`docs/`](docs/):
- [`01-architecture.md`](docs/01-architecture.md) — System architecture & stack
- [`02-schemas.md`](docs/02-schemas.md) — Ecto schemas & `.review/` JSON contracts
- [`03-auth-and-integrations.md`](docs/03-auth-and-integrations.md) — GitHub OAuth, Bugzilla integration & CI tasks
- [`04-ui-and-graph.md`](docs/04-ui-and-graph.md) — LiveViews, Cytoscape DAG canvas & PubSub
- [`06-phase-plan.md`](docs/06-phase-plan.md) — Project phase roadmap
- [`07-existing-codebase-bootstrapping.md`](docs/07-existing-codebase-bootstrapping.md) — Bootstrapping `.review/`
- [`08-deployment.md`](docs/08-deployment.md) — Production deployment & variables
