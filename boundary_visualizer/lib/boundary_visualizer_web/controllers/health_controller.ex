defmodule BoundaryVisualizerWeb.HealthController do
  use BoundaryVisualizerWeb, :controller

  alias BoundaryVisualizer.Repo

  @doc """
  Read-only health check liveness probe querying the database with `SELECT 1`.
  """
  def check(conn, _params) do
    case Ecto.Adapters.SQL.query(Repo, "SELECT 1") do
      {:ok, _} ->
        json(conn, %{status: "ok", database: "connected"})

      {:error, reason} ->
        conn
        |> put_status(:service_unavailable)
        |> json(%{status: "error", database: inspect(reason)})
    end
  end
end
