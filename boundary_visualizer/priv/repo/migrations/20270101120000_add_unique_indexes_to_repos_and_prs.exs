defmodule BoundaryVisualizer.Repo.Migrations.AddUniqueIndexesToReposAndPrs do
  use Ecto.Migration

  def change do
    create unique_index(:repositories, [:owner, :name])
    create unique_index(:pull_requests, [:repository_id, :number])
  end
end
