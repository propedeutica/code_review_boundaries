defmodule BoundaryVisualizerWeb.PageControllerTest do
  use BoundaryVisualizerWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ "Boundary Visualizer"
  end
end
