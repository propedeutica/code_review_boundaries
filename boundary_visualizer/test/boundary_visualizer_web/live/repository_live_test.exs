defmodule BoundaryVisualizerWeb.RepositoryLiveTest do
  use BoundaryVisualizerWeb.ConnCase
  import Phoenix.LiveViewTest
  import BoundaryVisualizer.AccountsFixtures
  import BoundaryVisualizer.ReviewFixtures

  setup %{conn: conn} do
    admin = user_fixture(%{is_admin: true})
    repo = repository_fixture(%{owner: "CodeReview", name: "test_repo"})
    authed_conn = log_in_user(conn, admin)
    {:ok, conn: authed_conn, admin: admin, repo: repo}
  end

  test "lists repositories for admin", %{conn: conn, repo: repo} do
    {:ok, _view, html} = live(conn, ~p"/repositories")
    assert html =~ "Watched Repositories"
    assert html =~ "#{repo.owner} / #{repo.name}"
  end

  test "adds a new repository", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/repositories")

    view
    |> element("button", "Add Repository")
    |> render_click()

    view
    |> form("form", %{
      "repository" => %{
        "owner" => "NewOrg",
        "name" => "new_service",
        "default_branch" => "main"
      }
    })
    |> render_submit()

    assert render(view) =~ "NewOrg / new_service"
  end
end
