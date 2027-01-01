defmodule BoundaryVisualizerWeb.AuthHooks do
  @moduledoc """
  Ensures the user is authenticated on LiveView mount.
  """
  import Phoenix.LiveView
  import Phoenix.Component
  alias BoundaryVisualizer.Accounts

  def on_mount(:ensure_authenticated, _params, session, socket) do
    case session do
      %{"user_id" => user_id, "github_token" => token} ->
        case Accounts.get_user(user_id) do
          nil ->
            {:halt, redirect(socket, to: "/login")}

          user ->
            {:cont,
             assign(socket, current_user: user, github_token: token, current_scope: %{user: user})}
        end

      _ ->
        {:halt, redirect(socket, to: "/login")}
    end
  end

  def on_mount(:ensure_admin, params, session, socket) do
    case on_mount(:ensure_authenticated, params, session, socket) do
      {:cont, socket} ->
        if socket.assigns.current_user.is_admin do
          {:cont, socket}
        else
          {:halt, redirect(socket, to: "/")}
        end

      halt ->
        halt
    end
  end
end
