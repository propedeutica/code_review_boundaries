defmodule BoundaryVisualizerWeb.WebhookController do
  use BoundaryVisualizerWeb, :controller

  @moduledoc """
  Handles unauthenticated webhooks from GitHub, verifying them via HMAC.
  """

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
    # Find repo in DB and enqueue sync if tracked
    owner = repo["owner"]["login"]
    name = repo["name"]
    
    if repo_record = BoundaryVisualizer.Review.get_repository_by_name(owner, name) do
      %{
        "type" => "sync_pr",
        "repo_id" => repo_record.id,
        "pr_number" => pr["number"]
      }
      |> Oban.Job.new(queue: :sync)
      |> Oban.insert()
    end
  end

  defp handle_pull_request_review(params) do
    # Re-sync PR to update review SLAs
    handle_pull_request(params)
  end

  defp handle_push(_params) do
    # Trigger boundary ingestion or snapshot update
    :ok
  end

  defp verify_github_signature(conn, _opts) do
    secret = System.get_env("GITHUB_WEBHOOK_SECRET")
    
    if is_nil(secret) do
      # If no secret configured, fail or skip? Usually fail for security.
      conn |> send_resp(500, "Webhook secret not configured") |> halt()
    else
      signature = get_req_header(conn, "x-hub-signature-256") |> List.first() || ""
      
      # For plug to read body, it might need caching, but assuming standard Plug.Parsers is configured
      # To do true HMAC we need the raw body. 
      # In Phoenix, usually we configure `Plug.Parsers` with `body_reader: {CacheBodyReader, :read_body, []}`
      # Assuming we have access to it via assigns:
      raw_body = conn.assigns[:raw_body] || ""
      
      expected = "sha256=" <> (:crypto.mac(:hmac, :sha256, secret, raw_body) |> Base.encode16(case: :lower))
      
      if Plug.Crypto.secure_compare(signature, expected) do
        conn
      else
        conn |> send_resp(401, "Invalid signature") |> halt()
      end
    end
  end
end
