defmodule BoundaryVisualizer.Release do
  @moduledoc """
  The Release context.
  """

  import Ecto.Query, warn: false
  alias BoundaryVisualizer.Repo

  alias BoundaryVisualizer.Release.CveEntry

  @doc """
  Returns the list of cve_entries.

  ## Examples

      iex> list_cve_entries()
      [%CveEntry{}, ...]

  """
  def list_cve_entries do
    Repo.all(CveEntry)
  end

  @doc """
  Gets a single cve_entry.

  Raises `Ecto.NoResultsError` if the Cve entry does not exist.

  ## Examples

      iex> get_cve_entry!(123)
      %CveEntry{}

      iex> get_cve_entry!(456)
      ** (Ecto.NoResultsError)

  """
  def get_cve_entry!(id), do: Repo.get!(CveEntry, id)

  @doc """
  Creates a cve_entry.

  ## Examples

      iex> create_cve_entry(%{field: value})
      {:ok, %CveEntry{}}

      iex> create_cve_entry(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_cve_entry(attrs) do
    %CveEntry{}
    |> CveEntry.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a cve_entry.

  ## Examples

      iex> update_cve_entry(cve_entry, %{field: new_value})
      {:ok, %CveEntry{}}

      iex> update_cve_entry(cve_entry, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_cve_entry(%CveEntry{} = cve_entry, attrs) do
    cve_entry
    |> CveEntry.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a cve_entry.

  ## Examples

      iex> delete_cve_entry(cve_entry)
      {:ok, %CveEntry{}}

      iex> delete_cve_entry(cve_entry)
      {:error, %Ecto.Changeset{}}

  """
  def delete_cve_entry(%CveEntry{} = cve_entry) do
    Repo.delete(cve_entry)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking cve_entry changes.

  ## Examples

      iex> change_cve_entry(cve_entry)
      %Ecto.Changeset{data: %CveEntry{}}

  """
  def change_cve_entry(%CveEntry{} = cve_entry, attrs \\ %{}) do
    CveEntry.changeset(cve_entry, attrs)
  end

  alias BoundaryVisualizer.Release.ReleaseDelta

  @doc """
  Returns the list of release_deltas.

  ## Examples

      iex> list_release_deltas()
      [%ReleaseDelta{}, ...]

  """
  def list_release_deltas do
    Repo.all(ReleaseDelta)
  end

  @doc """
  Gets a single release_delta.

  Raises `Ecto.NoResultsError` if the Release delta does not exist.

  ## Examples

      iex> get_release_delta!(123)
      %ReleaseDelta{}

      iex> get_release_delta!(456)
      ** (Ecto.NoResultsError)

  """
  def get_release_delta!(id), do: Repo.get!(ReleaseDelta, id)

  @doc """
  Creates a release_delta.

  ## Examples

      iex> create_release_delta(%{field: value})
      {:ok, %ReleaseDelta{}}

      iex> create_release_delta(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_release_delta(attrs) do
    %ReleaseDelta{}
    |> ReleaseDelta.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a release_delta.

  ## Examples

      iex> update_release_delta(release_delta, %{field: new_value})
      {:ok, %ReleaseDelta{}}

      iex> update_release_delta(release_delta, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_release_delta(%ReleaseDelta{} = release_delta, attrs) do
    release_delta
    |> ReleaseDelta.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a release_delta.

  ## Examples

      iex> delete_release_delta(release_delta)
      {:ok, %ReleaseDelta{}}

      iex> delete_release_delta(release_delta)
      {:error, %Ecto.Changeset{}}

  """
  def delete_release_delta(%ReleaseDelta{} = release_delta) do
    Repo.delete(release_delta)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking release_delta changes.

  ## Examples

      iex> change_release_delta(release_delta)
      %Ecto.Changeset{data: %ReleaseDelta{}}

  """
  def change_release_delta(%ReleaseDelta{} = release_delta, attrs \\ %{}) do
    ReleaseDelta.changeset(release_delta, attrs)
  end
end
