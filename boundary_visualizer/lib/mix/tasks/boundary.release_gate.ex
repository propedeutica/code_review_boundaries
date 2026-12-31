defmodule Mix.Tasks.Boundary.ReleaseGate do
  @moduledoc "Checks target release branch for pending CVE backports and passing test runs"
  use Mix.Task
  alias BoundaryVisualizer.Review.Ingestion.Parser

  @shortdoc "Checks target release branch for pending CVE backports and passing test runs"

  def run(args) do
    opts = args_to_opts(args)
    cves_path = Keyword.get(opts, :cves, ".review/cves.json")
    run_path = Keyword.get(opts, :run, ".review/runs/latest.json")
    target_branch = Keyword.get(opts, :branch, "main")

    case {Parser.parse_file(cves_path, :cves), Parser.parse_file(run_path, :run)} do
      {{:ok, cves}, {:ok, run}} ->
        process_files(cves, run, target_branch)

      {{:error, reason}, _} ->
        Mix.shell().error("Failed to parse cves file: #{inspect(reason)}")
        halt_task(1)

      {_, {:error, reason}} ->
        Mix.shell().error("Failed to parse run file: #{inspect(reason)}")
        halt_task(1)
    end
  end

  defp process_files(cves, run, target_branch) do
    entries = Map.get(cves, "entries", [])

    pending_cves =
      Enum.filter(entries, fn entry ->
        branches = Map.get(entry, "branches", %{})
        branch_status = Map.get(branches, target_branch, %{})
        Map.get(branch_status, "status") == "pending_backport"
      end)

    summary = Map.get(run, "summary", %{})
    tests_failed? = Map.get(summary, "failed", 0) > 0

    cond do
      pending_cves != [] ->
        Mix.shell().error(
          "Error: Found #{length(pending_cves)} pending CVE backports for branch #{target_branch}."
        )

        halt_task(1)

      tests_failed? ->
        Mix.shell().error("Error: Tests failed in the latest run.")
        halt_task(1)

      true ->
        Mix.shell().info("Success: Release gate passed for branch #{target_branch}.")
        halt_task(0)
    end
  end

  defp halt_task(code) do
    if Mix.env() != :test, do: System.halt(code), else: code
  end

  defp args_to_opts(args) do
    {opts, _, _} =
      OptionParser.parse(args, strict: [cves: :string, run: :string, branch: :string])

    opts
  end
end
