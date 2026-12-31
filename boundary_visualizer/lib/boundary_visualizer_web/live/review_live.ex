defmodule BoundaryVisualizerWeb.ReviewLive do
  use BoundaryVisualizerWeb, :live_view

  alias BoundaryVisualizer.Review.Ingestion.Parser

  @impl true
  def mount(%{"owner" => owner, "name" => name, "pr" => pr}, _session, socket) do
    # Normally we would fetch the PR and its boundaries from the database.
    # For now, we will mock it by reading the local `.review/boundaries.json` if we match the "dogfooding" parameters.

    {pr_title, components, relationships} =
      if owner == "CodeReview" and name == "boundary_visualizer" and pr == "1" do
        case Parser.parse_file(".review/boundaries.json", :boundaries) do
          {:ok, data} ->
            {data["pull_request"]["title"], data["components"], data["relationships"]}

          _ ->
            {"Unknown PR", [], []}
        end
      else
        {"Unknown PR (No Data)", [], []}
      end

    graph_data = prepare_graph_data(components, relationships)

    {:ok,
     socket
     |> assign(:repo_owner, owner)
     |> assign(:repo_name, name)
     |> assign(:pr_number, pr)
     |> assign(:pr_title, pr_title)
     |> assign(:components, components)
     |> assign(:relationships, relationships)
     |> assign(:graph_elements, Jason.encode!(graph_data))
     |> assign(:selected_node_id, nil)
     |> assign(:selected_component, nil)}
  end

  @impl true
  def handle_event("select_node", %{"id" => id}, socket) do
    component = Enum.find(socket.assigns.components, fn c -> c["id"] == id end)

    {:noreply,
     socket
     |> assign(:selected_node_id, id)
     |> assign(:selected_component, component)}
  end

  # Helpers to format elements for Cytoscape
  defp prepare_graph_data(components, relationships) do
    nodes =
      Enum.map(components, fn c ->
        %{
          data: %{
            id: c["id"],
            label: c["id"] |> String.split(".") |> List.last(),
            status: c["status"] || "unchanged"
          }
        }
      end)

    edges =
      Enum.map(relationships, fn r ->
        %{
          data: %{
            id: "#{r["source"]}-#{r["target"]}",
            source: r["source"],
            target: r["target"],
            type: r["type"]
          }
        }
      end)

    nodes ++ edges
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="flex h-screen overflow-hidden">
      <!-- Main Content / Graph Area -->
      <div class="flex-1 flex flex-col relative bg-gray-50">
        <!-- Top PR Banner -->
        <div class="bg-white border-b shadow-sm px-6 py-4 flex items-center justify-between z-10">
          <div>
            <h1 class="text-lg font-bold text-slate-800">
              PR #{@pr_number}: {@pr_title}
            </h1>
            <p class="text-sm text-slate-500">
              {@repo_owner}/{@repo_name}
            </p>
          </div>
          <!-- Status Pills Placeholder -->
          <div class="flex space-x-2">
            <span class="px-3 py-1 text-xs font-semibold rounded-full bg-green-100 text-green-800">Review Passed</span>
            <span class="px-3 py-1 text-xs font-semibold rounded-full bg-blue-100 text-blue-800">0 Open Bugs</span>
          </div>
        </div>

        <!-- The Cytoscape Graph Container -->
        <div
          id="boundary-graph"
          phx-update="ignore"
          phx-hook="BoundaryGraph"
          data-elements={@graph_elements}
          class="w-full h-full flex-1"
        >
        </div>
      </div>

      <!-- Right Drawer -->
      <div class="w-96 bg-white border-l shadow-lg overflow-y-auto z-20 flex flex-col">
        <%= if @selected_component do %>
          <div class="p-6 border-b">
            <h2 class="text-xl font-bold break-words">{@selected_component["id"]}</h2>
            <div class="mt-2 flex space-x-2">
              <span class="px-2 py-1 bg-slate-100 text-slate-600 rounded text-xs">{@selected_component[
                "type"
              ]}</span>
              <span class={"px-2 py-1 rounded text-xs #{status_color(@selected_component["status"])}"}>
                {String.capitalize(@selected_component["status"] || "unchanged")}
              </span>
            </div>
          </div>
          <div class="p-6 flex-1 space-y-6">
            <div>
              <h3 class="text-sm font-bold text-slate-400 uppercase tracking-wide">File</h3>
              <p class="text-sm font-mono mt-1 break-all bg-slate-50 p-2 rounded border">
                {@selected_component["file"]}
              </p>
            </div>

            <%= if @selected_component["review_focus"] && @selected_component["review_focus"]["requires_detailed_review"] do %>
              <div class="bg-amber-50 border border-amber-200 rounded p-4">
                <h3 class="text-sm font-bold text-amber-800 flex items-center">
                  <.icon name="hero-exclamation-triangle" class="w-4 h-4 mr-2" />
                  Review Focus Required
                </h3>
                <ul class="mt-2 text-sm text-amber-700 list-disc list-inside">
                  <%= for reason <- @selected_component["review_focus"]["reasons"] || [] do %>
                    <li>{reason}</li>
                  <% end %>
                </ul>
              </div>
            <% end %>
          </div>
        <% else %>
          <div class="flex-1 flex items-center justify-center text-slate-400 p-6 text-center">
            <p>Select a node on the graph to view its boundary details.</p>
          </div>
        <% end %>
      </div>
    </div>
    """
  end

  defp status_color("added"), do: "bg-green-100 text-green-800"
  defp status_color("modified"), do: "bg-yellow-100 text-yellow-800"
  defp status_color("breaking"), do: "bg-red-100 text-red-800"
  defp status_color(_), do: "bg-slate-100 text-slate-800"
end
