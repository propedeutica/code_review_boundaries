defmodule BoundaryVisualizer.Review.BoundarySnapshot do
  use Ecto.Schema
  import Ecto.Changeset

  schema "boundary_snapshots" do
    field :branch, :string
    field :commit_sha, :string
    field :meta, :map, default: %{}
    field :references, :map, default: %{}
    field :components, {:array, :map}, default: []
    field :relationships, {:array, :map}, default: []
    field :process_docs, {:array, :map}, default: []
    field :repository_id, :id
    field :pull_request_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(boundary_snapshot, attrs) do
    boundary_snapshot
    |> cast(attrs, [
      :branch,
      :commit_sha,
      :meta,
      :references,
      :components,
      :relationships,
      :process_docs,
      :repository_id,
      :pull_request_id
    ])
    |> validate_required([:branch, :commit_sha, :components, :relationships])
    |> foreign_key_constraint(:repository_id)
    |> foreign_key_constraint(:pull_request_id)
  end
end
