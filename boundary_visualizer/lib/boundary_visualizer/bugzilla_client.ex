defmodule BoundaryVisualizer.BugzillaClient do
  @moduledoc """
  Client for interacting with the Bugzilla REST API v1.
  """

  @doc """
  Builds a Req client configured for Bugzilla.
  Accepts optional `:api_key` and `:base_url`.
  """
  def client(opts \\ []) do
    base_url =
      Keyword.get(
        opts,
        :base_url,
        System.get_env("BUGZILLA_INSTANCE_URL") ||
          System.get_env("BUGZILLA_API_URL") ||
          "https://bugzilla.suse.com/rest"
      )

    req_opts = [base_url: base_url]

    api_key = Keyword.get(opts, :api_key) || System.get_env("BUGZILLA_API_KEY")

    req_opts =
      if api_key && api_key != "" do
        Keyword.put(req_opts, :headers, [{"X-BUGZILLA-API-KEY", api_key}])
      else
        req_opts
      end

    Req.new(req_opts)
  end

  @doc """
  Fetches a single bug by ID.
  """
  def get_bug(id, opts \\ []) do
    client(opts)
    |> Req.get(url: "/bug", params: [id: id])
    |> handle_single_bug_response()
  end

  @doc """
  Fetches multiple bugs by their IDs.
  """
  def fetch_bugs(bug_ids, opts \\ [])
  def fetch_bugs([], _opts), do: {:ok, []}

  def fetch_bugs(bug_ids, opts) when is_list(bug_ids) do
    client(opts)
    |> Req.get(url: "/bug", params: [id: Enum.join(bug_ids, ",")])
    |> handle_bugs_response()
  end

  @doc """
  Fetches bugs and returns only those that are currently open.
  """
  def list_open_bugs(bug_ids, opts \\ []) when is_list(bug_ids) do
    with {:ok, bugs} <- fetch_bugs(bug_ids, opts) do
      open_bugs = Enum.filter(bugs, fn bug -> open?(bug["status"]) end)
      {:ok, open_bugs}
    end
  end

  @doc """
  Returns true if the bug status represents an open state.
  """
  def open?(status) do
    status in ["NEW", "ASSIGNED", "REOPENED", "UNCONFIRMED"]
  end

  defp handle_single_bug_response({:ok, %{status: 200, body: %{"bugs" => [bug | _]}}}),
    do: {:ok, bug}

  defp handle_single_bug_response({:ok, %{status: 200, body: _}}), do: {:error, :not_found}

  defp handle_single_bug_response({:ok, %{status: status, body: body}}),
    do: {:error, {status, body}}

  defp handle_single_bug_response({:error, reason}), do: {:error, reason}

  defp handle_bugs_response({:ok, %{status: 200, body: %{"bugs" => bugs}}}) when is_list(bugs),
    do: {:ok, bugs}

  defp handle_bugs_response({:ok, %{status: status, body: body}}), do: {:error, {status, body}}
  defp handle_bugs_response({:error, reason}), do: {:error, reason}
end
