defmodule BoundaryVisualizerWeb.WebhookController do
  use BoundaryVisualizerWeb, :controller

  @moduledoc """
  Handles unauthenticated webhooks from GitHub, verifying them via HMAC.
  """

  alias BoundaryVisualizer.Review
  alias BoundaryVisualizer.Review.SyncWorker

  # Skip CSRF for webhooks
  plug :verify_github_signature

  def github(conn, params) do
    event = get_req_header(conn, "x-github-event") |> List.first()

    case event do
      "pull_request" -> handle_pull_request(params)
      "pull_request_review" -> handle_pull_request_review(params)
      "push" -> handle_push(params)
      _ -> :ok
    end

    send_resp(conn, 200, "OK")
  end

  defp handle_pull_request(%{"action" => _action, "pull_request" => pr, "repository" => repo}) do
    owner = get_in(repo, ["owner", "login"])
    name = repo["name"]

    if repo_record = Review.get_repository_by_name(owner, name) do
      %{
        "type" => "sync_pr",
        "repo_id" => repo_record.id,
        "pr_number" => pr["number"]
      }
      |> SyncWorker.new()
      |> Oban.insert()
    end
  end

  defp handle_pull_request(_), do: :ok

  defp handle_pull_request_review(params) do
    handle_pull_request(params)
  end

  defp handle_push(_params) do
    :ok
  end

  defp verify_github_signature(conn, _opts) do
    secret = System.get_env("GITHUB_WEBHOOK_SECRET")

    if is_nil(secret) do
      conn |> send_resp(500, "Webhook secret not configured") |> halt()
    else
      signature = get_req_header(conn, "x-hub-signature-256") |> List.first() || ""
      raw_body = conn.private[:raw_body] || conn.assigns[:raw_body] || ""

      expected =
        "sha256=" <>
          (:crypto.mac(:hmac, :sha256, secret, raw_body) |> Base.encode16(case: :lower))

      if Plug.Crypto.secure_compare(signature, expected) do
        conn
      else
        conn |> send_resp(401, "Invalid signature") |> halt()
      end
    end
  end
end
