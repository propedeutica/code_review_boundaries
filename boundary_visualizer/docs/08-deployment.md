# 08 — Deployment & Configuration

This document outlines how to deploy and configure **Boundary Visualizer**, including containerization, reusing an existing PostgreSQL database, and integrating with GitHub and Bugzilla in a multi-user environment.

---

## 1. Container Architecture

The application includes a production-grade multi-stage container build:

```text
┌────────────────────────────────────────────────────────┐
│ Stage 1: Build (hexpm/elixir:1.18.1-erlang-27.2-alpine)│
│  - Install build tools, git, nodejs, npm               │
│  - Fetch and compile prod dependencies                │
│  - Install assets npm deps (cytoscape, cytoscape-dagre)│
│  - Compile Tailwind & ESBuild (mix assets.deploy)       │
│  - Generate compiled OTP release (mix release)         │
└──────────────────────────┬─────────────────────────────┘
                           │ Copy release binary
                           ▼
┌────────────────────────────────────────────────────────┐
│ Stage 2: Runtime (alpine:3.21)                         │
│  - Minimal shared libs: libstdc++, openssl, ncurses    │
│  - Non-root user: appuser                              │
│  - Automated migration runner via entrypoint.sh        │
│  - HTTP Liveness / Readiness probe on /api/health       │
└────────────────────────────────────────────────────────┘
```

### 1.1 Automated Migrations at Boot
The container `entrypoint.sh` executes database migrations using the release's built-in evaluator before starting Bandit/Phoenix:

```bash
/app/bin/boundary_visualizer eval "BoundaryVisualizer.ReleaseTasks.migrate()"
```
This safely creates and updates all required Ecto tables and indexes without requiring `mix` or compilation tools in the production container image.

### 1.2 Health Check Probe
A read-only liveness check is available at `/api/health`. It runs `SELECT 1` on the database to confirm end-to-end readiness:
```bash
curl -f http://localhost:4000/api/health
# Returns HTTP 200: {"status": "ok", "database": "connected"}
```

---

## 2. Reusing an Existing PostgreSQL Database

Boundary Visualizer uses Ecto, which reads the connection configuration from `DATABASE_URL`:
```text
ecto://<USER>:<PASSWORD>@<HOST>:<PORT>/<DATABASE_NAME>
```

When connecting to an existing database, Ecto migrations create only its own tables (`users`, `repositories`, `pull_requests`, `boundary_snapshots`, `test_runs`, `cve_entries`, `release_deltas`, `oban_jobs`). It does **not** drop or modify other tables in your database.

### Scenario A: PostgreSQL Running on the Host Machine

If PostgreSQL is running directly on the host machine (e.g. `localhost:5432`):

#### Using `docker run`:
Map `host.docker.internal` to the host gateway:
```bash
docker run -d \
  --name boundary_visualizer \
  -p 4000:4000 \
  --add-host=host.docker.internal:host-gateway \
  -e PHX_SERVER=true \
  -e PHX_HOST=localhost \
  -e PORT=4000 \
  -e DATABASE_URL="ecto://postgres:your_password@host.docker.internal:5432/your_existing_db" \
  -e SECRET_KEY_BASE="A_LONG_RANDOM_SECRET_KEY_BASE_AT_LEAST_64_BYTES_LONG" \
  -e GITHUB_CLIENT_ID="your_client_id" \
  -e GITHUB_CLIENT_SECRET="your_client_secret" \
  -e GITHUB_TOKEN="ghp_your_token" \
  -e GITHUB_WEBHOOK_SECRET="your_secret" \
  -e BUGZILLA_INSTANCE_URL="https://bugzilla.suse.com/rest" \
  boundary_visualizer:latest
```

#### Using `docker-compose.yml`:
Remove the bundled `db` service and set `extra_hosts` on `web`:
```yaml
services:
  web:
    build:
      context: ./boundary_visualizer
      dockerfile: Dockerfile
    container_name: boundary_visualizer_web
    restart: unless-stopped
    extra_hosts:
      - "host.docker.internal:host-gateway"
    ports:
      - "4000:4000"
    environment:
      MIX_ENV: prod
      PHX_SERVER: "true"
      PHX_HOST: "localhost"
      PORT: 4000
      DATABASE_URL: "ecto://postgres:your_password@host.docker.internal:5432/your_existing_db"
      SECRET_KEY_BASE: "${SECRET_KEY_BASE}"
      GITHUB_CLIENT_ID: "${GITHUB_CLIENT_ID:-}"
      GITHUB_CLIENT_SECRET: "${GITHUB_CLIENT_SECRET:-}"
      GITHUB_ALLOWED_ORG: "${GITHUB_ALLOWED_ORG:-}"
      GITHUB_TOKEN: "${GITHUB_TOKEN:-}"
      GITHUB_WEBHOOK_SECRET: "${GITHUB_WEBHOOK_SECRET:-}"
      BUGZILLA_INSTANCE_URL: "${BUGZILLA_INSTANCE_URL:-https://bugzilla.suse.com/rest}"
```
Run with:
```bash
docker compose up -d web
```

---

### Scenario B: PostgreSQL Running in Another Docker Container

If your existing PostgreSQL instance is already running inside a container (e.g. named `shared_postgres` on Docker network `backend_network`):

