# 11 — Ecosystem Relationships

The **Boundary Visualizer** does not operate in isolation. It is designed to act as the central nervous system for reviewing and enforcing architectural contracts across a multi-repository ecosystem (such as Trento or SVMM). 

This document defines the relationships between the various projects in the ecosystem and how Boundary Visualizer tracks them.

## 1. The Core Ecosystem Repositories

A typical target ecosystem consists of the following components, each living in its own repository:

### 1.1. Contracts (`protobuf` / `definitions`)
*   **Role:** The source of truth for all cross-component communication. Contains gRPC Protobuf definitions, OpenAPI specs, and shared domain schemas.
*   **Relationship to Visualizer:** Boundary Visualizer treats this as the highest-risk tier. A breaking change here (e.g., removing a protobuf field or altering an RPC signature) requires the visualizer to immediately flag impacted upstream clients (Server, Agent, Extensions).

### 1.2. Server (`control-plane` / `web`)
*   **Role:** The centralized orchestrator and UI for the end-user. Consumes data from Agents and serves API requests.
*   **Relationship to Visualizer:** Depends heavily on `Contracts`. The visualizer tracks if a Server PR implements the required handlers for newly added `Contracts` or if it is missing test coverage for an updated boundary.

### 1.3. Agent (`daemon` / `node-agent`)
*   **Role:** The lightweight daemon installed on target machines (e.g., SAP nodes, Linux servers) that executes commands and gathers telemetry.
*   **Relationship to Visualizer:** Also depends on `Contracts`. Because Agents are often deployed across various legacy environments, the visualizer enforces strict backward-compatibility checks. A Server PR cannot merge if it breaks compatibility with older Agent versions without a documented deprecation cycle.

### 1.4. Extensions (`plugins` / `runners`)
*   **Role:** Optional modules or sidecars that add specific capabilities to the Agent or Server.
*   **Relationship to Visualizer:** Boundary Visualizer maps Extension dependencies to specific Agent or Server versions. If an Extension modifies a shared hook or interface, the visualizer flags the core integration points for mandatory review.

---

## 2. Cross-Repository Boundary Tracking

How Boundary Visualizer enforces rules across these separate repositories:

1.  **Global Dependency Graph:** When an SBOM or `boundaries.json` is ingested from *any* repository, the visualizer updates a global, cross-repo dependency graph.
2.  **Transitive Impact:** If a PR in the `contracts` repository changes `auth.v1.Login`, the Boundary Visualizer automatically calculates that `server/lib/auth_handler.ex` and `agent/internal/auth.go` are impacted.
3.  **Cross-PR Linking:** When reviewing a PR in the `server` repo, the visualizer UI (Boundary Drawer) will display related PRs in `contracts` or `agent` that are part of the same feature or fix, ensuring reviewers look at the change holistically.
4.  **Version Matrix:** The CVE and Release Accounting modules (Mode 2 & 3) track which version of the `agent` is compatible with which version of the `server`, ensuring that an OSV-detected CVE in a shared library (like a Go protobuf generator) flags *both* repositories for a backport.

---

## 3. Review Focus Rules based on Ecosystem Tier

The AI Reviewer and the CLI PR Gate (`mix boundary.check`) apply different strictness levels based on the ecosystem tier:

*   **Tier 0 (Contracts):** 
    *   *Rule:* NO breaking changes allowed without a 2-release deprecation window. 
    *   *Visualizer Action:* Flags red ("breaking"), requires 2 senior approvals.
*   **Tier 1 (Agent):** 
    *   *Rule:* High security scrutiny. Must not escalate privileges. 
    *   *Visualizer Action:* Triggers OSV SBOM audit aggressively. Requires 100% test coverage on changed boundaries.
*   **Tier 2 (Server/Extensions):** 
    *   *Rule:* Standard review. 
    *   *Visualizer Action:* Normal boundary diff generation.
