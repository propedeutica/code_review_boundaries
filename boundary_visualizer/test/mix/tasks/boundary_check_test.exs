defmodule Mix.Tasks.Boundary.CheckTest do
  use ExUnit.Case
  import ExUnit.CaptureIO

  setup do
    File.mkdir_p!(".review/runs")

    boundaries = %{
      "version" => "1.0.0",
      "repository" => "owner/repo",
      "components" => [
        %{"id" => "1", "status" => "modified"}
      ]
    }

    run = %{
      "version" => "1.0.0",
      "run_id" => "123",
      "results" => [
        %{"component_id" => "1", "status" => "passed"}
      ]
    }

    File.write!(".review/boundaries.json", Jason.encode!(boundaries))
    File.write!(".review/runs/latest.json", Jason.encode!(run))

    on_exit(fn ->
      File.rm_rf!(".review")
    end)

    :ok
  end

  test "returns 0 when contracts are valid and tested" do
    assert capture_io(fn ->
             assert Mix.Tasks.Boundary.Check.run([]) == 0
           end) =~ "Success: All contracts valid and tested."
  end

  test "returns 1 when components are untested" do
    run = %{
      "version" => "1.0.0",
      "run_id" => "123",
      "results" => [
        %{"component_id" => "1", "status" => "failed"}
      ]
    }

    File.write!(".review/runs/latest.json", Jason.encode!(run))

    assert capture_io(:stderr, fn ->
             capture_io(fn ->
               assert Mix.Tasks.Boundary.Check.run([]) == 1
             end)
           end) =~ "Error: Found modified/impacted components without passed tests."
  end

  test "returns 2 when there are breaking changes" do
    boundaries = %{
      "version" => "1.0.0",
      "repository" => "owner/repo",
      "components" => [
        %{"id" => "1", "status" => "breaking"}
      ]
    }

    File.write!(".review/boundaries.json", Jason.encode!(boundaries))

    assert capture_io(:stderr, fn ->
             capture_io(fn ->
               assert Mix.Tasks.Boundary.Check.run([]) == 2
             end)
           end) =~ "Error: Breaking contract changes detected."
  end
end
