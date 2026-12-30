defmodule BoundaryVisualizer.AccountsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `BoundaryVisualizer.Accounts` context.
  """

  @doc """
  Generate a unique user github_id.
  """
  def unique_user_github_id, do: "some github_id#{System.unique_integer([:positive])}"

  @doc """
  Generate a user.
  """
  def user_fixture(attrs \\ %{}) do
    {:ok, user} =
      attrs
      |> Enum.into(%{
        avatar_url: "some avatar_url",
        email: "some email",
        github_id: unique_user_github_id(),
        login: "some login",
        name: "some name"
      })
      |> BoundaryVisualizer.Accounts.create_user()

    user
  end
end
