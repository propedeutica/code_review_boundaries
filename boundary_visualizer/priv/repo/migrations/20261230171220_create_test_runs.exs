defmodule BoundaryVisualizer.Repo.Migrations.CreateTestRuns do
  use Ecto.Migration

  def change do
    create table(:test_runs) do
      add :run_id, :string
      add :commit_sha, :string
      add :branch, :string
      add :executed_at, :utc_datetime
      add :environment, :map
      add :summary, :map
      add :results, {:array, :map}
      add :repository_id, references(:repositories, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create unique_index(:test_runs, [:run_id])
    create index(:test_runs, [:repository_id])
  end
end
