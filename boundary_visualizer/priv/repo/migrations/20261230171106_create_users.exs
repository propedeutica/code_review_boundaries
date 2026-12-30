defmodule BoundaryVisualizer.Repo.Migrations.CreateUsers do
  use Ecto.Migration

  def change do
    create table(:users) do
      add :github_id, :string
      add :login, :string
      add :name, :string
      add :avatar_url, :string
      add :email, :string

      timestamps(type: :utc_datetime)
    end

    create unique_index(:users, [:github_id])
  end
end
