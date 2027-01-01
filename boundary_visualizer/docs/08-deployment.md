# 08 — Deployment & Configuration

This document outlines how to configure the Boundary Visualizer for deployment, specifically focusing on the required permissions and environment variables needed to integrate with GitHub and Bugzilla in a multi-user environment.

## 1. GitHub OAuth App Configuration

To allow users to log in, you must create a GitHub OAuth Application.

1. Go to **Settings > Developer Settings > OAuth Apps** in your GitHub account or Organization.
2. Click **New OAuth App**.
3. **Application Name:** Boundary Visualizer (or similar).
4. **Homepage URL:** The root URL of your deployment (e.g., `https://boundary.internal.example.com`).
5. **Authorization callback URL:** Must exactly match the deployment domain plus the ueberauth callback path: `https://boundary.internal.example.com/auth/github/callback`.
6. Once created, generate a **Client Secret**.

### 1.1 Environment Variables
Set the following in your deployment environment:
*   `GITHUB_CLIENT_ID`: The Client ID of the OAuth App.
*   `GITHUB_CLIENT_SECRET`: The generated Client Secret.
*   `GITHUB_ALLOWED_ORG` (Optional): To restrict logins to a specific organization, set this to the organization slug (e.g., `suse`).

## 2. Server GitHub PAT (Personal Access Token)

While users authenticate via OAuth for personal actions, the backend `SyncWorker` requires a high-level token to silently ingest data across multiple repositories.

1. Create a Fine-Grained Personal Access Token (or GitHub App) belonging to a machine/service account.
2. **Permissions Required:**
    *   `Contents`: Read (to fetch `.review/` files).
    *   `Pull Requests`: Read & Write (to read diffs and post summary comments).
    *   `Webhooks`: Read & Write (if allowing the visualizer to auto-configure repo webhooks).
3. Set `GITHUB_TOKEN` (or `GITHUB_SERVER_TOKEN`) in the environment.

## 3. Bugzilla Configuration

Bugzilla integration requires a valid instance URL and per-user API keys.

1. Set `BUGZILLA_INSTANCE_URL` (or `BUGZILLA_API_URL`) in your deployment environment (e.g., `https://bugzilla.suse.com/rest`).
2. **User Configuration:** The deployment does *not* need a global Bugzilla API key. Instead, each developer logs into the Boundary Visualizer, navigates to `/settings/integrations`, and provides their personal Bugzilla API Key. This ensures that updates made to Bugzilla via the visualizer UI are properly attributed to the individual developer.

## 4. Database Setup

Ensure PostgreSQL is running and accessible. Run migrations on deployment:
```bash
MIX_ENV=prod mix ecto.migrate
```

## 5. Security & Admin Bootstrapping

The application uses an automatic admin bootstrap mechanism. **The very first user who successfully logs in via GitHub OAuth will automatically be granted the `is_admin = true` database flag.**

That user can then navigate to `/settings/users` to manually promote other team members to the Admin role.
