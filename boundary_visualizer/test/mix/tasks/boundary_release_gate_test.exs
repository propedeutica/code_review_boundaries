defmodule Mix.Tasks.Boundary.ReleaseGateTest do
  use ExUnit.Case
  import ExUnit.CaptureIO

  setup do
    File.mkdir_p!(".review/runs")

    cves = %{
      "version" => "1.0.0",
      "entries" => [
        %{
          "cve_id" => "CVE-123",
          "branches" => %{
            "main" => %{"status" => "fixed"},
            "release" => %{"status" => "pending_backport"}
          }
        }
      ]
    }

    run = %{
      "version" => "1.0.0",
      "run_id" => "123",
      "summary" => %{"failed" => 0},
      "results" => []
    }

    File.write!(".review/cves.json", Jason.encode!(cves))
    File.write!(".review/runs/latest.json", Jason.encode!(run))

    on_exit(fn ->
      File.rm_rf!(".review")
    end)

    :ok
  end

  test "returns 0 when no pending backports and tests pass" do
    assert capture_io(fn ->
             assert Mix.Tasks.Boundary.ReleaseGate.run(["--branch", "main"]) == 0
           end) =~ "Success: Release gate passed"
  end

  test "returns 1 when there are pending backports" do
    assert capture_io(:stderr, fn ->
             assert Mix.Tasks.Boundary.ReleaseGate.run(["--branch", "release"]) == 1
           end) =~ "Error: Found 1 pending CVE backports"
  end

  test "returns 1 when tests failed" do
    run = %{
      "version" => "1.0.0",
      "run_id" => "123",
      "summary" => %{"failed" => 1},
      "results" => []
    }

    File.write!(".review/runs/latest.json", Jason.encode!(run))

    assert capture_io(:stderr, fn ->
             assert Mix.Tasks.Boundary.ReleaseGate.run(["--branch", "main"]) == 1
           end) =~ "Error: Tests failed in the latest run."
  end
end
