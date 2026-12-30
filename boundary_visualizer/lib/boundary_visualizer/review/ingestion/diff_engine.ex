defmodule BoundaryVisualizer.Review.Ingestion.DiffEngine do
  @moduledoc "Analyzes a boundary snapshot for changes."

  @doc "Categorizes components by their status."
  def categorize(components) when is_list(components) do
    # Default to an empty list for known statuses so we always have a base
    base = %{
      "added" => [],
      "modified" => [],
      "breaking" => [],
      "removed" => [],
      "impacted" => [],
      "unchanged" => []
    }

    grouped = Enum.group_by(components, fn c -> Map.get(c, "status", "unchanged") end)
    Map.merge(base, grouped)
  end

  @doc "Returns true if a component status requires test coverage."
  def needs_testing?(status) when status in ["added", "modified", "breaking", "impacted"],
    do: true

  def needs_testing?(_), do: false

  @doc "Extracts only components that require testing."
  def components_requiring_tests(components) do
    Enum.filter(components, fn c -> needs_testing?(Map.get(c, "status", "unchanged")) end)
  end
end
