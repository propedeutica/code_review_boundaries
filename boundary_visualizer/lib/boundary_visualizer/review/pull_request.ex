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
    field :requested_reviewers, {:array, :string}, default: []
    field :assignees, {:array, :string}, default: []
    field :labels, {:array, :string}, default: []
    field :linked_issues, {:array, :map}, default: []
    field :open_bugs_count, :integer, default: 0
    field :review_focus_items, {:array, :map}, default: []
    field :repository_id, :id

    field :waiting_for_review_duration, :integer, virtual: true
    field :waiting_for_review_formatted, :string, virtual: true
    field :review_urgency, :string, virtual: true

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
      :review_focus_items,
      :repository_id
    ])
    |> validate_required([
      :number,
      :title,
      :state,
      :author,
      :opened_at,
      :github_updated_at
    ])
    |> foreign_key_constraint(:repository_id)
    |> unique_constraint([:repository_id, :number])
  end
end
