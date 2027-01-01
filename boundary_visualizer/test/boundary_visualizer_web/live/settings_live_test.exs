defmodule BoundaryVisualizerWeb.SettingsLiveTest do
  use BoundaryVisualizerWeb.ConnCase
  import Phoenix.LiveViewTest
  import BoundaryVisualizer.AccountsFixtures

  setup %{conn: conn} do
    admin = user_fixture(%{is_admin: true, login: "admin_user"})
    user2 = user_fixture(%{is_admin: false, login: "regular_user"})
    authed_conn = log_in_user(conn, admin)
    {:ok, conn: authed_conn, admin: admin, user2: user2}
  end

  test "updates bugzilla api key in integrations", %{conn: conn, admin: admin} do
    {:ok, view, html} = live(conn, ~p"/settings/integrations")
    assert html =~ admin.login

    view
    |> form("form", %{"user" => %{"bugzilla_api_key" => "secret_key_123"}})
    |> render_submit()

    assert render(view) =~ "Bugzilla API key saved successfully."
    updated = BoundaryVisualizer.Accounts.get_user!(admin.id)
    assert updated.bugzilla_api_key == "secret_key_123"
  end

  test "lists users and toggles role", %{conn: conn, user2: user2} do
    {:ok, view, html} = live(conn, ~p"/settings/users")
    assert html =~ user2.name

    view
    |> element("button[phx-value-id='#{user2.id}']", "Promote")
    |> render_click()

    assert render(view) =~ "User promoted to admin."
    assert BoundaryVisualizer.Accounts.get_user!(user2.id).is_admin == true
  end
end
