defmodule BoundaryVisualizer.Review.Ingestion.TestMapper do
  @moduledoc "Maps test run results to component definitions."

  @doc "Verifies that every component in the list has at least one passed test in the test_run."
  def verify_coverage(components, test_run) do
    results = Map.get(test_run, "results", [])
    results_by_component = Enum.group_by(results, &Map.get(&1, "component_id"))

    Enum.reduce(components, %{passed: [], untested: []}, fn comp, acc ->
      comp_id = Map.get(comp, "id")
      comp_tests = Map.get(results_by_component, comp_id, [])

      if Enum.any?(comp_tests, &(&1["status"] == "passed")) do
        %{acc | passed: [comp | acc.passed]}
      else
        %{acc | untested: [comp | acc.untested]}
      end
    end)
  end
end
