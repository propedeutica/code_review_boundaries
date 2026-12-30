defmodule BoundaryVisualizer.ReleaseFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `BoundaryVisualizer.Release` context.
  """

  @doc """
  Generate a cve_entry.
  """
  def cve_entry_fixture(attrs \\ %{}) do
    {:ok, cve_entry} =
      attrs
      |> Enum.into(%{
        affected_packages: [],
        branch_status: %{},
        bugzilla_cached_status: %{},
        bugzilla_id: 42,
        bugzilla_last_change_time: ~U[2026-12-29 17:11:00Z],
        bugzilla_status: "some bugzilla_status",
        cve_id: "some cve_id",
        is_open: true,
        linked_components: ["option1", "option2"],
        resolution: "some resolution",
        severity: "some severity",
        summary: "some summary",
        verified_tests: %{}
      })
      |> BoundaryVisualizer.Release.create_cve_entry()

    cve_entry
  end

  @doc """
  Generate a release_delta.
  """
  def release_delta_fixture(attrs \\ %{}) do
    {:ok, release_delta} =
      attrs
      |> Enum.into(%{
        compare_url: "some compare_url",
        cves_applicable: [],
        cves_fixed: [],
        cves_open: [],
        from_tag: "some from_tag",
        label_summary: [],
        packages: [],
        rpm_changeset: "some rpm_changeset",
        synced_at: ~U[2026-12-29 17:12:00Z],
        to_tag: "some to_tag"
      })
      |> BoundaryVisualizer.Release.create_release_delta()

    release_delta
  end
end
