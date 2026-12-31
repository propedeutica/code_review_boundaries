defmodule BoundaryVisualizer.GithubClient do
  @moduledoc """
  Client for interacting with the GitHub API.
  """
  
  def client(token) do
    Req.new(
      base_url: "https://api.github.com",
      auth: {:bearer, token},
      headers: [
        {"Accept", "application/vnd.github.v3+json"},
        {"X-GitHub-Api-Version", "2022-11-28"}
      ]
    )
  end

  def get_pull_request(token, owner, repo, pr_number) do
    client(token)
    |> Req.get(url: "/repos/#{owner}/#{repo}/pulls/#{pr_number}")
    |> handle_response()
  end

  def list_org_repos(token, org, opts \\ []) do
    client(token)
    |> Req.get(url: "/orgs/#{org}/repos", params: opts)
    |> handle_response()
  end

  def sync_org_repos(token, org, tracked_subset \\ nil) do
    # Fetch repositories and index them in our DB
    with {:ok, repos} <- list_org_repos(token, org) do
      repos
      |> Enum.filter(fn repo ->
        is_nil(tracked_subset) or repo["name"] in tracked_subset
      end)
      |> Enum.map(fn repo ->
        attrs = %{
          owner: org,
          name: repo["name"],
          default_branch: repo["default_branch"],
          tracked_branches: [repo["default_branch"]],
          last_synced_at: DateTime.utc_now() |> DateTime.truncate(:second)
        }
        
        # Depending on our logic, we upsert them. We will use a dedicated function in Review context.
        BoundaryVisualizer.Review.upsert_repository(attrs)
      end)
      {:ok, :synced}
    end
  end

  def list_pull_request_reviews(token, owner, repo, pr_number) do
    client(token)
    |> Req.get(url: "/repos/#{owner}/#{repo}/pulls/#{pr_number}/reviews")
    |> handle_response()
  end

  def calculate_review_wait_time(pr, reviews) do
    # Find the earliest review requested time or just use created_at
    # In a full implementation, we'd query the PR's timeline for 'review_requested' events.
    # For now, let's just use the PR created_at if no reviews are found, 
    # or the last review submitted_at if someone already reviewed.
    base_time_str = 
      case List.last(reviews) do
        nil -> pr["created_at"]
        review -> review["submitted_at"] || pr["created_at"]
      end

    case DateTime.from_iso8601(base_time_str) do
      {:ok, base_time, _offset} ->
        DateTime.diff(DateTime.utc_now(), base_time, :second)
      _ ->
        0
    end
  end

  def list_linked_issues_and_bugs(pr_body) when is_binary(pr_body) do
    # Regex to find GitHub issues like #123 and Bugzilla like bsc#123456
    gh_issues = Regex.scan(~r/#(\d+)/, pr_body) |> Enum.map(fn [_, id] -> {:github, id} end)
    bz_bugs = Regex.scan(~r/(?:bsc|boo)#(\d+)/i, pr_body) |> Enum.map(fn [_, id] -> {:bugzilla, id} end)
    
    gh_issues ++ bz_bugs
  end
  def list_linked_issues_and_bugs(_), do: []

  defp handle_response({:ok, %{status: 200, body: body}}), do: {:ok, body}
  defp handle_response({:ok, %{status: status, body: body}}), do: {:error, {status, body}}
  defp handle_response({:error, reason}), do: {:error, reason}
end
