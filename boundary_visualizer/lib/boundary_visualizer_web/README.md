# Web Interface & Routing

This directory (`lib/boundary_visualizer_web/`) contains the web interface, API endpoints, and routing for the Boundary Visualizer application.

## Routing

All routes are defined in [`router.ex`](./router.ex). The routing is divided into several pipelines and scopes:

### 1. Browser Pipeline (`/`)
Handles standard HTML requests, session management, and CSRF protection.

- **`/`** - Home page (Publicly accessible).
- **`/login`** - Login page/request.
- **`/logout`** - Logout action.
- **`/auth/:provider`** - OAuth authentication request (e.g., GitHub).
- **`/auth/:provider/callback`** - OAuth callback handler.

### 2. Authenticated LiveViews (`/`)
Protected routes requiring the user to be logged in. Enforced by `BoundaryVisualizerWeb.AuthHooks.ensure_authenticated`.

- **`/repositories`** - Lists the repositories currently being watched (`RepositoryLive.Index`).
- **`/settings/integrations`** - Configure integration tokens for external services like GitHub and Bugzilla (`SettingsLive.Integrations`).
- **`/repo/:owner/:name/pr/:pr`** - Shows the Boundary Visualizer LiveView for a specific Pull Request (`ReviewLive`).

### 3. Webhooks (`/webhooks`)
Unprotected endpoints used for external services (e.g., GitHub, Bugzilla) to send events to the application.

- **`/webhooks/github`** - Receives push, pull request, and other events from GitHub.

### 4. Development Routes (`/dev`)
Available only in the `dev` environment.

- **`/dev/dashboard`** - Phoenix LiveDashboard for telemetry and metrics.
- **`/dev/mailbox`** - Swoosh mailbox preview for local email testing.

## Directory Structure

* **`components/`** - Reusable UI components (CoreComponents) and HTML layouts.
* **`controllers/`** - Standard Phoenix controllers for stateless requests (e.g., Auth, Webhooks, error handling).
* **`live/`** - Phoenix LiveView modules for real-time, interactive pages.
* **`endpoint.ex`** - The boundary where all requests begin, configuring the connection and static file serving.
* **`router.ex`** - The central routing file mapping URLs to Controllers and LiveViews.
* **`telemetry.ex`** - Configures the metrics and instrumentation for the web requests.
