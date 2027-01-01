defmodule BoundaryVisualizer.Review.SyncWorker do
  @moduledoc """
  Oban worker for background synchronizations, such as PR review SLA tracking and Bugzilla bug status refresh.
  """
  use Oban.Worker, queue: :sync

  alias BoundaryVisualizer.GithubClient
  alias BoundaryVisualizer.Review

  @impl Oban.Worker
  def perform(%Oban.Job{
        args: %{"type" => "sync_pr", "repo_id" => repo_id, "pr_number" => pr_number}
      }) do
    token = System.get_env("GITHUB_TOKEN")
    repo = Review.get_repository!(repo_id)

    with {:ok, pr_data} <- GithubClient.get_pull_request(token, repo.owner, repo.name, pr_number),
         {:ok, reviews_data} <-
           GithubClient.list_pull_request_reviews(token, repo.owner, repo.name, pr_number) do
      attrs = build_pr_attrs(pr_data, reviews_data, repo_id, pr_number)

      case Review.upsert_pull_request(attrs) do
        {:ok, updated_pr} ->
          Phoenix.PubSub.broadcast(
            BoundaryVisualizer.PubSub,
            "repo:#{repo_id}",
            {:pull_request_updated, updated_pr}
          )

          {:ok, :synced}

        {:error, changeset} ->
          {:error, changeset}
      end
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

  defp build_pr_attrs(pr_data, reviews_data, repo_id, pr_number) do
    {bug_ids, linked_issues_map} = parse_linked_issues(pr_data["body"])
    {opened_at, github_updated_at} = parse_pr_dates(pr_data)
    author = extract_author(pr_data)

    focus_items =
      case bug_ids do
        [] -> []
        ids -> [%{"type" => "linked_bugs", "items" => ids}]
      end

    %{
      number: pr_number,
      title: pr_data["title"] || "PR ##{pr_number}",
      state: pr_data["state"] || "open",
      draft: pr_data["draft"] || false,
      author: author,
      opened_at: opened_at,
      github_updated_at: github_updated_at,
      review_requested_at: opened_at,
      review_status: determine_review_status(reviews_data),
      requested_reviewers: Enum.map(pr_data["requested_reviewers"] || [], & &1["login"]),
      assignees: Enum.map(pr_data["assignees"] || [], & &1["login"]),
      labels: Enum.map(pr_data["labels"] || [], & &1["name"]),
      linked_issues: linked_issues_map,
      open_bugs_count: length(bug_ids),
      review_focus_items: focus_items,
      repository_id: repo_id
    }
  end

  defp parse_linked_issues(body) do
    linked = GithubClient.list_linked_issues_and_bugs(body || "")

    bug_ids =
      linked
      |> Enum.filter(fn {type, _id} -> type == :bugzilla end)
      |> Enum.map(&elem(&1, 1))

    linked_issues_map =
      Enum.map(linked, fn {type, id} ->
        %{"type" => to_string(type), "id" => id}
      end)

    {bug_ids, linked_issues_map}
  end

  defp parse_pr_dates(pr_data) do
    opened_at = parse_datetime(pr_data["created_at"])

    updated_at =
      if pr_data["updated_at"], do: parse_datetime(pr_data["updated_at"]), else: opened_at

    {opened_at, updated_at}
  end

  defp extract_author(pr_data) do
    get_in(pr_data, ["user", "login"]) ||
      get_in(pr_data, ["user", "name"]) ||
      "unknown"
  end

  defp determine_review_status(reviews) when is_list(reviews) do
    cond do
      Enum.any?(reviews, &(&1["state"] == "CHANGES_REQUESTED")) -> "changes_requested"
      Enum.any?(reviews, &(&1["state"] == "APPROVED")) -> "approved"
      true -> "pending_review"
    end
  end

  defp determine_review_status(_), do: "pending_review"

  defp parse_datetime(nil), do: DateTime.utc_now() |> DateTime.truncate(:second)

  defp parse_datetime(iso_str) when is_binary(iso_str) do
    case DateTime.from_iso8601(iso_str) do
      {:ok, dt, _} -> DateTime.truncate(dt, :second)
      _ -> DateTime.utc_now() |> DateTime.truncate(:second)
    end
  end

  defp get_tracked_repos_subset do
    case System.get_env("TRACKED_REPOS") do
      nil -> nil
      "" -> nil
      list -> String.split(list, ",", trim: true)
    end
  end
end
