defmodule BoundaryVisualizer.Review.Ingestion.Parser do
  @moduledoc "Parses and validates `.review/` json files."
  alias BoundaryVisualizer.Review.Ingestion.Validator

  def parse_file(path, type) do
    with {:ok, body} <- File.read(path),
         {:ok, json} <- Jason.decode(body),
         :ok <- validate_type(json, type) do
      {:ok, json}
    else
      {:error, %Jason.DecodeError{} = e} -> {:error, {:invalid_json, e}}
      {:error, reason} -> {:error, reason}
    end
  end

  defp validate_type(json, :boundaries), do: Validator.validate_boundaries(json)
  defp validate_type(json, :cves), do: Validator.validate_cves(json)
  defp validate_type(json, :run), do: Validator.validate_run(json)
  defp validate_type(json, :sbom), do: Validator.validate_sbom(json)
end
