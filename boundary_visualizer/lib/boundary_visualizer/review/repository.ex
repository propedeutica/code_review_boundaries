defmodule BoundaryVisualizer.Review.Repository do
  use Ecto.Schema
  import Ecto.Changeset

  schema "repositories" do
    field :owner, :string
    field :name, :string
    field :default_branch, :string
    field :tracked_branches, {:array, :string}
    field :last_synced_at, :utc_datetime

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(repository, attrs) do
    repository
    |> cast(attrs, [:owner, :name, :default_branch, :tracked_branches, :last_synced_at])
    |> validate_required([:owner, :name, :default_branch, :tracked_branches, :last_synced_at])
    |> unique_constraint([:owner, :name])
  end
end
