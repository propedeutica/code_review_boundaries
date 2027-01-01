defmodule BoundaryVisualizer.Release.ReleaseDelta do
  use Ecto.Schema
  import Ecto.Changeset

  schema "release_deltas" do
    field :from_tag, :string
    field :to_tag, :string
    field :packages, {:array, :map}
    field :cves_applicable, {:array, :map}
    field :cves_fixed, {:array, :map}
    field :cves_open, {:array, :map}
    field :label_summary, {:array, :map}
    field :compare_url, :string
    field :rpm_changeset, :string
    field :synced_at, :utc_datetime
    field :repository_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(release_delta, attrs) do
    release_delta
    |> cast(attrs, [
      :from_tag,
      :to_tag,
      :packages,
      :cves_applicable,
      :cves_fixed,
      :cves_open,
      :label_summary,
      :compare_url,
      :rpm_changeset,
      :synced_at,
      :repository_id
    ])
    |> validate_required([
      :from_tag,
      :to_tag,
      :packages,
      :cves_applicable,
      :cves_fixed,
      :cves_open,
      :label_summary,
      :compare_url,
      :rpm_changeset,
      :synced_at
    ])
    |> foreign_key_constraint(:repository_id)
  end
end
