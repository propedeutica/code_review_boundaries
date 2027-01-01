defmodule BoundaryVisualizer.BugzillaClientTest do
  use ExUnit.Case, async: true

  alias BoundaryVisualizer.BugzillaClient

  describe "open?/1" do
    test "correctly classifies open and closed bug statuses" do
      for status <- ["NEW", "ASSIGNED", "REOPENED", "UNCONFIRMED"] do
        assert BugzillaClient.open?(status) == true
      end

      for status <- ["RESOLVED", "VERIFIED", "CLOSED"] do
        assert BugzillaClient.open?(status) == false
      end
    end
  end

  describe "fetch_bugs/2" do
    test "returns empty list for empty bug ids" do
      assert BugzillaClient.fetch_bugs([]) == {:ok, []}
    end
  end
end
