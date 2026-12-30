defmodule BoundaryVisualizer.Repo.Migrations.CreateBoundarySnapshots do
  use Ecto.Migration

  def change do
    create table(:boundary_snapshots) do
      add :branch, :string
      add :commit_sha, :string
      add :meta, :map
      add :references, :map
      add :components, {:array, :map}
      add :relationships, {:array, :map}
      add :process_docs, {:array, :map}
      add :repository_id, references(:repositories, on_delete: :delete_all)
      add :pull_request_id, references(:pull_requests, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:boundary_snapshots, [:repository_id])
    create index(:boundary_snapshots, [:pull_request_id])
  end
end
