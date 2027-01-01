defmodule BoundaryVisualizerWeb.AuthController do
  use BoundaryVisualizerWeb, :controller
  plug Ueberauth

  alias BoundaryVisualizer.Accounts

  def request(conn, _params) do
    # Ueberauth intercepts this route.
    # We can just redirect to GitHub if Ueberauth didn't already
    redirect(conn, to: "/auth/github")
  end

  def delete(conn, _params) do
    conn
    |> put_flash(:info, "You have been logged out!")
    |> clear_session()
    |> redirect(to: "/")
  end

  def callback(%{assigns: %{ueberauth_failure: _fails}} = conn, _params) do
    conn
    |> put_flash(:error, "Failed to authenticate.")
    |> redirect(to: "/")
  end

  def callback(%{assigns: %{ueberauth_auth: auth}} = conn, _params) do
    case find_or_create_user(auth) do
      {:ok, user} ->
        # Save token to session for API requests
        token = auth.credentials.token

        conn
        |> put_flash(:info, "Successfully authenticated as #{user.login}.")
        |> put_session(:user_id, user.id)
        |> put_session(:github_token, token)
        |> configure_session(renew: true)
        |> redirect(to: "/")

      {:error, reason} ->
        conn
        |> put_flash(:error, reason)
        |> redirect(to: "/")
    end
  end

  defp find_or_create_user(auth) do
    allowed_org = System.get_env("GITHUB_ALLOWED_ORG")

    if is_nil(allowed_org) or allowed_org == "" do
      upsert_user(auth)
    else
      check_org_membership(auth, allowed_org)
    end
  end

  defp check_org_membership(auth, org) do
    token = auth.credentials.token
    # Using org membership check for the current user token
    url = "https://api.github.com/user/memberships/orgs/#{org}"

    headers = [
      {"Authorization", "Bearer #{token}"},
      {"Accept", "application/vnd.github.v3+json"},
      {"X-GitHub-Api-Version", "2026-03-10"}
    ]

    case Req.get(url, headers: headers) do
      {:ok, %{status: 200, body: %{"state" => "active"}}} ->
        upsert_user(auth)

      _ ->
        {:error, "You are not an active member of the required organization '#{org}'."}
    end
  end

  defp upsert_user(auth) do
    login = auth.info.nickname || "user_#{auth.uid}"
    email = auth.info.email || "#{login}@users.noreply.github.com"

    user_info = %{
      github_id: to_string(auth.uid),
      login: login,
      name: auth.info.name || login,
      email: email,
      avatar_url: auth.info.image || ""
    }

    case Accounts.get_user_by_github_id(user_info.github_id) do
      nil ->
        # If this is the very first user in the system, promote them to admin
        user_info =
          if Accounts.count_users() == 0 do
            Map.put(user_info, :is_admin, true)
          else
            user_info
          end

        Accounts.create_user(user_info)

      user ->
        Accounts.update_user(user, user_info)
    end
  end
end
