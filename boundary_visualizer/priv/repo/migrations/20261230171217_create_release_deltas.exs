defmodule BoundaryVisualizer.Repo.Migrations.CreateReleaseDeltas do
  use Ecto.Migration

  def change do
    create table(:release_deltas) do
      add :from_tag, :string
      add :to_tag, :string
      add :packages, {:array, :map}
      add :cves_applicable, {:array, :map}
      add :cves_fixed, {:array, :map}
      add :cves_open, {:array, :map}
      add :label_summary, {:array, :map}
      add :compare_url, :string
      add :rpm_changeset, :text
      add :synced_at, :utc_datetime
      add :repository_id, references(:repositories, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:release_deltas, [:repository_id])
  end
end
