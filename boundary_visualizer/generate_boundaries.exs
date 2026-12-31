Mix.start()
# Ensure project is compiled to get the latest module list
Mix.Task.run("compile")

# Get all modules belonging to our application
{:ok, modules} = :application.get_key(:boundary_visualizer, :modules)

cwd = File.cwd!()

components =
  modules
  |> Enum.map(fn mod ->
    # Extract source file path safely
    compile_info = mod.module_info(:compile)
    source = Keyword.get(compile_info, :source)

    file_path =
      if source do
        source |> to_string() |> Path.relative_to(cwd)
      else
        "unknown"
      end

    %{
      "id" => inspect(mod),
      "language" => "elixir",
      "type" => "module",
      "status" => "unchanged",
      "file" => file_path,
      "review_focus" => %{
        "requires_detailed_review" => false,
        "reasons" => []
      }
    }
  end)

# Using `mix xref` to get module dependencies (relationships)
{xref_output, 0} = System.cmd("mix", ["xref", "graph", "--format", "dot"])

# Simple regex parsing to extract relationships from the DOT output
relationships =
  xref_output
  |> String.split("\n")
  |> Enum.filter(&String.contains?(&1, "->"))
  |> Enum.map(fn line ->
    # Line format: "Elixir.ModuleA" -> "Elixir.ModuleB"
    [_, source, target] =
      Regex.run(~r/"Elixir\.(.+?)"\s*->\s*"Elixir\.(.+?)"/, line) || [nil, nil, nil]

    if source && target do
      %{
        "source" => source,
        "target" => target,
        "type" => "calls"
      }
    else
      nil
    end
  end)
  |> Enum.reject(&is_nil/1)

boundaries = %{
  "version" => "1.0.0",
  "repository" => "CodeReview/boundary_visualizer",
  "generated_at" => DateTime.utc_now() |> DateTime.to_iso8601(),
  "components" => components,
  "relationships" => relationships
}

File.write!(".review/boundaries.json", Jason.encode!(boundaries, pretty: true))
IO.puts("Successfully generated .review/boundaries.json based on the actual repository state.")
