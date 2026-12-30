defmodule BoundaryVisualizer.ReviewFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `BoundaryVisualizer.Review` context.
  """

  @doc """
  Generate a repository.
  """
  def repository_fixture(attrs \\ %{}) do
    {:ok, repository} =
      attrs
      |> Enum.into(%{
        default_branch: "some default_branch",
        last_synced_at: ~U[2026-12-29 17:11:00Z],
        name: "some name",
        owner: "some owner",
        tracked_branches: ["option1", "option2"]
      })
      |> BoundaryVisualizer.Review.create_repository()

    repository
  end

  @doc """
  Generate a pull_request.
  """
  def pull_request_fixture(attrs \\ %{}) do
    {:ok, pull_request} =
      attrs
      |> Enum.into(%{
        assignees: ["option1", "option2"],
        author: "some author",
        draft: true,
        labels: ["option1", "option2"],
        linked_issues: [],
        number: 42,
        open_bugs_count: 42,
        opened_at: ~U[2026-12-29 17:12:00Z],
        requested_reviewers: ["option1", "option2"],
        review_focus_items: [],
        review_requested_at: ~U[2026-12-29 17:12:00Z],
        review_status: "some review_status",
        state: "some state",
        title: "some title",
        github_updated_at: ~U[2026-12-29 17:12:00Z]
      })
      |> BoundaryVisualizer.Review.create_pull_request()

    pull_request
  end

  @doc """
  Generate a boundary_snapshot.
  """
  def boundary_snapshot_fixture(attrs \\ %{}) do
    {:ok, boundary_snapshot} =
      attrs
      |> Enum.into(%{
        branch: "some branch",
        commit_sha: "some commit_sha",
        components: [],
        meta: %{},
        process_docs: [],
        references: %{},
        relationships: []
      })
      |> BoundaryVisualizer.Review.create_boundary_snapshot()

    boundary_snapshot
  end

  @doc """
  Generate a unique test_run run_id.
  """
  def unique_test_run_run_id, do: "some run_id#{System.unique_integer([:positive])}"

  @doc """
  Generate a test_run.
  """
  def test_run_fixture(attrs \\ %{}) do
    {:ok, test_run} =
      attrs
      |> Enum.into(%{
        branch: "some branch",
        commit_sha: "some commit_sha",
        environment: %{},
        executed_at: ~U[2026-12-29 17:12:00Z],
        results: [],
        run_id: unique_test_run_run_id(),
        summary: %{}
      })
      |> BoundaryVisualizer.Review.create_test_run()

    test_run
  end
end
