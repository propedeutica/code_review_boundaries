defmodule BoundaryVisualizer.ReleaseTest do
  use BoundaryVisualizer.DataCase

  alias BoundaryVisualizer.Release

  describe "cve_entries" do
    alias BoundaryVisualizer.Release.CveEntry

    import BoundaryVisualizer.ReleaseFixtures

    @invalid_attrs %{
      severity: nil,
      is_open: nil,
      summary: nil,
      cve_id: nil,
      bugzilla_id: nil,
      bugzilla_status: nil,
      resolution: nil,
      bugzilla_last_change_time: nil,
      affected_packages: nil,
      branch_status: nil,
      linked_components: nil,
      verified_tests: nil,
      bugzilla_cached_status: nil
    }

    test "list_cve_entries/0 returns all cve_entries" do
      cve_entry = cve_entry_fixture()
      assert Release.list_cve_entries() == [cve_entry]
    end

    test "get_cve_entry!/1 returns the cve_entry with given id" do
      cve_entry = cve_entry_fixture()
      assert Release.get_cve_entry!(cve_entry.id) == cve_entry
    end

    test "create_cve_entry/1 with valid data creates a cve_entry" do
      valid_attrs = %{
        severity: "some severity",
        is_open: true,
        summary: "some summary",
        cve_id: "some cve_id",
        bugzilla_id: 42,
        bugzilla_status: "some bugzilla_status",
        resolution: "some resolution",
        bugzilla_last_change_time: ~U[2026-12-29 17:11:00Z],
        affected_packages: [],
        branch_status: %{},
        linked_components: ["option1", "option2"],
        verified_tests: %{},
        bugzilla_cached_status: %{}
      }

      assert {:ok, %CveEntry{} = cve_entry} = Release.create_cve_entry(valid_attrs)
      assert cve_entry.severity == "some severity"
      assert cve_entry.is_open == true
      assert cve_entry.summary == "some summary"
      assert cve_entry.cve_id == "some cve_id"
      assert cve_entry.bugzilla_id == 42
      assert cve_entry.bugzilla_status == "some bugzilla_status"
      assert cve_entry.resolution == "some resolution"
      assert cve_entry.bugzilla_last_change_time == ~U[2026-12-29 17:11:00Z]
      assert cve_entry.affected_packages == []
      assert cve_entry.branch_status == %{}
      assert cve_entry.linked_components == ["option1", "option2"]
      assert cve_entry.verified_tests == %{}
      assert cve_entry.bugzilla_cached_status == %{}
    end

    test "create_cve_entry/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Release.create_cve_entry(@invalid_attrs)
    end

    test "update_cve_entry/2 with valid data updates the cve_entry" do
      cve_entry = cve_entry_fixture()

      update_attrs = %{
        severity: "some updated severity",
        is_open: false,
        summary: "some updated summary",
        cve_id: "some updated cve_id",
        bugzilla_id: 43,
        bugzilla_status: "some updated bugzilla_status",
        resolution: "some updated resolution",
        bugzilla_last_change_time: ~U[2026-12-30 17:11:00Z],
        affected_packages: [],
        branch_status: %{},
        linked_components: ["option1"],
        verified_tests: %{},
        bugzilla_cached_status: %{}
      }

      assert {:ok, %CveEntry{} = cve_entry} = Release.update_cve_entry(cve_entry, update_attrs)
      assert cve_entry.severity == "some updated severity"
      assert cve_entry.is_open == false
      assert cve_entry.summary == "some updated summary"
      assert cve_entry.cve_id == "some updated cve_id"
      assert cve_entry.bugzilla_id == 43
      assert cve_entry.bugzilla_status == "some updated bugzilla_status"
      assert cve_entry.resolution == "some updated resolution"
      assert cve_entry.bugzilla_last_change_time == ~U[2026-12-30 17:11:00Z]
      assert cve_entry.affected_packages == []
      assert cve_entry.branch_status == %{}
      assert cve_entry.linked_components == ["option1"]
      assert cve_entry.verified_tests == %{}
      assert cve_entry.bugzilla_cached_status == %{}
    end

    test "update_cve_entry/2 with invalid data returns error changeset" do
      cve_entry = cve_entry_fixture()
      assert {:error, %Ecto.Changeset{}} = Release.update_cve_entry(cve_entry, @invalid_attrs)
      assert cve_entry == Release.get_cve_entry!(cve_entry.id)
    end

    test "delete_cve_entry/1 deletes the cve_entry" do
      cve_entry = cve_entry_fixture()
      assert {:ok, %CveEntry{}} = Release.delete_cve_entry(cve_entry)
      assert_raise Ecto.NoResultsError, fn -> Release.get_cve_entry!(cve_entry.id) end
    end

    test "change_cve_entry/1 returns a cve_entry changeset" do
      cve_entry = cve_entry_fixture()
      assert %Ecto.Changeset{} = Release.change_cve_entry(cve_entry)
    end
  end

  describe "release_deltas" do
    alias BoundaryVisualizer.Release.ReleaseDelta

    import BoundaryVisualizer.ReleaseFixtures

    @invalid_attrs %{
      from_tag: nil,
      to_tag: nil,
      packages: nil,
      cves_applicable: nil,
      cves_fixed: nil,
      cves_open: nil,
      label_summary: nil,
      compare_url: nil,
      rpm_changeset: nil,
      synced_at: nil
    }

    test "list_release_deltas/0 returns all release_deltas" do
      release_delta = release_delta_fixture()
      assert Release.list_release_deltas() == [release_delta]
    end

    test "get_release_delta!/1 returns the release_delta with given id" do
      release_delta = release_delta_fixture()
      assert Release.get_release_delta!(release_delta.id) == release_delta
    end

    test "create_release_delta/1 with valid data creates a release_delta" do
      valid_attrs = %{
        from_tag: "some from_tag",
        to_tag: "some to_tag",
        packages: [],
        cves_applicable: [],
        cves_fixed: [],
        cves_open: [],
        label_summary: [],
        compare_url: "some compare_url",
        rpm_changeset: "some rpm_changeset",
        synced_at: ~U[2026-12-29 17:12:00Z]
      }

      assert {:ok, %ReleaseDelta{} = release_delta} = Release.create_release_delta(valid_attrs)
      assert release_delta.from_tag == "some from_tag"
      assert release_delta.to_tag == "some to_tag"
      assert release_delta.packages == []
      assert release_delta.cves_applicable == []
      assert release_delta.cves_fixed == []
      assert release_delta.cves_open == []
      assert release_delta.label_summary == []
      assert release_delta.compare_url == "some compare_url"
      assert release_delta.rpm_changeset == "some rpm_changeset"
      assert release_delta.synced_at == ~U[2026-12-29 17:12:00Z]
    end

    test "create_release_delta/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Release.create_release_delta(@invalid_attrs)
    end

    test "update_release_delta/2 with valid data updates the release_delta" do
      release_delta = release_delta_fixture()

      update_attrs = %{
        from_tag: "some updated from_tag",
        to_tag: "some updated to_tag",
        packages: [],
        cves_applicable: [],
        cves_fixed: [],
        cves_open: [],
        label_summary: [],
        compare_url: "some updated compare_url",
        rpm_changeset: "some updated rpm_changeset",
        synced_at: ~U[2026-12-30 17:12:00Z]
      }

      assert {:ok, %ReleaseDelta{} = release_delta} =
               Release.update_release_delta(release_delta, update_attrs)

      assert release_delta.from_tag == "some updated from_tag"
      assert release_delta.to_tag == "some updated to_tag"
      assert release_delta.packages == []
      assert release_delta.cves_applicable == []
      assert release_delta.cves_fixed == []
      assert release_delta.cves_open == []
      assert release_delta.label_summary == []
      assert release_delta.compare_url == "some updated compare_url"
      assert release_delta.rpm_changeset == "some updated rpm_changeset"
      assert release_delta.synced_at == ~U[2026-12-30 17:12:00Z]
    end

    test "update_release_delta/2 with invalid data returns error changeset" do
      release_delta = release_delta_fixture()

      assert {:error, %Ecto.Changeset{}} =
               Release.update_release_delta(release_delta, @invalid_attrs)

      assert release_delta == Release.get_release_delta!(release_delta.id)
    end

    test "delete_release_delta/1 deletes the release_delta" do
      release_delta = release_delta_fixture()
      assert {:ok, %ReleaseDelta{}} = Release.delete_release_delta(release_delta)
      assert_raise Ecto.NoResultsError, fn -> Release.get_release_delta!(release_delta.id) end
    end

    test "change_release_delta/1 returns a release_delta changeset" do
      release_delta = release_delta_fixture()
      assert %Ecto.Changeset{} = Release.change_release_delta(release_delta)
    end
  end
end
