defmodule BoundaryVisualizerWeb.SettingsLive.Users do
  use BoundaryVisualizerWeb, :live_view
  alias BoundaryVisualizer.Accounts

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="mx-auto max-w-4xl py-2">
        <div class="sm:flex sm:items-center">
          <div class="sm:flex-auto">
            <h1 class="text-2xl font-semibold leading-6 text-gray-900">User Management</h1>
            <p class="mt-2 text-sm text-gray-700">
              A list of all users in your account including their name, role, and email.
            </p>
          </div>
        </div>
        <div class="mt-8 flow-root">
          <div class="-mx-4 -my-2 overflow-x-auto sm:-mx-6 lg:-mx-8">
            <div class="inline-block min-w-full py-2 align-middle sm:px-6 lg:px-8">
              <div class="overflow-hidden shadow-xs ring-1 ring-black ring-opacity-5 sm:rounded-lg">
                <table class="min-w-full divide-y divide-gray-300">
                  <thead class="bg-gray-50">
                    <tr>
                      <th
                        scope="col"
                        class="py-3.5 pl-4 pr-3 text-left text-sm font-semibold text-gray-900 sm:pl-6"
                      >
                        Name
                      </th>
                      <th
                        scope="col"
                        class="px-3 py-3.5 text-left text-sm font-semibold text-gray-900"
                      >
                        Email
                      </th>
                      <th
                        scope="col"
                        class="px-3 py-3.5 text-left text-sm font-semibold text-gray-900"
                      >
                        Role
                      </th>
                      <th scope="col" class="relative py-3.5 pl-3 pr-4 sm:pr-6">
                        <span class="sr-only">Actions</span>
                      </th>
                    </tr>
                  </thead>
                  <tbody class="divide-y divide-gray-200 bg-white">
                    <%= for user <- @users do %>
                      <tr>
                        <td class="whitespace-nowrap py-4 pl-4 pr-3 text-sm font-medium text-gray-900 sm:pl-6">
                          <div class="flex items-center">
                            <div class="h-10 w-10 flex-shrink-0">
                              <img class="h-10 w-10 rounded-full" src={user.avatar_url} alt="" />
                            </div>
                            <div class="ml-4">
                              <div class="font-medium text-gray-900">{user.name}</div>
                              <div class="text-gray-500">@{user.login}</div>
                            </div>
                          </div>
                        </td>
                        <td class="whitespace-nowrap px-3 py-4 text-sm text-gray-500">
                          {user.email}
                        </td>
                        <td class="whitespace-nowrap px-3 py-4 text-sm text-gray-500">
                          <%= if user.is_admin do %>
                            <span class="inline-flex items-center rounded-md bg-indigo-50 px-2 py-1 text-xs font-medium text-indigo-700 ring-1 ring-inset ring-indigo-700/10">Admin</span>
                          <% else %>
                            <span class="inline-flex items-center rounded-md bg-gray-50 px-2 py-1 text-xs font-medium text-gray-600 ring-1 ring-inset ring-gray-500/10">User</span>
                          <% end %>
                        </td>
                        <td class="relative whitespace-nowrap py-4 pl-3 pr-4 text-right text-sm font-medium sm:pr-6">
                          <%= if user.is_admin do %>
                            <button
                              phx-click="demote"
                              phx-value-id={user.id}
                              data-confirm="Are you sure you want to demote this user?"
                              class="text-red-600 hover:text-red-900 cursor-pointer"
                            >Demote<span class="sr-only">, {user.name}</span></button>
                          <% else %>
                            <button
                              phx-click="promote"
                              phx-value-id={user.id}
                              class="text-indigo-600 hover:text-indigo-900 cursor-pointer"
                            >Promote<span class="sr-only">, {user.name}</span></button>
                          <% end %>
                        </td>
                      </tr>
                    <% end %>
                  </tbody>
                </table>
              </div>
            </div>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, users: Accounts.list_users())}
  end

  @impl true
  def handle_event("promote", %{"id" => id}, socket) do
    user = Accounts.get_user!(id)

    case Accounts.update_user_role(user, true) do
      {:ok, _updated_user} ->
        socket =
          socket
          |> put_flash(:info, "User promoted to admin.")
          |> assign(users: Accounts.list_users())

        {:noreply, socket}

      {:error, _} ->
        {:noreply, put_flash(socket, :error, "Failed to promote user.")}
    end
  end

  @impl true
  def handle_event("demote", %{"id" => id}, socket) do
    user = Accounts.get_user!(id)

    case Accounts.update_user_role(user, false) do
      {:ok, _updated_user} ->
        socket =
          socket
          |> put_flash(:info, "User demoted from admin.")
          |> assign(users: Accounts.list_users())

        {:noreply, socket}

      {:error, :last_admin} ->
        {:noreply, put_flash(socket, :error, "Cannot demote the last admin.")}

      {:error, _} ->
        {:noreply, put_flash(socket, :error, "Failed to demote user.")}
    end
  end
end
