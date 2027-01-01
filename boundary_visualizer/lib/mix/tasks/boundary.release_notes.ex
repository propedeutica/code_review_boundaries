defmodule Mix.Tasks.Boundary.ReleaseNotes do
  @moduledoc "Generates GitHub Release Markdown and SUSE OBS .changes format from CVEs"
  use Mix.Task
  alias BoundaryVisualizer.Review.Ingestion.Parser

  @shortdoc "Generates GitHub Release Markdown and SUSE OBS .changes format from CVEs"

  def run(args) do
    opts = args_to_opts(args)
    cves_path = Keyword.get(opts, :cves, ".review/cves.json")
    format = Keyword.get(opts, :format, "markdown")
    target_branch = Keyword.get(opts, :branch, "main")

    case Parser.parse_file(cves_path, :cves) do
      {:ok, cves} ->
        process_cves(cves, format, target_branch)

      {:error, reason} ->
        Mix.shell().error("Failed to parse cves file: #{inspect(reason)}")
        halt_task(1)
    end
  end

  defp process_cves(cves, format, target_branch) do
    entries = Map.get(cves, "entries", [])

    fixed_cves =
      Enum.filter(entries, fn entry ->
        branches = Map.get(entry, "branches", %{})
        branch_status = Map.get(branches, target_branch, %{})
        Map.get(branch_status, "status") == "fixed"
      end)

    output =
      case format do
        "markdown" ->
          generate_markdown(fixed_cves, target_branch)

        f when f in ["obs", "rpm_changes"] ->
          generate_obs(fixed_cves)

        _ ->
          Mix.shell().error("Unknown format: #{format}. Use 'markdown' or 'rpm_changes'.")
          halt_task(1)
      end

    if is_integer(output) do
      output
    else
      Mix.shell().info(output)
      halt_task(0)
    end
  end

  defp generate_markdown(fixed_cves, branch) do
    header = "## Security Fixes in #{branch}\n\n"

    items =
      Enum.map_join(fixed_cves, "\n", fn cve ->
        id = Map.get(cve, "cve_id", "Unknown")
        summary = Map.get(cve, "summary", "No summary")
        "* **#{id}**: #{summary}"
      end)

    header <> if(items == "", do: "No CVEs fixed in this release.", else: items)
  end

  defp generate_obs(fixed_cves) do
    date_str =
      if Mix.env() == :test do
        "2026-12-30"
      else
        DateTime.utc_now() |> DateTime.to_date() |> to_string()
      end

    header =
      "-------------------------------------------------------------------\n" <>
        "#{date_str} - Boundary Visualizer Release\n\n"

    items =
      Enum.map_join(fixed_cves, "\n", fn cve ->
        id = Map.get(cve, "cve_id", "Unknown")
        summary = Map.get(cve, "summary", "No summary")
        "- Fix #{id}: #{summary}"
      end)

    header <> if(items == "", do: "- No CVEs fixed in this release.", else: items)
  end

  defp halt_task(code) do
    if Mix.env() != :test, do: System.halt(code), else: code
  end

  defp args_to_opts(args) do
    {opts, _, _} =
      OptionParser.parse(args, strict: [cves: :string, format: :string, branch: :string])

    opts
  end
end
