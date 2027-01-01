defmodule BoundaryVisualizerWeb.SettingsLive.Integrations do
  use BoundaryVisualizerWeb, :live_view
  alias BoundaryVisualizer.Accounts

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="mx-auto max-w-4xl py-2">
        <div class="md:flex md:items-center md:justify-between mb-8">
          <div class="min-w-0 flex-1">
            <h2 class="text-2xl font-bold leading-7 text-gray-900 sm:truncate sm:text-3xl sm:tracking-tight">
              Integration Settings
            </h2>
            <p class="mt-1 text-sm text-gray-500">
              Manage your personal credentials for external services.
            </p>
          </div>
        </div>

        <div class="space-y-10 divide-y divide-gray-900/10">
          <div class="grid grid-cols-1 gap-x-8 gap-y-8 md:grid-cols-3">
            <div class="px-4 sm:px-0">
              <h2 class="text-base font-semibold leading-7 text-gray-900">GitHub</h2>
              <p class="mt-1 text-sm leading-6 text-gray-600">
                You are authenticated via GitHub OAuth.
              </p>
            </div>

            <div class="bg-white shadow-xs ring-1 ring-gray-900/5 sm:rounded-xl md:col-span-2">
              <div class="px-4 py-6 sm:p-8">
                <p class="text-sm text-gray-700">
                  Logged in as <strong>{@current_user.login}</strong>.
                  Your GitHub OAuth token is currently managed by your session and allows interaction with PRs.
                </p>
              </div>
            </div>
          </div>

          <div class="grid grid-cols-1 gap-x-8 gap-y-8 pt-10 md:grid-cols-3">
            <div class="px-4 sm:px-0">
              <h2 class="text-base font-semibold leading-7 text-gray-900">Bugzilla</h2>
              <p class="mt-1 text-sm leading-6 text-gray-600">
                Add your personal API key for <code>https://bugzilla.suse.com/</code>.
              </p>
            </div>

            <.form
              for={@form}
              phx-submit="save_bugzilla"
              class="bg-white shadow-xs ring-1 ring-gray-900/5 sm:rounded-xl md:col-span-2"
            >
              <div class="px-4 py-6 sm:p-8">
                <div class="grid max-w-2xl grid-cols-1 gap-x-6 gap-y-8 sm:grid-cols-6">
                  <div class="col-span-full">
                    <.input
                      field={@form[:bugzilla_api_key]}
                      type="password"
                      label="Bugzilla API Key"
                      placeholder="Your token..."
                    />
                  </div>
                </div>
              </div>
              <div class="flex items-center justify-end gap-x-6 border-t border-gray-900/10 px-4 py-4 sm:px-8">
                <.button phx-disable-with="Saving...">Save</.button>
              </div>
            </.form>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    user = socket.assigns.current_user
    changeset = Accounts.change_user(user)
    {:ok, assign(socket, form: to_form(changeset))}
  end

  @impl true
  def handle_event("save_bugzilla", %{"user" => user_params}, socket) do
    case Accounts.update_user(socket.assigns.current_user, user_params) do
      {:ok, updated_user} ->
        socket =
          socket
          |> put_flash(:info, "Bugzilla API key saved successfully.")
          |> assign(current_user: updated_user, form: to_form(Accounts.change_user(updated_user)))

        {:noreply, socket}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end
end
