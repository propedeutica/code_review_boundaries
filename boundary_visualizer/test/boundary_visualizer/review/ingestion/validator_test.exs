defmodule BoundaryVisualizer.Review.Ingestion.ValidatorTest do
  use ExUnit.Case, async: true
  alias BoundaryVisualizer.Review.Ingestion.Validator

  describe "validate_boundaries/1" do
    test "returns :ok for valid boundaries contract" do
      payload = %{
        "version" => "1.0.0",
        "repository" => "owner/repo",
        "components" => []
      }

      assert :ok = Validator.validate_boundaries(payload)
    end
  end

  describe "validate_cves/1" do
    test "returns :ok for valid cves contract" do
      payload = %{
        "version" => "1.0.0",
        "entries" => []
      }

      assert :ok = Validator.validate_cves(payload)
    end
  end

  describe "validate_run/1" do
    test "returns :ok for valid run contract" do
      payload = %{
        "version" => "1.0.0",
        "run_id" => "123",
        "results" => []
      }

      assert :ok = Validator.validate_run(payload)
    end
  end
end
