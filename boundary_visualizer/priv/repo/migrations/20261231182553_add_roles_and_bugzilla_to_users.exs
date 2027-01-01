defmodule BoundaryVisualizer.Repo.Migrations.AddRolesAndBugzillaToUsers do
  use Ecto.Migration

  def change do
    alter table(:users) do
      add :is_admin, :boolean, default: false, null: false
      add :bugzilla_api_key, :string
    end
  end
end
