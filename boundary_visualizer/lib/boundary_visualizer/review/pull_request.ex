defmodule BoundaryVisualizer.Review.PullRequest do
  use Ecto.Schema
  import Ecto.Changeset

  schema "pull_requests" do
    field :number, :integer
    field :title, :string
    field :state, :string
    field :draft, :boolean, default: false
    field :author, :string
    field :opened_at, :utc_datetime
    field :github_updated_at, :utc_datetime
    field :review_requested_at, :utc_datetime
    field :review_status, :string
    field :requested_reviewers, {:array, :string}
    field :assignees, {:array, :string}
    field :labels, {:array, :string}
    field :linked_issues, {:array, :map}
    field :open_bugs_count, :integer
    field :review_focus_items, {:array, :map}
    field :repository_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(pull_request, attrs) do
    pull_request
    |> cast(attrs, [
      :number,
      :title,
      :state,
      :draft,
      :author,
      :opened_at,
      :github_updated_at,
      :review_requested_at,
      :review_status,
      :requested_reviewers,
      :assignees,
      :labels,
      :linked_issues,
      :open_bugs_count,
      :review_focus_items
    ])
    |> validate_required([
      :number,
      :title,
      :state,
      :draft,
      :author,
      :opened_at,
      :github_updated_at,
      :review_requested_at,
      :review_status,
      :requested_reviewers,
      :assignees,
      :labels,
      :linked_issues,
      :open_bugs_count,
      :review_focus_items
    ])
  end
end
