defmodule BoundaryVisualizer.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      BoundaryVisualizerWeb.Telemetry,
      BoundaryVisualizer.Repo,
      {DNSCluster,
       query: Application.get_env(:boundary_visualizer, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: BoundaryVisualizer.PubSub},
      # Start a worker by calling: BoundaryVisualizer.Worker.start_link(arg)
      # {BoundaryVisualizer.Worker, arg},
      # Start to serve requests, typically the last entry
      BoundaryVisualizerWeb.Endpoint,
      {Oban, Application.fetch_env!(:boundary_visualizer, Oban)}
    ]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: BoundaryVisualizer.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    BoundaryVisualizerWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
