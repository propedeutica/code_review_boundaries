defmodule BoundaryVisualizer.Repo do
  use Ecto.Repo,
    otp_app: :boundary_visualizer,
    adapter: Ecto.Adapters.Postgres
end
