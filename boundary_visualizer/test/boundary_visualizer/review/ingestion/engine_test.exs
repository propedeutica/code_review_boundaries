defmodule BoundaryVisualizer.Review.Ingestion.EngineTest do
  use ExUnit.Case, async: true
  alias BoundaryVisualizer.Review.Ingestion.{DiffEngine, TestMapper}

  describe "DiffEngine.categorize/1" do
    test "groups components by status" do
      components = [
        %{"id" => "1", "status" => "modified"},
        %{"id" => "2", "status" => "breaking"},
        # implicit unchanged
        %{"id" => "3"}
      ]

      result = DiffEngine.categorize(components)
      assert length(result["modified"]) == 1
      assert length(result["breaking"]) == 1
      assert length(result["unchanged"]) == 1
      assert length(result["added"]) == 0
    end
  end

  describe "DiffEngine.components_requiring_tests/1" do
    test "filters out components that do not need testing" do
      components = [
        %{"id" => "1", "status" => "modified"},
        %{"id" => "2", "status" => "removed"},
        # implicit unchanged
        %{"id" => "3"}
      ]

      result = DiffEngine.components_requiring_tests(components)
      assert length(result) == 1
      assert hd(result)["id"] == "1"
    end
  end

  describe "TestMapper.verify_coverage/2" do
    test "returns passed and untested components" do
      components = [
        %{"id" => "comp1", "status" => "modified"},
        %{"id" => "comp2", "status" => "breaking"}
      ]

      test_run = %{
        "results" => [
          %{"component_id" => "comp1", "status" => "failed"},
          %{"component_id" => "comp1", "status" => "passed"},
          %{"component_id" => "compX", "status" => "passed"}
        ]
      }

      result = TestMapper.verify_coverage(components, test_run)

      assert length(result.passed) == 1
      assert hd(result.passed)["id"] == "comp1"

      assert length(result.untested) == 1
      assert hd(result.untested)["id"] == "comp2"
    end
  end
end
