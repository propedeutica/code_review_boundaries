defmodule BoundaryVisualizer.Review.BoundarySnapshot do
  use Ecto.Schema
  import Ecto.Changeset

  schema "boundary_snapshots" do
    field :branch, :string
    field :commit_sha, :string
    field :meta, :map
    field :references, :map
    field :components, {:array, :map}
    field :relationships, {:array, :map}
    field :process_docs, {:array, :map}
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
      :process_docs
    ])
    |> validate_required([:branch, :commit_sha, :components, :relationships, :process_docs])
  end
end
