defmodule BoundaryVisualizer.Review do
  @moduledoc """
  The Review context.
  """

  import Ecto.Query, warn: false
  alias BoundaryVisualizer.Repo

  alias BoundaryVisualizer.Review.Repository

  @doc """
  Returns the list of repositories.

  ## Examples

      iex> list_repositories()
      [%Repository{}, ...]

  """
  def list_repositories do
    Repo.all(Repository)
  end

  @doc """
  Gets a single repository.

  Raises `Ecto.NoResultsError` if the Repository does not exist.

  ## Examples

      iex> get_repository!(123)
      %Repository{}

      iex> get_repository!(456)
      ** (Ecto.NoResultsError)

  """
  def get_repository!(id), do: Repo.get!(Repository, id)

  @doc """
  Creates a repository.

  ## Examples

      iex> create_repository(%{field: value})
      {:ok, %Repository{}}

      iex> create_repository(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_repository(attrs) do
    %Repository{}
    |> Repository.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a repository.

  ## Examples

      iex> update_repository(repository, %{field: new_value})
      {:ok, %Repository{}}

      iex> update_repository(repository, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_repository(%Repository{} = repository, attrs) do
    repository
    |> Repository.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a repository.

  ## Examples

      iex> delete_repository(repository)
      {:ok, %Repository{}}

      iex> delete_repository(repository)
      {:error, %Ecto.Changeset{}}

  """
  def delete_repository(%Repository{} = repository) do
    Repo.delete(repository)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking repository changes.

  ## Examples

      iex> change_repository(repository)
      %Ecto.Changeset{data: %Repository{}}

  """
  def change_repository(%Repository{} = repository, attrs \\ %{}) do
    Repository.changeset(repository, attrs)
  end

  alias BoundaryVisualizer.Review.PullRequest

  @doc """
  Returns the list of pull_requests.

  ## Examples

      iex> list_pull_requests()
      [%PullRequest{}, ...]

  """
  def list_pull_requests do
    Repo.all(PullRequest)
  end

  @doc """
  Gets a single pull_request.

  Raises `Ecto.NoResultsError` if the Pull request does not exist.

  ## Examples

      iex> get_pull_request!(123)
      %PullRequest{}

      iex> get_pull_request!(456)
      ** (Ecto.NoResultsError)

  """
  def get_pull_request!(id), do: Repo.get!(PullRequest, id)

  @doc """
  Creates a pull_request.

  ## Examples

      iex> create_pull_request(%{field: value})
      {:ok, %PullRequest{}}

      iex> create_pull_request(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_pull_request(attrs) do
    %PullRequest{}
    |> PullRequest.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a pull_request.

  ## Examples

      iex> update_pull_request(pull_request, %{field: new_value})
      {:ok, %PullRequest{}}

      iex> update_pull_request(pull_request, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_pull_request(%PullRequest{} = pull_request, attrs) do
    pull_request
    |> PullRequest.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a pull_request.

  ## Examples

      iex> delete_pull_request(pull_request)
      {:ok, %PullRequest{}}

      iex> delete_pull_request(pull_request)
      {:error, %Ecto.Changeset{}}

  """
  def delete_pull_request(%PullRequest{} = pull_request) do
    Repo.delete(pull_request)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking pull_request changes.

  ## Examples

      iex> change_pull_request(pull_request)
      %Ecto.Changeset{data: %PullRequest{}}

  """
  def change_pull_request(%PullRequest{} = pull_request, attrs \\ %{}) do
    PullRequest.changeset(pull_request, attrs)
  end

  alias BoundaryVisualizer.Review.BoundarySnapshot

  @doc """
  Returns the list of boundary_snapshots.

  ## Examples

      iex> list_boundary_snapshots()
      [%BoundarySnapshot{}, ...]

  """
  def list_boundary_snapshots do
    Repo.all(BoundarySnapshot)
  end

  @doc """
  Gets a single boundary_snapshot.

  Raises `Ecto.NoResultsError` if the Boundary snapshot does not exist.

  ## Examples

      iex> get_boundary_snapshot!(123)
      %BoundarySnapshot{}

      iex> get_boundary_snapshot!(456)
      ** (Ecto.NoResultsError)

  """
  def get_boundary_snapshot!(id), do: Repo.get!(BoundarySnapshot, id)

  @doc """
  Creates a boundary_snapshot.

  ## Examples

      iex> create_boundary_snapshot(%{field: value})
      {:ok, %BoundarySnapshot{}}

      iex> create_boundary_snapshot(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_boundary_snapshot(attrs) do
    %BoundarySnapshot{}
    |> BoundarySnapshot.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a boundary_snapshot.

  ## Examples

      iex> update_boundary_snapshot(boundary_snapshot, %{field: new_value})
      {:ok, %BoundarySnapshot{}}

      iex> update_boundary_snapshot(boundary_snapshot, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_boundary_snapshot(%BoundarySnapshot{} = boundary_snapshot, attrs) do
    boundary_snapshot
    |> BoundarySnapshot.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a boundary_snapshot.

  ## Examples

      iex> delete_boundary_snapshot(boundary_snapshot)
      {:ok, %BoundarySnapshot{}}

      iex> delete_boundary_snapshot(boundary_snapshot)
      {:error, %Ecto.Changeset{}}

  """
  def delete_boundary_snapshot(%BoundarySnapshot{} = boundary_snapshot) do
    Repo.delete(boundary_snapshot)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking boundary_snapshot changes.

  ## Examples

      iex> change_boundary_snapshot(boundary_snapshot)
      %Ecto.Changeset{data: %BoundarySnapshot{}}

  """
  def change_boundary_snapshot(%BoundarySnapshot{} = boundary_snapshot, attrs \\ %{}) do
    BoundarySnapshot.changeset(boundary_snapshot, attrs)
  end

  alias BoundaryVisualizer.Review.TestRun

  @doc """
  Returns the list of test_runs.

  ## Examples

      iex> list_test_runs()
      [%TestRun{}, ...]

  """
  def list_test_runs do
    Repo.all(TestRun)
  end

  @doc """
  Gets a single test_run.

  Raises `Ecto.NoResultsError` if the Test run does not exist.

  ## Examples

      iex> get_test_run!(123)
      %TestRun{}

      iex> get_test_run!(456)
      ** (Ecto.NoResultsError)

  """
  def get_test_run!(id), do: Repo.get!(TestRun, id)

  @doc """
  Creates a test_run.

  ## Examples

      iex> create_test_run(%{field: value})
      {:ok, %TestRun{}}

      iex> create_test_run(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_test_run(attrs) do
    %TestRun{}
    |> TestRun.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a test_run.

  ## Examples

      iex> update_test_run(test_run, %{field: new_value})
      {:ok, %TestRun{}}

      iex> update_test_run(test_run, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_test_run(%TestRun{} = test_run, attrs) do
    test_run
    |> TestRun.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a test_run.

  ## Examples

      iex> delete_test_run(test_run)
      {:ok, %TestRun{}}

      iex> delete_test_run(test_run)
      {:error, %Ecto.Changeset{}}

  """
  def delete_test_run(%TestRun{} = test_run) do
    Repo.delete(test_run)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking test_run changes.

  ## Examples

      iex> change_test_run(test_run)
      %Ecto.Changeset{data: %TestRun{}}

  """
  def change_test_run(%TestRun{} = test_run, attrs \\ %{}) do
    TestRun.changeset(test_run, attrs)
  end

  @doc """
  Upserts a repository by owner and name.
  """
  def upsert_repository(attrs) do
    %Repository{}
    |> Repository.changeset(attrs)
    |> Repo.insert(
      on_conflict: :replace_all,
      conflict_target: [:owner, :name]
    )
  end

  @doc """
  Gets a repository by owner and name.
  """
  def get_repository_by_name(owner, name) do
    Repo.get_by(Repository, owner: owner, name: name)
  end

  @doc """
  Upserts a pull request.
  """
  def upsert_pull_request(attrs) do
    %PullRequest{}
    |> PullRequest.changeset(attrs)
    |> Repo.insert(
      on_conflict: :replace_all,
      conflict_target: [:repository_id, :number]
    )
  end

  @doc """
  Gets a pull request by repository ID and PR number.
  """
  def get_pull_request_by_number(repository_id, number) when is_binary(number) do
    case Integer.parse(number) do
      {num, ""} -> get_pull_request_by_number(repository_id, num)
      _ -> nil
    end
  end

  def get_pull_request_by_number(repository_id, number) when is_integer(number) do
    Repo.get_by(PullRequest, repository_id: repository_id, number: number)
  end

  @doc """
  Gets the latest boundary snapshot for a repository or pull request.
  """
  def get_latest_snapshot(repository_id, pull_request_id \\ nil) do
    query =
      from(s in BoundarySnapshot,
        where: s.repository_id == ^repository_id,
        order_by: [desc: s.inserted_at],
        limit: 1
      )

    query =
      if pull_request_id do
        from(s in query, where: s.pull_request_id == ^pull_request_id)
      else
        query
      end

    Repo.one(query)
  end
end
