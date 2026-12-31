defmodule BoundaryVisualizer.Review.Ingestion.Validator do
  @moduledoc """
  Validates the `.review/boundaries.json`, `.review/cves.json`, and `.review/runs/*.json` contracts.
  """

  def validate_boundaries(%{"version" => _, "repository" => _, "components" => components})
      when is_list(components) do
    :ok
  end

  def validate_boundaries(_), do: {:error, :invalid_boundaries_contract}

  def validate_cves(%{"version" => _, "entries" => entries}) when is_list(entries) do
    :ok
  end

  def validate_cves(_), do: {:error, :invalid_cves_contract}

  def validate_run(%{"version" => _, "run_id" => _, "results" => results})
      when is_list(results) do
    :ok
  end

  def validate_run(_), do: {:error, :invalid_run_contract}

  def validate_sbom(%{"bomFormat" => "CycloneDX", "components" => components})
      when is_list(components) do
    :ok
  end

  def validate_sbom(_), do: {:error, :invalid_sbom_contract}
end
