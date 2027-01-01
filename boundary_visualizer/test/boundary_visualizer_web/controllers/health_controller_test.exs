defmodule BoundaryVisualizerWeb.HealthControllerTest do
  use BoundaryVisualizerWeb.ConnCase

  test "GET /api/health returns 200 and connected status", %{conn: conn} do
    conn = get(conn, ~p"/api/health")
    assert json_response(conn, 200) == %{"status" => "ok", "database" => "connected"}
  end
end
