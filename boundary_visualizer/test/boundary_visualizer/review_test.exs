defmodule BoundaryVisualizer.ReviewTest do
  use BoundaryVisualizer.DataCase

  alias BoundaryVisualizer.Review

  describe "repositories" do
    alias BoundaryVisualizer.Review.Repository

    import BoundaryVisualizer.ReviewFixtures

    @invalid_attrs %{
      name: nil,
      owner: nil,
      default_branch: nil,
      tracked_branches: nil,
      last_synced_at: nil
    }

    test "list_repositories/0 returns all repositories" do
      repository = repository_fixture()
      assert Review.list_repositories() == [repository]
    end

    test "get_repository!/1 returns the repository with given id" do
      repository = repository_fixture()
      assert Review.get_repository!(repository.id) == repository
    end

    test "create_repository/1 with valid data creates a repository" do
      valid_attrs = %{
        name: "some name",
        owner: "some owner",
        default_branch: "some default_branch",
        tracked_branches: ["option1", "option2"],
        last_synced_at: ~U[2026-12-29 17:11:00Z]
      }

      assert {:ok, %Repository{} = repository} = Review.create_repository(valid_attrs)
      assert repository.name == "some name"
      assert repository.owner == "some owner"
      assert repository.default_branch == "some default_branch"
      assert repository.tracked_branches == ["option1", "option2"]
      assert repository.last_synced_at == ~U[2026-12-29 17:11:00Z]
    end

    test "create_repository/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Review.create_repository(@invalid_attrs)
    end

    test "update_repository/2 with valid data updates the repository" do
      repository = repository_fixture()

      update_attrs = %{
        name: "some updated name",
        owner: "some updated owner",
        default_branch: "some updated default_branch",
        tracked_branches: ["option1"],
        last_synced_at: ~U[2026-12-30 17:11:00Z]
      }

      assert {:ok, %Repository{} = repository} =
               Review.update_repository(repository, update_attrs)

      assert repository.name == "some updated name"
      assert repository.owner == "some updated owner"
      assert repository.default_branch == "some updated default_branch"
      assert repository.tracked_branches == ["option1"]
      assert repository.last_synced_at == ~U[2026-12-30 17:11:00Z]
    end

    test "update_repository/2 with invalid data returns error changeset" do
      repository = repository_fixture()
      assert {:error, %Ecto.Changeset{}} = Review.update_repository(repository, @invalid_attrs)
      assert repository == Review.get_repository!(repository.id)
    end

    test "delete_repository/1 deletes the repository" do
      repository = repository_fixture()
      assert {:ok, %Repository{}} = Review.delete_repository(repository)
      assert_raise Ecto.NoResultsError, fn -> Review.get_repository!(repository.id) end
    end

    test "change_repository/1 returns a repository changeset" do
      repository = repository_fixture()
      assert %Ecto.Changeset{} = Review.change_repository(repository)
    end
  end

  describe "pull_requests" do
    alias BoundaryVisualizer.Review.PullRequest

    import BoundaryVisualizer.ReviewFixtures

    @invalid_attrs %{
      state: nil,
      title: nil,
      author: nil,
      number: nil,
      labels: nil,
      github_updated_at: nil,
      draft: nil,
      opened_at: nil,
      review_requested_at: nil,
      review_status: nil,
      requested_reviewers: nil,
      assignees: nil,
      linked_issues: nil,
      open_bugs_count: nil,
      review_focus_items: nil
    }

    test "list_pull_requests/0 returns all pull_requests" do
      pull_request = pull_request_fixture()
      assert Review.list_pull_requests() == [pull_request]
    end

    test "get_pull_request!/1 returns the pull_request with given id" do
      pull_request = pull_request_fixture()
      assert Review.get_pull_request!(pull_request.id) == pull_request
    end

    test "create_pull_request/1 with valid data creates a pull_request" do
      valid_attrs = %{
        state: "some state",
        title: "some title",
        author: "some author",
        number: 42,
        labels: ["option1", "option2"],
        github_updated_at: ~U[2026-12-29 17:12:00Z],
        draft: true,
        opened_at: ~U[2026-12-29 17:12:00Z],
        review_requested_at: ~U[2026-12-29 17:12:00Z],
        review_status: "some review_status",
        requested_reviewers: ["option1", "option2"],
        assignees: ["option1", "option2"],
        linked_issues: [],
        open_bugs_count: 42,
        review_focus_items: []
      }

      assert {:ok, %PullRequest{} = pull_request} = Review.create_pull_request(valid_attrs)
      assert pull_request.state == "some state"
      assert pull_request.title == "some title"
      assert pull_request.author == "some author"
      assert pull_request.number == 42
      assert pull_request.labels == ["option1", "option2"]
      assert pull_request.github_updated_at == ~U[2026-12-29 17:12:00Z]
      assert pull_request.draft == true
      assert pull_request.opened_at == ~U[2026-12-29 17:12:00Z]
      assert pull_request.review_requested_at == ~U[2026-12-29 17:12:00Z]
      assert pull_request.review_status == "some review_status"
      assert pull_request.requested_reviewers == ["option1", "option2"]
      assert pull_request.assignees == ["option1", "option2"]
      assert pull_request.linked_issues == []
      assert pull_request.open_bugs_count == 42
      assert pull_request.review_focus_items == []
    end

    test "create_pull_request/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Review.create_pull_request(@invalid_attrs)
    end

    test "update_pull_request/2 with valid data updates the pull_request" do
      pull_request = pull_request_fixture()

      update_attrs = %{
        state: "some updated state",
        title: "some updated title",
        author: "some updated author",
        number: 43,
        labels: ["option1"],
        github_updated_at: ~U[2026-12-30 17:12:00Z],
        draft: false,
        opened_at: ~U[2026-12-30 17:12:00Z],
        review_requested_at: ~U[2026-12-30 17:12:00Z],
        review_status: "some updated review_status",
        requested_reviewers: ["option1"],
        assignees: ["option1"],
        linked_issues: [],
        open_bugs_count: 43,
        review_focus_items: []
      }

      assert {:ok, %PullRequest{} = pull_request} =
               Review.update_pull_request(pull_request, update_attrs)

      assert pull_request.state == "some updated state"
      assert pull_request.title == "some updated title"
      assert pull_request.author == "some updated author"
      assert pull_request.number == 43
      assert pull_request.labels == ["option1"]
      assert pull_request.github_updated_at == ~U[2026-12-30 17:12:00Z]
      assert pull_request.draft == false
      assert pull_request.opened_at == ~U[2026-12-30 17:12:00Z]
      assert pull_request.review_requested_at == ~U[2026-12-30 17:12:00Z]
      assert pull_request.review_status == "some updated review_status"
      assert pull_request.requested_reviewers == ["option1"]
      assert pull_request.assignees == ["option1"]
      assert pull_request.linked_issues == []
      assert pull_request.open_bugs_count == 43
      assert pull_request.review_focus_items == []
    end

    test "update_pull_request/2 with invalid data returns error changeset" do
      pull_request = pull_request_fixture()

      assert {:error, %Ecto.Changeset{}} =
               Review.update_pull_request(pull_request, @invalid_attrs)

      assert pull_request == Review.get_pull_request!(pull_request.id)
    end

    test "delete_pull_request/1 deletes the pull_request" do
      pull_request = pull_request_fixture()
      assert {:ok, %PullRequest{}} = Review.delete_pull_request(pull_request)
      assert_raise Ecto.NoResultsError, fn -> Review.get_pull_request!(pull_request.id) end
    end

    test "change_pull_request/1 returns a pull_request changeset" do
      pull_request = pull_request_fixture()
      assert %Ecto.Changeset{} = Review.change_pull_request(pull_request)
    end
  end

  describe "boundary_snapshots" do
    alias BoundaryVisualizer.Review.BoundarySnapshot

    import BoundaryVisualizer.ReviewFixtures

    @invalid_attrs %{
      meta: nil,
      references: nil,
      branch: nil,
      components: nil,
      commit_sha: nil,
      relationships: nil,
      process_docs: nil
    }

    test "list_boundary_snapshots/0 returns all boundary_snapshots" do
      boundary_snapshot = boundary_snapshot_fixture()
      assert Review.list_boundary_snapshots() == [boundary_snapshot]
    end

    test "get_boundary_snapshot!/1 returns the boundary_snapshot with given id" do
      boundary_snapshot = boundary_snapshot_fixture()
      assert Review.get_boundary_snapshot!(boundary_snapshot.id) == boundary_snapshot
    end

    test "create_boundary_snapshot/1 with valid data creates a boundary_snapshot" do
      valid_attrs = %{
        meta: %{},
        references: %{},
        branch: "some branch",
        components: [],
        commit_sha: "some commit_sha",
        relationships: [],
        process_docs: []
      }

      assert {:ok, %BoundarySnapshot{} = boundary_snapshot} =
               Review.create_boundary_snapshot(valid_attrs)

      assert boundary_snapshot.meta == %{}
      assert boundary_snapshot.references == %{}
      assert boundary_snapshot.branch == "some branch"
      assert boundary_snapshot.components == []
      assert boundary_snapshot.commit_sha == "some commit_sha"
      assert boundary_snapshot.relationships == []
      assert boundary_snapshot.process_docs == []
    end

    test "create_boundary_snapshot/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Review.create_boundary_snapshot(@invalid_attrs)
    end

    test "update_boundary_snapshot/2 with valid data updates the boundary_snapshot" do
      boundary_snapshot = boundary_snapshot_fixture()

      update_attrs = %{
        meta: %{},
        references: %{},
        branch: "some updated branch",
        components: [],
        commit_sha: "some updated commit_sha",
        relationships: [],
        process_docs: []
      }

      assert {:ok, %BoundarySnapshot{} = boundary_snapshot} =
               Review.update_boundary_snapshot(boundary_snapshot, update_attrs)

      assert boundary_snapshot.meta == %{}
      assert boundary_snapshot.references == %{}
      assert boundary_snapshot.branch == "some updated branch"
      assert boundary_snapshot.components == []
      assert boundary_snapshot.commit_sha == "some updated commit_sha"
      assert boundary_snapshot.relationships == []
      assert boundary_snapshot.process_docs == []
    end

    test "update_boundary_snapshot/2 with invalid data returns error changeset" do
      boundary_snapshot = boundary_snapshot_fixture()

      assert {:error, %Ecto.Changeset{}} =
               Review.update_boundary_snapshot(boundary_snapshot, @invalid_attrs)

      assert boundary_snapshot == Review.get_boundary_snapshot!(boundary_snapshot.id)
    end

    test "delete_boundary_snapshot/1 deletes the boundary_snapshot" do
      boundary_snapshot = boundary_snapshot_fixture()
      assert {:ok, %BoundarySnapshot{}} = Review.delete_boundary_snapshot(boundary_snapshot)

      assert_raise Ecto.NoResultsError, fn ->
        Review.get_boundary_snapshot!(boundary_snapshot.id)
      end
    end

    test "change_boundary_snapshot/1 returns a boundary_snapshot changeset" do
      boundary_snapshot = boundary_snapshot_fixture()
      assert %Ecto.Changeset{} = Review.change_boundary_snapshot(boundary_snapshot)
    end
  end

  describe "test_runs" do
    alias BoundaryVisualizer.Review.TestRun

    import BoundaryVisualizer.ReviewFixtures

    @invalid_attrs %{
      branch: nil,
      summary: nil,
      run_id: nil,
      commit_sha: nil,
      executed_at: nil,
      environment: nil,
      results: nil
    }

    test "list_test_runs/0 returns all test_runs" do
      test_run = test_run_fixture()
      assert Review.list_test_runs() == [test_run]
    end

    test "get_test_run!/1 returns the test_run with given id" do
      test_run = test_run_fixture()
      assert Review.get_test_run!(test_run.id) == test_run
    end

    test "create_test_run/1 with valid data creates a test_run" do
      valid_attrs = %{
        branch: "some branch",
        summary: %{},
        run_id: "some run_id",
        commit_sha: "some commit_sha",
        executed_at: ~U[2026-12-29 17:12:00Z],
        environment: %{},
        results: []
      }

      assert {:ok, %TestRun{} = test_run} = Review.create_test_run(valid_attrs)
      assert test_run.branch == "some branch"
      assert test_run.summary == %{}
      assert test_run.run_id == "some run_id"
      assert test_run.commit_sha == "some commit_sha"
      assert test_run.executed_at == ~U[2026-12-29 17:12:00Z]
      assert test_run.environment == %{}
      assert test_run.results == []
    end

    test "create_test_run/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Review.create_test_run(@invalid_attrs)
    end

    test "update_test_run/2 with valid data updates the test_run" do
      test_run = test_run_fixture()

      update_attrs = %{
        branch: "some updated branch",
        summary: %{},
        run_id: "some updated run_id",
        commit_sha: "some updated commit_sha",
        executed_at: ~U[2026-12-30 17:12:00Z],
        environment: %{},
        results: []
      }

      assert {:ok, %TestRun{} = test_run} = Review.update_test_run(test_run, update_attrs)
      assert test_run.branch == "some updated branch"
      assert test_run.summary == %{}
      assert test_run.run_id == "some updated run_id"
      assert test_run.commit_sha == "some updated commit_sha"
      assert test_run.executed_at == ~U[2026-12-30 17:12:00Z]
      assert test_run.environment == %{}
      assert test_run.results == []
    end

    test "update_test_run/2 with invalid data returns error changeset" do
      test_run = test_run_fixture()
      assert {:error, %Ecto.Changeset{}} = Review.update_test_run(test_run, @invalid_attrs)
      assert test_run == Review.get_test_run!(test_run.id)
    end

    test "delete_test_run/1 deletes the test_run" do
      test_run = test_run_fixture()
      assert {:ok, %TestRun{}} = Review.delete_test_run(test_run)
      assert_raise Ecto.NoResultsError, fn -> Review.get_test_run!(test_run.id) end
    end

    test "change_test_run/1 returns a test_run changeset" do
      test_run = test_run_fixture()
      assert %Ecto.Changeset{} = Review.change_test_run(test_run)
    end
  end
end
