defmodule BoundaryVisualizer.Repo.Migrations.CreateRepositories do
  use Ecto.Migration

  def change do
    create table(:repositories) do
      add :owner, :string
      add :name, :string
      add :default_branch, :string
      add :tracked_branches, {:array, :string}
      add :last_synced_at, :utc_datetime

      timestamps(type: :utc_datetime)
    end
  end
end
