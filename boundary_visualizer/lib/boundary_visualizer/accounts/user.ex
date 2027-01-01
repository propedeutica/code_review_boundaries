defmodule BoundaryVisualizer.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  schema "users" do
    field :github_id, :string
    field :login, :string
    field :name, :string
    field :avatar_url, :string
    field :email, :string
    field :is_admin, :boolean, default: false
    field :bugzilla_api_key, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(user, attrs) do
    user
    |> cast(attrs, [:github_id, :login, :name, :avatar_url, :email, :is_admin, :bugzilla_api_key])
    |> validate_required([:github_id, :login, :name, :avatar_url, :email])
    |> unique_constraint(:github_id)
  end
end
