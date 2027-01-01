defmodule BoundaryVisualizer.Accounts do
  @moduledoc """
  The Accounts context.
  """

  import Ecto.Query, warn: false
  alias BoundaryVisualizer.Repo

  alias BoundaryVisualizer.Accounts.User

  @doc """
  Returns the list of users.

  ## Examples

      iex> list_users()
      [%User{}, ...]

  """
  def list_users do
    Repo.all(User)
  end

  @doc """
  Returns the total number of users.
  """
  def count_users do
    Repo.aggregate(User, :count, :id)
  end

  @doc """
  Returns the total number of admins.
  """
  def count_admins do
    import Ecto.Query
    Repo.aggregate(from(u in User, where: u.is_admin == true), :count, :id)
  end

  @doc """
  Updates a user's admin role, ensuring the last admin cannot be demoted.
  """
  def update_user_role(%User{} = user, is_admin) when is_boolean(is_admin) do
    if user.is_admin and not is_admin and count_admins() <= 1 do
      {:error, :last_admin}
    else
      user
      |> User.changeset(%{is_admin: is_admin})
      |> Repo.update()
    end
  end

  @doc """
  Gets a single user.

  Raises `Ecto.NoResultsError` if the User does not exist.

  ## Examples

      iex> get_user!(123)
      %User{}

      iex> get_user!(456)
      ** (Ecto.NoResultsError)

  """
  def get_user!(id), do: Repo.get!(User, id)

  @doc """
  Gets a single user. Returns nil if not found.
  """
  def get_user(id), do: Repo.get(User, id)

  @doc """
  Creates a user.

  ## Examples

      iex> create_user(%{field: value})
      {:ok, %User{}}

      iex> create_user(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_user(attrs) do
    %User{}
    |> User.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a user.

  ## Examples

      iex> update_user(user, %{field: new_value})
      {:ok, %User{}}

      iex> update_user(user, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_user(%User{} = user, attrs) do
    user
    |> User.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a user.

  ## Examples

      iex> delete_user(user)
      {:ok, %User{}}

      iex> delete_user(user)
      {:error, %Ecto.Changeset{}}

  """
  def delete_user(%User{} = user) do
    Repo.delete(user)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking user changes.

  ## Examples

      iex> change_user(user)
      %Ecto.Changeset{data: %User{}}

  """
  def change_user(%User{} = user, attrs \\ %{}) do
    User.changeset(user, attrs)
  end

  @doc """
  Gets a single user by github_id.
  """
  def get_user_by_github_id(github_id) do
    Repo.get_by(User, github_id: github_id)
  end
end
