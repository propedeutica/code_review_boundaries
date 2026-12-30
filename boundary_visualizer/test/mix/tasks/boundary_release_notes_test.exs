defmodule Mix.Tasks.Boundary.ReleaseNotesTest do
  use ExUnit.Case
  import ExUnit.CaptureIO

  setup do
    File.mkdir_p!(".review")

    cves = %{
      "version" => "1.0.0",
      "entries" => [
        %{
          "cve_id" => "CVE-123",
          "summary" => "Test fix",
          "branches" => %{
            "main" => %{"status" => "fixed"}
          }
        }
      ]
    }

    File.write!(".review/cves.json", Jason.encode!(cves))

    on_exit(fn ->
      File.rm_rf!(".review")
    end)

    :ok
  end

  test "generates markdown notes" do
    output =
      capture_io(fn ->
        assert Mix.Tasks.Boundary.ReleaseNotes.run(["--branch", "main", "--format", "markdown"]) ==
                 0
      end)

    assert output =~ "## Security Fixes in main"
    assert output =~ "* **CVE-123**: Test fix"
  end

  test "generates obs notes" do
    output =
      capture_io(fn ->
        assert Mix.Tasks.Boundary.ReleaseNotes.run(["--branch", "main", "--format", "obs"]) == 0
      end)

    assert output =~ "-------------------------------------------------------------------"
    assert output =~ "- Fix CVE-123: Test fix"
  end
end
