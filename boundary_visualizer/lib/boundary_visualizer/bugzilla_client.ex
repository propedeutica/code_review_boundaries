defmodule BoundaryVisualizer.BugzillaClient do
  @moduledoc """
  Client for interacting with the Bugzilla API.
  """

  def client() do
    # Usually public or uses an api key
    base_url = System.get_env("BUGZILLA_API_URL") || "https://bugzilla.suse.com/rest"

    opts = [base_url: base_url]

    opts =
      if key = System.get_env("BUGZILLA_API_KEY"),
        do: Keyword.put(opts, :auth, {:bearer, key}),
        else: opts

    Req.new(opts)
  end

  def get_bug(id) do
    client()
    |> Req.get(url: "/bug", params: [id: id])
    |> handle_response()
  end

  def is_open?(status) do
    status in ["NEW", "ASSIGNED", "REOPENED"]
  end

  defp handle_response({:ok, %{status: 200, body: %{"bugs" => [bug | _]}}}), do: {:ok, bug}
  defp handle_response({:ok, %{status: 200, body: _}}), do: {:error, :not_found}
  defp handle_response({:ok, %{status: status, body: body}}), do: {:error, {status, body}}
  defp handle_response({:error, reason}), do: {:error, reason}
end
