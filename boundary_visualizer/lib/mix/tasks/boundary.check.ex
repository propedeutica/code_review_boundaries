defmodule Mix.Tasks.Boundary.Check do
  @moduledoc "Runs headless GitHub Actions PR check for Boundary Visualizer"
  use Mix.Task
  alias BoundaryVisualizer.Review.Ingestion.{DiffEngine, Parser, TestMapper}

  @shortdoc "Runs headless GitHub Actions PR check for Boundary Visualizer"

  def run(args) do
    opts = args_to_opts(args)
    boundaries_path = Keyword.get(opts, :boundaries, ".review/boundaries.json")
    run_path = Keyword.get(opts, :run, ".review/runs/latest.json")

    case {Parser.parse_file(boundaries_path, :boundaries), Parser.parse_file(run_path, :run)} do
      {{:ok, boundaries}, {:ok, run}} ->
        process_files(boundaries, run)

      {{:error, reason}, _} ->
        Mix.shell().error("Failed to parse boundaries file: #{inspect(reason)}")
        halt_task(1)

      {_, {:error, reason}} ->
        Mix.shell().error("Failed to parse run file: #{inspect(reason)}")
        halt_task(1)
    end
  end

  defp process_files(boundaries, run) do
    components = Map.get(boundaries, "components", [])
    diff = DiffEngine.categorize(components)

    has_breaking? = diff["breaking"] != []

    needs_test = DiffEngine.components_requiring_tests(components)
    coverage = TestMapper.verify_coverage(needs_test, run)

    has_untested? = coverage.untested != []

    print_summary(diff, coverage)

    cond do
      has_breaking? ->
        Mix.shell().error("Error: Breaking contract changes detected.")
        halt_task(2)

      has_untested? ->
        Mix.shell().error("Error: Found modified/impacted components without passed tests.")
        halt_task(1)

      true ->
        Mix.shell().info("Success: All contracts valid and tested.")
        halt_task(0)
    end
  end

  defp print_summary(diff, coverage) do
    Mix.shell().info("## Boundary Contract Check")
    Mix.shell().info("- Added: #{length(diff["added"])}")
    Mix.shell().info("- Modified: #{length(diff["modified"])}")
    Mix.shell().info("- Breaking: #{length(diff["breaking"])}")
    Mix.shell().info("- Impacted: #{length(diff["impacted"])}")

    Mix.shell().info("\n### Test Coverage")
    Mix.shell().info("- Passed: #{length(coverage.passed)}")
    Mix.shell().info("- Untested: #{length(coverage.untested)}")
  end

  defp halt_task(code) do
    if Mix.env() != :test, do: System.halt(code), else: code
  end

  defp args_to_opts(args) do
    {opts, _, _} = OptionParser.parse(args, strict: [boundaries: :string, run: :string])
    opts
  end
end
