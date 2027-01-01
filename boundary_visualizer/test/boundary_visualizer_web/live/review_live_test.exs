defmodule BoundaryVisualizerWeb.ReviewLiveTest do
  use BoundaryVisualizerWeb.ConnCase
  import Phoenix.LiveViewTest
  import BoundaryVisualizer.AccountsFixtures
  import BoundaryVisualizer.ReviewFixtures

  setup %{conn: conn} do
    user = user_fixture(%{is_admin: true})
    repo = repository_fixture(%{owner: "CodeReview", name: "boundary_visualizer"})
    pr = pull_request_fixture(%{repository_id: repo.id, number: 1, title: "Add gRPC Auth Bridge"})

    _snapshot =
      boundary_snapshot_fixture(%{
        repository_id: repo.id,
        pull_request_id: pr.id,
        components: [
          %{
            "id" => "AuthService.Login",
            "type" => "grpc_method",
            "status" => "modified",
            "file" => "proto/auth.proto",
            "review_focus" => %{
              "requires_detailed_review" => true,
              "reasons" => ["Field number changed"]
            }
          }
        ],
        relationships: []
      })

    authed_conn = log_in_user(conn, user)
    {:ok, conn: authed_conn, user: user, repo: repo, pr: pr}
  end

  test "mounts and displays PR details and boundary graph", %{conn: conn, repo: repo, pr: pr} do
    {:ok, view, html} = live(conn, ~p"/repo/#{repo.owner}/#{repo.name}/pr/#{pr.number}")

    assert html =~ pr.title
    assert html =~ "PR ##{pr.number}"
    assert has_element?(view, "#boundary-graph")
  end

  test "selects a node and switches drawer tabs", %{conn: conn, repo: repo, pr: pr} do
    {:ok, view, _html} = live(conn, ~p"/repo/#{repo.owner}/#{repo.name}/pr/#{pr.number}")

    view
    |> element("#boundary-graph")
    |> render_hook("select_node", %{"id" => "AuthService.Login"})

    assert has_element?(view, "h2", "AuthService.Login")
    assert has_element?(view, "button", "1. Boundary Diff")

    # Switch to Deep State tab
    view
    |> element("button", "2. Deep State")
    |> render_click()

    assert render(view) =~ "Deep State"
  end
end
