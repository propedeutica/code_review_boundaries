defmodule BoundaryVisualizer.Repo.Migrations.CreatePullRequests do
  use Ecto.Migration

  def change do
    create table(:pull_requests) do
      add :number, :integer
      add :title, :string
      add :state, :string
      add :draft, :boolean, default: false, null: false
      add :author, :string
      add :opened_at, :utc_datetime
      add :github_updated_at, :utc_datetime
      add :review_requested_at, :utc_datetime
      add :review_status, :string
      add :requested_reviewers, {:array, :string}
      add :assignees, {:array, :string}
      add :labels, {:array, :string}
      add :linked_issues, {:array, :map}
      add :open_bugs_count, :integer
      add :review_focus_items, {:array, :map}
      add :repository_id, references(:repositories, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:pull_requests, [:repository_id])
  end
end
