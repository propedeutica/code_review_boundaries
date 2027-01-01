defmodule BoundaryVisualizer.GithubClient do
  @moduledoc """
  Client for interacting with the GitHub API.
  """

  def client(token) do
    opts = [
      base_url: "https://api.github.com",
      headers: [
        {"Accept", "application/vnd.github.v3+json"},
        {"X-GitHub-Api-Version", "2026-03-10"}
      ]
    ]

    opts =
      if is_binary(token) and token != "" do
        Keyword.put(opts, :auth, {:bearer, token})
      else
        opts
      end

    Req.new(opts)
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
    with {:ok, repos} <- list_org_repos(token, org) do
      repos
      |> Enum.filter(fn repo ->
        is_nil(tracked_subset) or repo["name"] in tracked_subset
      end)
      |> Enum.each(fn repo ->
        attrs = %{
          owner: org,
          name: repo["name"],
          default_branch: repo["default_branch"],
          tracked_branches: [repo["default_branch"]],
          last_synced_at: DateTime.utc_now() |> DateTime.truncate(:second)
        }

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

  def post_pr_review_summary(token, owner, repo, pr_number, markdown_body) do
    client(token)
    |> Req.post(
      url: "/repos/#{owner}/#{repo}/issues/#{pr_number}/comments",
      json: %{body: markdown_body}
    )
    |> handle_response()
  end

  def list_releases(token, owner, repo) do
    client(token)
    |> Req.get(url: "/repos/#{owner}/#{repo}/releases")
    |> handle_response()
  end

  def compare(token, owner, repo, from_tag, to_tag) do
    client(token)
    |> Req.get(url: "/repos/#{owner}/#{repo}/compare/#{from_tag}...#{to_tag}")
    |> handle_response()
  end

  def list_labels(token, owner, repo) do
    client(token)
    |> Req.get(url: "/repos/#{owner}/#{repo}/labels")
    |> handle_response()
  end

  def fetch_review_file(token, owner, repo, ref, path) do
    client(token)
    |> Req.get(
      url: "/repos/#{owner}/#{repo}/contents/.review/#{path}",
      params: [ref: ref]
    )
    |> handle_response()
  end

  def calculate_review_wait_time(pr, reviews) do
    base_time_str =
      case List.last(reviews) do
        nil -> pr["created_at"]
        review -> review["submitted_at"] || pr["created_at"]
      end

    case DateTime.from_iso8601(base_time_str || "") do
      {:ok, base_time, _offset} ->
        DateTime.diff(DateTime.utc_now(), base_time, :second)

      _ ->
        0
    end
  end

  def list_linked_issues_and_bugs(pr_body) when is_binary(pr_body) do
    gh_issues = Regex.scan(~r/#(\d+)/, pr_body) |> Enum.map(fn [_, id] -> {:github, id} end)

    bz_bugs =
      Regex.scan(~r/(?:bsc|boo)#(\d+)/i, pr_body) |> Enum.map(fn [_, id] -> {:bugzilla, id} end)

    gh_issues ++ bz_bugs
  end

  def list_linked_issues_and_bugs(_), do: []

  defp handle_response({:ok, %{status: status, body: body}}) when status in [200, 201],
    do: {:ok, body}

  defp handle_response({:ok, %{status: status, body: body}}), do: {:error, {status, body}}
  defp handle_response({:error, reason}), do: {:error, reason}
end

defmodule BoundaryVisualizer.GitHubClient do
  @moduledoc false
  defdelegate client(token), to: BoundaryVisualizer.GithubClient
  defdelegate get_pull_request(token, owner, repo, pr_number), to: BoundaryVisualizer.GithubClient
  defdelegate list_org_repos(token, org, opts \\ []), to: BoundaryVisualizer.GithubClient

  defdelegate sync_org_repos(token, org, tracked_subset \\ nil),
    to: BoundaryVisualizer.GithubClient

  defdelegate list_pull_request_reviews(token, owner, repo, pr_number),
    to: BoundaryVisualizer.GithubClient

  defdelegate post_pr_review_summary(token, owner, repo, pr_number, markdown_body),
    to: BoundaryVisualizer.GithubClient

  defdelegate list_releases(token, owner, repo), to: BoundaryVisualizer.GithubClient
  defdelegate compare(token, owner, repo, from_tag, to_tag), to: BoundaryVisualizer.GithubClient
  defdelegate list_labels(token, owner, repo), to: BoundaryVisualizer.GithubClient

  defdelegate fetch_review_file(token, owner, repo, ref, path),
    to: BoundaryVisualizer.GithubClient

  defdelegate calculate_review_wait_time(pr, reviews), to: BoundaryVisualizer.GithubClient
  defdelegate list_linked_issues_and_bugs(pr_body), to: BoundaryVisualizer.GithubClient
end
