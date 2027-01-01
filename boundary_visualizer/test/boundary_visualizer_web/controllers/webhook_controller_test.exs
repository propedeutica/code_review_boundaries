defmodule BoundaryVisualizerWeb.WebhookControllerTest do
  use BoundaryVisualizerWeb.ConnCase
  import BoundaryVisualizer.ReviewFixtures

  setup do
    secret = "test_webhook_secret_123"
    System.put_env("GITHUB_WEBHOOK_SECRET", secret)
    on_exit(fn -> System.delete_env("GITHUB_WEBHOOK_SECRET") end)

    repo = repository_fixture(%{owner: "TestOrg", name: "test-repo"})
    {:ok, repo: repo, secret: secret}
  end

  test "returns 401 when HMAC signature is invalid", %{conn: conn} do
    conn =
      conn
      |> put_req_header("x-github-event", "pull_request")
      |> put_req_header("x-hub-signature-256", "sha256=invalid")
      |> post(~p"/webhooks/github", %{})

    assert response(conn, 401) == "Invalid signature"
  end

  test "returns 200 and processes pull_request webhook when signature matches", %{
    conn: conn,
    repo: repo,
    secret: secret
  } do
    body =
      Jason.encode!(%{
        "action" => "opened",
        "pull_request" => %{"number" => 99},
        "repository" => %{"name" => repo.name, "owner" => %{"login" => repo.owner}}
      })

    sig = "sha256=" <> (:crypto.mac(:hmac, :sha256, secret, body) |> Base.encode16(case: :lower))

    conn =
      conn
      |> put_req_header("content-type", "application/json")
      |> put_req_header("x-github-event", "pull_request")
      |> put_req_header("x-hub-signature-256", sig)
      |> post(~p"/webhooks/github", body)

    assert response(conn, 200) == "OK"
  end
end
