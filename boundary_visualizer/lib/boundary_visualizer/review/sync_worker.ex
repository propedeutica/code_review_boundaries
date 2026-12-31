defmodule BoundaryVisualizer.Review.SyncWorker do
  @moduledoc """
  Oban worker for background synchronizations, such as PR review SLA tracking and Bugzilla bug status refresh.
  """
  use Oban.Worker, queue: :sync

  alias BoundaryVisualizer.Review
  alias BoundaryVisualizer.GithubClient

  @impl Oban.Worker
  def perform(%Oban.Job{
        args: %{"type" => "sync_pr", "repo_id" => repo_id, "pr_number" => pr_number}
      }) do
    token = System.get_env("GITHUB_TOKEN")

    # We should have a way to get owner/repo from repo_id
    repo = Review.get_repository!(repo_id)

    with {:ok, pr_data} <- GithubClient.get_pull_request(token, repo.owner, repo.name, pr_number),
         {:ok, reviews_data} <-
           GithubClient.list_pull_request_reviews(token, repo.owner, repo.name, pr_number) do
      wait_time = GithubClient.calculate_review_wait_time(pr_data, reviews_data)

      # Determine if there are focus items / bugs linked
      linked = GithubClient.list_linked_issues_and_bugs(pr_data["body"] || "")

      bug_ids =
        Enum.filter(linked, fn {type, _id} -> type == :bugzilla end) |> Enum.map(&elem(&1, 1))

      # Find or update the PR record
      attrs = %{
        number: pr_number,
        title: pr_data["title"],
        state: pr_data["state"],
        draft: pr_data["draft"],
        review_wait_seconds: wait_time,
        opened_at: pr_data["created_at"],
        updated_at: pr_data["updated_at"],
        repository_id: repo_id,
        focus_items: %{"linked_bugs" => bug_ids}
      }

      Review.upsert_pull_request(attrs)

      {:ok, :synced}
    else
      {:error, reason} -> {:error, reason}
    end
  end

  def perform(%Oban.Job{args: %{"type" => "sync_org", "org" => org}}) do
    token = System.get_env("GITHUB_TOKEN")
    subset = get_tracked_repos_subset()

    case GithubClient.sync_org_repos(token, org, subset) do
      {:ok, :synced} -> {:ok, :synced}
      {:error, reason} -> {:error, reason}
    end
  end

  defp get_tracked_repos_subset do
    # Might be configured as a comma-separated list
    case System.get_env("TRACKED_REPOS") do
      nil -> nil
      "" -> nil
      list -> String.split(list, ",", trim: true)
    end
  end
end
