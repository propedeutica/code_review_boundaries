defmodule BoundaryVisualizer.Review.TestRun do
  use Ecto.Schema
  import Ecto.Changeset

  schema "test_runs" do
    field :run_id, :string
    field :commit_sha, :string
    field :branch, :string
    field :executed_at, :utc_datetime
    field :environment, :map
    field :summary, :map
    field :results, {:array, :map}
    field :repository_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(test_run, attrs) do
    test_run
    |> cast(attrs, [
      :run_id,
      :commit_sha,
      :branch,
      :executed_at,
      :environment,
      :summary,
      :results,
      :repository_id
    ])
    |> validate_required([:run_id, :commit_sha, :branch, :executed_at, :results])
    |> unique_constraint(:run_id)
    |> foreign_key_constraint(:repository_id)
  end
end
