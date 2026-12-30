defmodule BoundaryVisualizerWeb.PageController do
  use BoundaryVisualizerWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
