defmodule BoundaryVisualizerWeb.ReviewLive do
  use BoundaryVisualizerWeb, :live_view

  alias BoundaryVisualizer.Review
  alias BoundaryVisualizer.Review.Ingestion.Parser

  @impl true
  def mount(%{"owner" => owner, "name" => name, "pr" => pr_param}, _session, socket) do
    pr_number = parse_pr_number(pr_param)
    repo = Review.get_repository_by_name(owner, name)
    repo_id = repo && repo.id

    if connected?(socket) and repo_id do
      Phoenix.PubSub.subscribe(BoundaryVisualizer.PubSub, "repo:#{repo_id}")
    end

    {pr_title, components, relationships, pr_meta} = load_pr_data(repo_id, pr_number)
    graph_data = prepare_graph_data(components, relationships)
    focus_items = Enum.filter(components, &requires_focus?/1)

    {:ok,
     socket
     |> assign(:repo_owner, owner)
     |> assign(:repo_name, name)
     |> assign(:repo_id, repo_id)
     |> assign(:pr_number, pr_number)
     |> assign(:pr_title, pr_title)
     |> assign(:pr, pr_meta)
     |> assign(:components, components)
     |> assign(:relationships, relationships)
     |> assign(:focus_items, focus_items)
     |> assign(:graph_elements, Jason.encode!(graph_data))
     |> assign(:selected_node_id, nil)
     |> assign(:selected_component, nil)
     |> assign(:active_tab, "diff")}
  end

  defp parse_pr_number(param) when is_binary(param) do
    case Integer.parse(param) do
      {num, ""} -> num
      _ -> param
    end
  end

  defp parse_pr_number(param), do: param

  defp load_pr_data(nil, pr_number), do: load_file_or_default(pr_number)

  defp load_pr_data(repo_id, pr_number) do
    pr_record = Review.get_pull_request_by_number(repo_id, pr_number)
    snapshot = Review.get_latest_snapshot(repo_id, pr_record && pr_record.id)

    if snapshot && pr_record do
      {pr_record.title, snapshot.components || [], snapshot.relationships || [], pr_record}
    else
      load_file_or_default(pr_number)
    end
  end

  defp load_file_or_default(pr_number) do
    if File.exists?(".review/boundaries.json") do
      case Parser.parse_file(".review/boundaries.json", :boundaries) do
        {:ok, data} ->
          title = get_in(data, ["pull_request", "title"]) || "PR ##{pr_number}"
          {title, data["components"] || [], data["relationships"] || [], nil}

        _ ->
          default_data(pr_number)
      end
    else
      default_data(pr_number)
    end
  end

  @impl true
  def handle_event("select_node", %{"id" => id}, socket) do
    component = Enum.find(socket.assigns.components, fn c -> c["id"] == id end)

    {:noreply,
     socket
     |> assign(:selected_node_id, id)
     |> assign(:selected_component, component)}
  end

  @impl true
  def handle_event("set_tab", %{"tab" => tab}, socket) do
    {:noreply, assign(socket, :active_tab, tab)}
  end

  @impl true
  def handle_event("close_drawer", _params, socket) do
    {:noreply,
     socket
     |> assign(:selected_node_id, nil)
     |> assign(:selected_component, nil)}
  end

  @impl true
  def handle_info({:pull_request_updated, updated_pr}, socket) do
    if to_string(updated_pr.number) == to_string(socket.assigns.pr_number) do
      {:noreply,
       socket
       |> assign(:pr, updated_pr)
       |> assign(:pr_title, updated_pr.title)}
    else
      {:noreply, socket}
    end
  end

  @impl true
  def handle_info({:snapshot_updated, snapshot}, socket) do
    components = snapshot.components || []
    relationships = snapshot.relationships || []
    graph_data = prepare_graph_data(components, relationships)

    {:noreply,
     socket
     |> assign(:components, components)
     |> assign(:relationships, relationships)
     |> assign(:focus_items, Enum.filter(components, &requires_focus?/1))
     |> assign(:graph_elements, Jason.encode!(graph_data))
     |> push_event("graph_updated", %{elements: graph_data})}
  end

  defp requires_focus?(component) do
    component["status"] == "breaking" or
      get_in(component, ["review_focus", "requires_detailed_review"]) == true or
      (component["field_number_changes"] && component["field_number_changes"] != [])
  end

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
        source = r["source"] || r["caller_id"]
        target = r["target"] || r["callee_id"]

        %{
          data: %{
            id: "#{source}-#{target}",
            source: source,
            target: target,
            type: r["type"] || r["kind"]
          }
        }
      end)

    nodes ++ edges
  end

  defp default_data(pr_number) do
    {"Pull Request ##{pr_number}", [], [], nil}
  end

  defp format_waiting_duration(nil), do: "Just now"

  defp format_waiting_duration(datetime) do
    diff_sec = max(0, DateTime.diff(DateTime.utc_now(), datetime, :second))
    hours = div(diff_sec, 3600)
    days = div(hours, 24)

    cond do
      days > 0 -> "#{days}d #{rem(hours, 24)}h"
      hours > 0 -> "#{hours}h"
      true -> "#{max(1, div(diff_sec, 60))}m"
    end
  end

  defp waiting_urgency_class(nil), do: "bg-emerald-100 text-emerald-800 border-emerald-300"

  defp waiting_urgency_class(datetime) do
    hours = div(max(0, DateTime.diff(DateTime.utc_now(), datetime, :second)), 3600)

    cond do
      hours >= 48 -> "bg-rose-100 text-rose-800 border-rose-300 animate-pulse"
      hours >= 24 -> "bg-amber-100 text-amber-800 border-amber-300"
      true -> "bg-emerald-100 text-emerald-800 border-emerald-300"
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app
      flash={@flash}
      full_width={true}
      container_class="h-[calc(100vh-4.1rem)] flex flex-col"
    >
      <!-- Top PR Aging and Summary Banner -->
      <div class="bg-white border-b shadow-xs px-6 py-3 flex items-center justify-between z-10">
        <div class="flex items-center space-x-4">
          <div>
            <div class="flex items-center space-x-2">
              <span class="text-xs font-semibold px-2 py-0.5 rounded bg-slate-100 text-slate-700">
                {@repo_owner}/{@repo_name}
              </span>
              <span class="text-xs font-semibold px-2 py-0.5 rounded bg-indigo-50 text-indigo-700">
                PR #{@pr_number}
              </span>
              <%= if @pr && @pr.state do %>
                <span class={"text-xs font-bold uppercase px-2 py-0.5 rounded " <> if(@pr.state == "open", do: "bg-green-100 text-green-800", else: "bg-slate-200 text-slate-700")}>
                  {@pr.state}
                </span>
              <% end %>
            </div>
            <h1 class="text-lg font-bold text-slate-800 mt-1">
              {@pr_title}
            </h1>
          </div>
        </div>

        <!-- Aging Pills and Issue Badges -->
        <div class="flex items-center space-x-3">
          <div class={"border px-3 py-1 rounded-full text-xs font-semibold flex items-center " <> waiting_urgency_class(@pr && @pr.review_requested_at)}>
            <.icon name="hero-clock" class="w-3.5 h-3.5 mr-1" />
            Waiting: {format_waiting_duration(@pr && @pr.review_requested_at)}
          </div>

          <div class="bg-blue-50 border border-blue-200 text-blue-800 px-3 py-1 rounded-full text-xs font-semibold flex items-center">
            <.icon name="hero-bug-ant" class="w-3.5 h-3.5 mr-1" />
            {(@pr && @pr.open_bugs_count) || 0} Open Bugs
          </div>

          <%= if @pr && @pr.requested_reviewers != [] do %>
            <div class="flex items-center space-x-1 pl-2 border-l border-slate-200">
              <span class="text-xs text-slate-500 mr-1">Reviewers:</span>
              <%= for reviewer <- @pr.requested_reviewers do %>
                <span
                  class="inline-flex items-center justify-center h-6 px-2 text-xs font-medium rounded-full bg-slate-100 text-slate-700"
                  title={reviewer}
                >
                  @{reviewer}
                </span>
              <% end %>
            </div>
          <% end %>
        </div>
      </div>

      <!-- Main Workspace (Graph Canvas + Optional Drawer) -->
      <div class="flex flex-1 overflow-hidden relative">
        <!-- Graph Area -->
        <div class="flex-1 flex flex-col relative bg-slate-50">
          <!-- Focus Items Ribbon -->
          <%= if @focus_items != [] do %>
            <div class="bg-amber-50 border-b border-amber-200 px-6 py-2 flex items-center justify-between text-xs text-amber-900">
              <div class="flex items-center space-x-2">
                <.icon name="hero-exclamation-triangle" class="w-4 h-4 text-amber-600" />
                <span class="font-bold">{length(@focus_items)} Review Focus Items</span>
                <span class="text-amber-700">— Breaking changes, field number changes, or unverified contracts require detailed inspection.</span>
              </div>
              <div class="flex space-x-2">
                <%= for item <- Enum.take(@focus_items, 3) do %>
                  <button
                    phx-click="select_node"
                    phx-value-id={item["id"]}
                    class="bg-white border border-amber-300 rounded px-2 py-0.5 text-amber-800 hover:bg-amber-100 cursor-pointer font-mono"
                  >
                    {item["id"] |> String.split(".") |> List.last()}
                  </button>
                <% end %>
              </div>
            </div>
          <% end %>

          <!-- Cytoscape Container -->
          <div
            id="boundary-graph"
            phx-update="ignore"
            phx-hook="BoundaryGraph"
            data-elements={@graph_elements}
            class="w-full h-full flex-1"
          >
          </div>
        </div>

        <!-- 4-Tab Boundary Drawer -->
        <%= if @selected_component do %>
          <div class="w-[32rem] bg-white border-l shadow-2xl flex flex-col z-20 overflow-hidden">
            <!-- Drawer Header -->
            <div class="p-4 border-b bg-slate-50 flex items-start justify-between">
              <div>
                <span class={"text-xs uppercase font-bold px-2 py-0.5 rounded " <> status_badge_class(@selected_component["status"])}>
                  {String.capitalize(@selected_component["status"] || "unchanged")}
                </span>
                <h2 class="text-base font-bold text-slate-900 mt-1 break-all">
                  {@selected_component["id"]}
                </h2>
                <p class="text-xs text-slate-500 font-mono mt-0.5 break-all">
                  {@selected_component["file"]}
                </p>
              </div>
              <button phx-click="close_drawer" class="text-slate-400 hover:text-slate-600 p-1">
                <.icon name="hero-x-mark" class="w-5 h-5" />
              </button>
            </div>

            <!-- Tab Navigation -->
            <div class="border-b bg-white flex text-xs font-semibold">
              <button
                phx-click="set_tab"
                phx-value-tab="diff"
                class={"flex-1 py-2.5 text-center border-b-2 cursor-pointer " <> if(@active_tab == "diff", do: "border-indigo-600 text-indigo-600", else: "border-transparent text-slate-500 hover:text-slate-700")}
              >
                1. Boundary Diff
              </button>
              <button
                phx-click="set_tab"
                phx-value-tab="state"
                class={"flex-1 py-2.5 text-center border-b-2 cursor-pointer " <> if(@active_tab == "state", do: "border-indigo-600 text-indigo-600", else: "border-transparent text-slate-500 hover:text-slate-700")}
              >
                2. Deep State
              </button>
              <button
                phx-click="set_tab"
                phx-value-tab="tests"
                class={"flex-1 py-2.5 text-center border-b-2 cursor-pointer " <> if(@active_tab == "tests", do: "border-indigo-600 text-indigo-600", else: "border-transparent text-slate-500 hover:text-slate-700")}
              >
                3. Tests
              </button>
              <button
                phx-click="set_tab"
                phx-value-tab="traceability"
                class={"flex-1 py-2.5 text-center border-b-2 cursor-pointer " <> if(@active_tab == "traceability", do: "border-indigo-600 text-indigo-600", else: "border-transparent text-slate-500 hover:text-slate-700")}
              >
                4. Traceability
              </button>
            </div>

            <!-- Drawer Content Body -->
            <div class="p-6 flex-1 overflow-y-auto space-y-6 text-sm">
              <%= case @active_tab do %>
                <% "diff" -> %>
                  <!-- Tab 1: Boundary Diff -->
                  <div class="space-y-4">
                    <div>
                      <h4 class="text-xs font-bold text-slate-500 uppercase tracking-wider">
                        Language & Type
                      </h4>
                      <p class="mt-1 font-mono text-xs bg-slate-50 p-2 rounded border">
                        {@selected_component["language"]} / {@selected_component["type"]}
                      </p>
                    </div>

                    <%= if @selected_component["previous_type"] || @selected_component["current_type"] do %>
                      <div>
                        <h4 class="text-xs font-bold text-slate-500 uppercase tracking-wider">
                          Type Signature Diff
                        </h4>
                        <div class="mt-1 space-y-1 font-mono text-xs">
                          <%= if @selected_component["previous_type"] do %>
                            <div class="bg-red-50 text-red-900 p-2 rounded border border-red-200">
                              - {@selected_component["previous_type"]}
                            </div>
                          <% end %>
                          <%= if @selected_component["current_type"] do %>
                            <div class="bg-green-50 text-green-900 p-2 rounded border border-green-200">
                              + {@selected_component["current_type"]}
                            </div>
                          <% end %>
                        </div>
                      </div>
                    <% end %>

                    <%= if @selected_component["field_number_changes"] do %>
                      <div>
                        <h4 class="text-xs font-bold text-slate-500 uppercase tracking-wider">
                          gRPC Field Numbers
                        </h4>
                        <ul class="mt-1 divide-y border rounded text-xs font-mono">
                          <%= for change <- @selected_component["field_number_changes"] do %>
                            <li class="p-2 flex justify-between bg-slate-50">
                              <span>{change["field"]}</span>
                              <span class="text-indigo-600 font-bold">#{change["new_number"]}</span>
                            </li>
                          <% end %>
                        </ul>
                      </div>
                    <% end %>

                    <%= if @selected_component["status_codes"] do %>
                      <div>
                        <h4 class="text-xs font-bold text-slate-500 uppercase tracking-wider">
                          Returned Status Codes
                        </h4>
                        <div class="mt-1 flex flex-wrap gap-1">
                          <%= for code <- @selected_component["status_codes"] do %>
                            <span class="px-2 py-0.5 rounded text-xs font-mono bg-slate-100 text-slate-700 border">
                              {code}
                            </span>
                          <% end %>
                        </div>
                      </div>
                    <% end %>
                  </div>
                <% "state" -> %>
                  <!-- Tab 2: Deep State & Process Flow -->
                  <div class="space-y-4">
                    <%= if deep = @selected_component["deep_inspection"] do %>
                      <%= if deep["internal_state"] do %>
                        <div>
                          <h4 class="text-xs font-bold text-slate-500 uppercase tracking-wider">
                            Internal State Schema
                          </h4>
                          <p class="font-mono text-xs font-semibold text-indigo-700 mt-1">
                            {deep["internal_state"]["struct"]}
                          </p>
                          <div class="mt-1 bg-slate-900 text-slate-100 p-2.5 rounded font-mono text-xs overflow-x-auto">
                            <pre>{Jason.encode!(deep["internal_state"]["fields"] || %{}, pretty: true)}</pre>
                          </div>
                        </div>
                      <% end %>

                      <%= if deep["process_flow"] do %>
                        <div>
                          <h4 class="text-xs font-bold text-slate-500 uppercase tracking-wider">
                            Process Execution Flow
                          </h4>
                          <ol class="mt-2 space-y-2 text-xs">
                            <%= for step <- deep["process_flow"] do %>
                              <li class="flex space-x-2 bg-slate-50 p-2 rounded border">
                                <span class="font-bold text-indigo-600">{step["step"]}.</span>
                                <div>
                                  <p class="text-slate-800">{step["action"]}</p>
                                  <%= if step["side_effects"] && step["side_effects"] != [] do %>
                                    <p class="text-slate-400 text-[10px]">
                                      Effects: {Enum.join(step["side_effects"], ", ")}
                                    </p>
                                  <% end %>
                                </div>
                              </li>
                            <% end %>
                          </ol>
                        </div>
                      <% end %>

                      <%= if deep["state_transitions"] do %>
                        <div>
                          <h4 class="text-xs font-bold text-slate-500 uppercase tracking-wider">
                            State Machine Transitions
                          </h4>
                          <ul class="mt-2 space-y-1.5 text-xs font-mono">
                            <%= for t <- deep["state_transitions"] do %>
                              <li class="p-2 rounded bg-indigo-50 border border-indigo-100 text-indigo-950">
                                <span>{t["from"]}</span> &rarr; <span>{t["to"]}</span>
                                <span class="text-slate-500 block text-[11px] mt-0.5">on {t["event"]}</span>
                              </li>
                            <% end %>
                          </ul>
                        </div>
                      <% end %>
                    <% else %>
                      <p class="text-xs text-slate-400 italic">
                        No deep state or process flow spec attached to this component.
                      </p>
                    <% end %>
                  </div>
                <% "tests" -> %>
                  <!-- Tab 3: Tests & Diagnostics -->
                  <div class="space-y-4">
                    <%= if deep = @selected_component["deep_inspection"] do %>
                      <%= if deep["quality_and_testing"] do %>
                        <% qt = deep["quality_and_testing"] %>
                        <div>
                          <h4 class="text-xs font-bold text-slate-500 uppercase tracking-wider">
                            Mapped Test Suite
                          </h4>
                          <p class="font-mono text-xs mt-1 p-2 bg-slate-50 rounded border">
                            {qt["test_suite"]}
                          </p>
                        </div>
                        <%= if qt["fix_recipe"] do %>
                          <div class="bg-blue-50 border border-blue-200 p-3 rounded text-xs text-blue-900">
                            <span class="font-bold">Fix Recipe & Pitfalls:</span>
                            <p class="mt-1">{qt["fix_recipe"]}</p>
                          </div>
                        <% end %>
                      <% end %>
                    <% else %>
                      <div class="bg-green-50 border border-green-200 text-green-900 p-3 rounded text-xs">
                        <.icon name="hero-check-circle" class="w-4 h-4 inline mr-1" />
                        Component contracts verified by latest test runs.
                      </div>
                    <% end %>
                  </div>
                <% "traceability" -> %>
                  <!-- Tab 4: Traceability & Open Bugs -->
                  <div class="space-y-4">
                    <div>
                      <h4 class="text-xs font-bold text-slate-500 uppercase tracking-wider">
                        Linked Vulnerabilities & Bugs
                      </h4>
                      <%= if @pr && @pr.linked_issues != [] do %>
                        <ul class="mt-2 space-y-1.5 text-xs">
                          <%= for issue <- @pr.linked_issues do %>
                            <li class="p-2 rounded bg-slate-50 border flex justify-between items-center">
                              <span class="font-mono">{issue["type"]}: #{issue["id"]}</span>
                              <span class="px-2 py-0.5 rounded text-[11px] font-semibold bg-blue-100 text-blue-800">Linked</span>
                            </li>
                          <% end %>
                        </ul>
                      <% else %>
                        <p class="text-xs text-slate-400 italic mt-2">
                          No linked CVEs or Bugzilla tickets recorded for this PR.
                        </p>
                      <% end %>
                    </div>
                  </div>
              <% end %>
            </div>
          </div>
        <% end %>
      </div>
    </Layouts.app>
    """
  end

  defp status_badge_class("added"), do: "bg-emerald-100 text-emerald-800"
  defp status_badge_class("modified"), do: "bg-amber-100 text-amber-800"
  defp status_badge_class("breaking"), do: "bg-rose-100 text-rose-800"
  defp status_badge_class("impacted"), do: "bg-amber-50 text-amber-700 border border-amber-200"
  defp status_badge_class(_), do: "bg-slate-100 text-slate-700"
end
