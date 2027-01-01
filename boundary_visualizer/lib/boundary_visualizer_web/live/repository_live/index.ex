defmodule BoundaryVisualizerWeb.RepositoryLive.Index do
  use BoundaryVisualizerWeb, :live_view

  alias BoundaryVisualizer.Review
  alias BoundaryVisualizer.Review.Repository

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="mx-auto max-w-4xl py-2">
        <div class="flex justify-between items-center mb-6">
          <div>
            <h1 class="text-2xl font-bold leading-7 text-gray-900 sm:truncate sm:text-3xl sm:tracking-tight">
              Watched Repositories
            </h1>
            <p class="mt-1 text-sm text-gray-500">
              Repositories monitored for boundary contracts, PR SLA aging, and release gates.
            </p>
          </div>
          <button
            type="button"
            phx-click="toggle_add"
            class="inline-flex items-center rounded-md bg-indigo-600 px-3 py-2 text-sm font-semibold text-white shadow-xs hover:bg-indigo-500 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-600"
          >
            {if @show_add_form, do: "Cancel", else: "Add Repository"}
          </button>
        </div>

        <%= if @show_add_form do %>
          <div class="mb-6 bg-white p-6 shadow-xs rounded-xl border border-gray-200">
            <h2 class="text-lg font-semibold text-gray-900 mb-4">Add Tracked Repository</h2>
            <.form for={@form} phx-submit="save_repository" class="space-y-4">
              <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
                <.input
                  field={@form[:owner]}
                  label="Owner (Org / User)"
                  placeholder="e.g. CodeReview"
                  required
                />
                <.input
                  field={@form[:name]}
                  label="Repository Name"
                  placeholder="e.g. boundary_visualizer"
                  required
                />
              </div>
              <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
                <.input field={@form[:default_branch]} label="Default Branch" value="main" required />
              </div>
              <div class="flex justify-end pt-2">
                <.button phx-disable-with="Adding...">Save Repository</.button>
              </div>
            </.form>
          </div>
        <% end %>

        <div class="bg-white shadow-xs sm:rounded-md border border-gray-100 overflow-hidden">
          <ul role="list" class="divide-y divide-gray-200">
            <%= for repo <- @repositories do %>
              <li class="px-4 py-4 sm:px-6 hover:bg-gray-50 transition-colors">
                <div class="flex items-center justify-between">
                  <p class="truncate text-base font-semibold text-indigo-600">
                    {repo.owner} / {repo.name}
                  </p>
                  <div class="ml-2 flex flex-shrink-0">
                    <p class="inline-flex rounded-full bg-green-100 px-2 text-xs font-semibold leading-5 text-green-800">
                      Active
                    </p>
                  </div>
                </div>
                <div class="mt-2 sm:flex sm:justify-between text-xs text-gray-500">
                  <p>
                    Branch: <span class="font-mono">{repo.default_branch}</span>
                  </p>
                  <p>
                    Last Synced: {if repo.last_synced_at,
                      do: Calendar.strftime(repo.last_synced_at, "%Y-%m-%d %H:%M UTC"),
                      else: "Pending sync"}
                  </p>
                </div>
              </li>
            <% end %>

            <%= if @repositories == [] do %>
              <li class="px-4 py-8 text-center text-gray-500 text-sm">
                <p>No repositories tracked yet. Click "Add Repository" to get started.</p>
              </li>
            <% end %>
          </ul>
        </div>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    repos = Review.list_repositories()
    changeset = Review.change_repository(%Repository{})

    {:ok,
     socket
     |> assign(:repositories, repos)
     |> assign(:show_add_form, false)
     |> assign(:form, to_form(changeset))}
  end

  @impl true
  def handle_event("toggle_add", _params, socket) do
    {:noreply, assign(socket, :show_add_form, !socket.assigns.show_add_form)}
  end

  @impl true
  def handle_event("save_repository", %{"repository" => repo_params}, socket) do
    params =
      repo_params
      |> Map.put("tracked_branches", [repo_params["default_branch"] || "main"])
      |> Map.put("last_synced_at", DateTime.utc_now() |> DateTime.truncate(:second))

    case Review.create_repository(params) do
      {:ok, _repo} ->
        {:noreply,
         socket
         |> put_flash(:info, "Repository added successfully.")
         |> assign(:repositories, Review.list_repositories())
         |> assign(:show_add_form, false)
         |> assign(:form, to_form(Review.change_repository(%Repository{})))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end
end
