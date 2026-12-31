# 09 — Documentation Standards & Context for AI Agents

This document provides foundational context and strict guidelines for AI agents (e.g., Gemini, Copilot, custom LLM reviewers) interacting with the **Boundary Visualizer** repository.

## 1. Project Context
**Boundary Visualizer** is a specialized Elixir/Phoenix LiveView application designed to act as a **CI/CD Quality Gate, PR Boundary Analyzer, and CVE Tracking Dashboard**. 

Its primary purpose is to help large, multi-repository projects (like SUSE's Trento or SVMM) ensure that:
1. Architectural boundaries are not accidentally broken without review.
2. Every code change has corresponding test coverage.
3. No release is cut while a critical CVE remains unpatched or pending backport.
4. Review SLAs are visualized and enforced.

The system relies on JSON "contracts" generated in the `.review/` folder of target repositories during CI (e.g., `boundaries.json`, `cves.json`, `sbom.json`).

## 2. Documentation Update Mandate (The "Reviewable Diff" Rule)
To ensure long-term maintainability, **every Pull Request that alters system behavior or architecture MUST include corresponding updates to the `docs/` folder.**

When an AI agent generates or reviews a PR, it must adhere to the following rule:
*   **The Documentation is the Blueprint:** The diff of the Markdown files should be the easiest way for a human (or another AI) to understand *what* changed and *why*.
*   **No Silent Logic:** Do not add implicit states, new database columns, or new integrations without documenting them in their respective `.md` files (e.g., `02-schemas.md`, `03-auth-and-integrations.md`, `10-state-machines.md`).
*   **Drift Verification:** AI reviewers should actively compare the `.ex`/`.exs` code diffs against the `docs/` diffs. If a module's behavior changes but the documentation does not, the AI should flag this as a "Documentation Drift" violation and block the PR.

## 3. How AI Should Read This Project
When tasked with a change or review, AI agents should parse the documentation in this order:
1.  **`01-architecture.md` & `09-documentation-standards-for-ai.md`**: To understand the macro-goals and agent rules.
2.  **`11-ecosystem-relationships.md`**: To understand how the visualizer maps cross-repository boundaries (Server, Agent, Protobuf Contracts) and enforces tiered rules.
3.  **`10-state-machines.md`**: To understand the valid lifecycle of entities (PRs, CVEs, Bugzilla bugs). *Never bypass these state transitions.*
4.  **`02-schemas.md` & `06-phase-plan.md`**: To understand data boundaries and where the project currently sits on the roadmap.
5.  **`deployment/README.md`**: For environment and integration constraints.

By maintaining explicit, AI-readable documentation, the repository becomes self-documenting and naturally supports automated architectural governance.