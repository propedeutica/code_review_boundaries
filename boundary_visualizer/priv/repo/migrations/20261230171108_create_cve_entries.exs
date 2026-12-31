defmodule BoundaryVisualizer.Repo.Migrations.CreateCveEntries do
  use Ecto.Migration

  def change do
    create table(:cve_entries) do
      add :cve_id, :string
      add :bugzilla_id, :integer
      add :summary, :string
      add :severity, :string
      add :bugzilla_status, :string
      add :resolution, :string
      add :is_open, :boolean, default: false, null: false
      add :bugzilla_last_change_time, :utc_datetime
      add :affected_packages, {:array, :map}
      add :branch_status, :map
      add :linked_components, {:array, :string}
      add :verified_tests, :map
      add :bugzilla_cached_status, :map
      add :visibility, :string, default: "public", null: false
      add :repository_id, references(:repositories, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:cve_entries, [:repository_id])
  end
end
