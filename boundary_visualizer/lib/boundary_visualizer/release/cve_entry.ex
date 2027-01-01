defmodule BoundaryVisualizer.Release.CveEntry do
  use Ecto.Schema
  import Ecto.Changeset

  schema "cve_entries" do
    field :cve_id, :string
    field :bugzilla_id, :integer
    field :summary, :string
    field :severity, :string
    field :bugzilla_status, :string
    field :resolution, :string
    field :is_open, :boolean, default: false
    field :bugzilla_last_change_time, :utc_datetime
    field :affected_packages, {:array, :map}
    field :branch_status, :map
    field :linked_components, {:array, :string}
    field :verified_tests, :map
    field :bugzilla_cached_status, :map
    field :visibility, :string, default: "public"
    field :repository_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(cve_entry, attrs) do
    cve_entry
    |> cast(attrs, [
      :cve_id,
      :bugzilla_id,
      :summary,
      :severity,
      :bugzilla_status,
      :resolution,
      :is_open,
      :bugzilla_last_change_time,
      :affected_packages,
      :branch_status,
      :linked_components,
      :verified_tests,
      :bugzilla_cached_status,
      :visibility,
      :repository_id
    ])
    |> validate_required([
      :cve_id,
      :bugzilla_id,
      :summary,
      :severity,
      :bugzilla_status,
      :is_open,
      :bugzilla_last_change_time,
      :affected_packages,
      :linked_components
    ])
    |> validate_inclusion(:visibility, ["public", "restricted"])
    |> foreign_key_constraint(:repository_id)
  end
end
