# 08 — GitHub & Bugzilla Configuration Guide

This guide details how to configure GitHub and Bugzilla integrations for the **Boundary Visualizer** application. Proper configuration is required for both interactive user authentication (logging into the web UI) and background server-to-server data synchronization (fetching PRs, calculating SLAs, tracking Bugzilla statuses).

---

## 1. GitHub Configuration

The application interacts with GitHub in three distinct ways: User Login (OAuth), Server-Side Data Fetching (PAT/App Token), and Event Notifications (Webhooks).

### 1.1. User Login (OAuth Application)
To allow engineers to log into the Boundary Visualizer interface, you need a GitHub OAuth App.

1. Go to your GitHub Organization (or personal) Settings -> **Developer settings** -> **OAuth Apps** -> **New OAuth App**.
2. **Application name**: Boundary Visualizer (or similar).
3. **Homepage URL**: `https://your-boundary-visualizer-domain.com` (or `http://localhost:4000` for local dev).
4. **Authorization callback URL**: `https://your-boundary-visualizer-domain.com/auth/github/callback` (or `http://localhost:4000/auth/github/callback`).
5. Generate a new Client Secret.
6. **Required Environment Variables**:
   * `GITHUB_CLIENT_ID=<your_client_id>`
   * `GITHUB_CLIENT_SECRET=<your_client_secret>`
   * `GITHUB_ALLOWED_ORG=<your_org_name>` *(Optional: Restricts login to members of a specific GitHub organization).*

### 1.2. Server-Side Data Synchronization (Personal Access Token)
Background jobs (via Oban) fetch PR status, review aging, and organization repositories without relying on an active user's session.

1. Go to **Developer settings** -> **Personal access tokens** -> **Tokens (classic)** (or Fine-grained tokens).
2. Generate a new token.
   * **Scopes required**: `repo` (to read PRs, reviews, and commit statuses) and `read:org` (to list repositories within the organization).
3. **Required Environment Variables**:
   * `GITHUB_TOKEN=<your_generated_pat>`
   * `TRACKED_REPOS=repo1,repo2,repo3` *(Optional: Comma-separated list of specific repositories to sync. If omitted, it will attempt to sync all repos the token can see).*

### 1.3. Webhooks Setup
Webhooks allow Boundary Visualizer to react instantly to PR opens, reviews, and pushes without constant polling.

1. Navigate to your GitHub Repository Settings (or Organization Settings) -> **Webhooks** -> **Add webhook**.
2. **Payload URL**: `https://your-boundary-visualizer-domain.com/webhooks/github` (Must be publicly accessible or forwarded via ngrok for local dev).
3. **Content type**: `application/json`
4. **Secret**: Generate a strong random string (e.g., `openssl rand -hex 32`).
5. **Which events would you like to trigger this webhook?**: Select **Let me select individual events**.
   * [x] Pull requests
   * [x] Pull request reviews
   * [x] Pushes
6. **Required Environment Variables**:
   * `GITHUB_WEBHOOK_SECRET=<your_webhook_secret>`

---

## 2. Bugzilla Configuration

The system fetches status updates for CVEs and linked bugs directly from Bugzilla.

### 2.1 API Access
To avoid rate limits and access restricted/embargoed bugs (if applicable to your environment), configure an API Key.

1. Log into your Bugzilla instance (e.g., `https://bugzilla.suse.com`).
2. Go to **Preferences** -> **API Keys**.
3. Generate a new key and name it "Boundary Visualizer".
4. **Required Environment Variables**:
   * `BUGZILLA_API_URL=https://bugzilla.suse.com/rest` *(Defaults to SUSE's instance if not provided).*
   * `BUGZILLA_API_KEY=<your_generated_api_key>`

---

## 3. Environment Variable Summary Reference

When deploying (e.g., in Docker, Helm, or `config/runtime.exs`), ensure the following variables are present in the environment:

```bash
# === GitHub OAuth (Interactive Login) ===
GITHUB_CLIENT_ID=Iv1.abcdef1234567890
GITHUB_CLIENT_SECRET=abcdef...
GITHUB_ALLOWED_ORG=my-company-org

# === GitHub Server Sync (Background Data) ===
GITHUB_TOKEN=ghp_abcdef...
TRACKED_REPOS=trento-web,trento-agent,contracts

# === GitHub Webhooks ===
GITHUB_WEBHOOK_SECRET=super_secret_hmac_string

# === Bugzilla Configuration ===
BUGZILLA_INSTANCE_URL=https://bugzilla.suse.com/rest

---

## 4. Running with Docker & Reusing an Existing Database

### 4.1 Running with Docker Compose (Bundled Database)
```bash
docker compose up -d --build
```

### 4.2 Reusing an Existing Database
Point `DATABASE_URL` to your existing PostgreSQL instance. The container automatically executes `bin/boundary_visualizer eval "BoundaryVisualizer.ReleaseTasks.migrate()"` on boot to ensure required schema tables are present without modifying any other data.

- **Host PostgreSQL:** Set `DATABASE_URL="ecto://user:pass@host.docker.internal:5432/your_db"` and run with `--add-host=host.docker.internal:host-gateway`.
- **Existing Container:** Connect `web` to your database container's Docker network and set `DATABASE_URL="ecto://user:pass@<container_name>:5432/your_db"`.
- **Remote / RDS Database:** Set `DATABASE_URL="ecto://user:pass@<remote_host>:5432/your_db?ssl=true"`.