Connect the `web` service to that external network:
```yaml
services:
  web:
    build:
      context: ./boundary_visualizer
      dockerfile: Dockerfile
    container_name: boundary_visualizer_web
    restart: unless-stopped
    networks:
      - backend_network
    ports:
      - "4000:4000"
    environment:
      MIX_ENV: prod
      PHX_SERVER: "true"
      PHX_HOST: "localhost"
      PORT: 4000
      DATABASE_URL: "ecto://postgres:your_password@shared_postgres:5432/your_existing_db"
      SECRET_KEY_BASE: "${SECRET_KEY_BASE}"
      GITHUB_CLIENT_ID: "${GITHUB_CLIENT_ID:-}"
      GITHUB_CLIENT_SECRET: "${GITHUB_CLIENT_SECRET:-}"
      GITHUB_ALLOWED_ORG: "${GITHUB_ALLOWED_ORG:-}"
      GITHUB_TOKEN: "${GITHUB_TOKEN:-}"
      GITHUB_WEBHOOK_SECRET: "${GITHUB_WEBHOOK_SECRET:-}"
      BUGZILLA_INSTANCE_URL: "${BUGZILLA_INSTANCE_URL:-https://bugzilla.suse.com/rest}"

networks:
  backend_network:
    external: true
```

---

### Scenario C: Remote / Managed Cloud Database (e.g. AWS RDS, DigitalOcean)

Provide the remote database connection string in your `.env` or environment:
```bash
DATABASE_URL="ecto://dbuser:dbpassword@rds.your-region.rds.amazonaws.com:5432/boundary_visualizer_prod?ssl=true"
```
Start the container:
```bash
docker compose up -d web
```

---

## 3. HTTPS Configuration

The application is fully designed and configured for HTTPS in production:

### 3.1 Architecture: TLS Termination at Reverse Proxy (Recommended)
In container and cloud deployments (AWS ALB, Caddy, Nginx, Traefik, Cloudflare, Kubernetes Ingress), TLS is terminated at the proxy/load balancer, which forwards HTTP traffic to the container port (default `4000`) with standard forwarding headers:

```text
Client (Browser) ──[ HTTPS / WSS ]──> Reverse Proxy / Ingress ──[ HTTP:4000 ]──> Container
                                       - X-Forwarded-Proto: https
                                       - X-Forwarded-Host: yourdomain.com
```

- **HSTS & Force SSL:** `config/prod.exs` enables `force_ssl: [rewrite_on: [:x_forwarded_proto], exclude: [paths: ["/api/health"], hosts: ["localhost", "127.0.0.1"]]]`. When the reverse proxy sends `X-Forwarded-Proto: https`, Phoenix automatically rewrites the request scheme to HTTPS, sets Strict-Transport-Security headers, and ensures all links and OAuth callbacks use `https://`.
- **LiveView WebSockets over SSL (`wss://`):** In `config/runtime.exs`, `url: [host: host, port: 443, scheme: "https"]` ensures LiveView connections upgrade directly to secure WebSockets (`wss://`).
- **Health check exclusion:** The read-only `/api/health` probe is excluded from forced SSL redirects so internal load balancer / container healthchecks over HTTP return 200 without 301 redirects.

Set in production:
```bash
PHX_HOST="your-app-domain.com"
PORT=4000
```

### 3.2 Direct TLS Termination in Container (Bandit / SSL)
If you need the container to terminate TLS directly without a reverse proxy, mount your SSL certificate and private key, and provide:

```bash
SSL_CERT_PATH="/app/certs/server.crt"
SSL_KEY_PATH="/app/certs/server.key"
HTTPS_PORT=443
```
`config/runtime.exs` will automatically configure Bandit to bind on port 443 with strong TLS cipher suites.

---

## 4. GitHub OAuth App Configuration

To allow users to log in, create a GitHub OAuth Application:

1. Go to **Settings > Developer Settings > OAuth Apps** in your GitHub account or Organization.
2. Click **New OAuth App**.
3. **Application Name:** Boundary Visualizer (or similar).
4. **Homepage URL:** The root URL of your deployment (e.g., `https://boundary.internal.example.com`).
5. **Authorization callback URL:** Must match `<DEPLOYMENT_URL>/auth/github/callback`.
6. Generate a **Client Secret**.

### Environment Variables
* `GITHUB_CLIENT_ID`: The Client ID of the OAuth App.
* `GITHUB_CLIENT_SECRET`: The generated Client Secret.
* `GITHUB_ALLOWED_ORG` *(Optional)*: Restrict logins strictly to members of a GitHub organization slug (e.g., `suse`).

---

## 5. Server GitHub PAT (Personal Access Token)

While users authenticate via OAuth for personal actions, the backend `SyncWorker` uses a machine token to ingest data across repositories in the background.

1. Create a Fine-Grained Personal Access Token (or GitHub App) for the service account.
2. **Permissions Required:**
   * `Contents`: Read (to fetch `.review/` files).
   * `Pull Requests`: Read & Write (to read diffs and post review comments).
   * `Webhooks`: Read & Write.
3. Set `GITHUB_TOKEN` in the environment.

---

## 6. Bugzilla Configuration

Bugzilla integration requires a valid instance URL and per-user API keys.

1. Set `BUGZILLA_INSTANCE_URL` in your deployment environment (e.g., `https://bugzilla.suse.com/rest`).
2. **Personal Integrations:** The deployment does not need a shared global Bugzilla API key. Instead, developers log in, navigate to `/settings/integrations`, and save their personal Bugzilla API Key. This ensures all Bugzilla updates are attributed to the correct author.

---

## 7. Security & Admin Bootstrapping

The application uses an automatic admin bootstrap mechanism:
**The very first user who successfully logs in via GitHub OAuth will automatically be granted the `is_admin = true` database flag.**

That administrator can then navigate to `/settings/users` to view and promote other team members to the Admin role.
