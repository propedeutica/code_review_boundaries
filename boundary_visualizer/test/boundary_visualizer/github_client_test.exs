defmodule BoundaryVisualizer.GithubClientTest do
  use ExUnit.Case, async: true

  alias BoundaryVisualizer.GithubClient

  describe "calculate_review_wait_time/2" do
    test "calculates wait time from PR created_at when no reviews exist" do
      now = DateTime.utc_now() |> DateTime.truncate(:second)
      past = DateTime.add(now, -3600, :second)
      pr = %{"created_at" => DateTime.to_iso8601(past)}

      wait_time = GithubClient.calculate_review_wait_time(pr, [])
      assert_in_delta wait_time, 3600, 5
    end

    test "calculates wait time from last review submitted_at" do
      now = DateTime.utc_now() |> DateTime.truncate(:second)
      submitted = DateTime.add(now, -1800, :second)
      pr = %{"created_at" => DateTime.to_iso8601(DateTime.add(now, -7200, :second))}
      reviews = [%{"submitted_at" => DateTime.to_iso8601(submitted)}]

      wait_time = GithubClient.calculate_review_wait_time(pr, reviews)
      assert_in_delta wait_time, 1800, 5
    end
  end

  describe "list_linked_issues_and_bugs/1" do
    test "extracts both GitHub issues and Bugzilla tickets from text" do
      body = "Fixes #142 and resolves bsc#123456 alongside boo#987654"
      linked = GithubClient.list_linked_issues_and_bugs(body)

      assert {:github, "142"} in linked
      assert {:bugzilla, "123456"} in linked
      assert {:bugzilla, "987654"} in linked
    end

    test "handles empty or non-string input safely" do
      assert GithubClient.list_linked_issues_and_bugs("") == []
      assert GithubClient.list_linked_issues_and_bugs(nil) == []
    end
  end
end
