import cytoscape from "cytoscape";
import dagre from "cytoscape-dagre";

// Register the dagre layout extension
cytoscape.use(dagre);

export const BoundaryGraph = {
  mounted() {
    this.cy = cytoscape({
      container: this.el,
      elements: JSON.parse(this.el.dataset.elements || "[]"),
      style: [
        {
          selector: 'node',
          style: {
            'label': 'data(label)',
            'text-valign': 'center',
            'text-halign': 'center',
            'font-size': '11px',
            'font-weight': '500',
            'width': 'label',
            'height': 'label',
            'padding': '12px',
            'shape': 'round-rectangle',
            'background-color': '#f8fafc',
            'color': '#0f172a',
            'border-width': '2px',
            'border-color': '#94a3b8'
          }
        },
        {
          selector: 'node[status="added"]',
          style: { 'background-color': '#ecfdf5', 'border-color': '#10b981' } // emerald
        },
        {
          selector: 'node[status="modified"]',
          style: { 'background-color': '#fefce8', 'border-color': '#f59e0b' } // amber solid
        },
        {
          selector: 'node[status="breaking"]',
          style: { 'background-color': '#fef2f2', 'border-color': '#ef4444', 'border-width': '3px' } // red
        },
        {
          selector: 'node[status="impacted"]',
          style: { 'background-color': '#fffbeb', 'border-color': '#d97706', 'border-style': 'dashed', 'border-width': '2px' } // amber dashed
        },
        {
          selector: 'node[status="unchanged"]',
          style: { 'background-color': '#f1f5f9', 'border-color': '#cbd5e1', 'color': '#64748b' } // dimmed slate
        },
        {
          selector: 'edge',
          style: {
            'width': 2,
            'line-color': '#94a3b8',
            'target-arrow-color': '#94a3b8',
            'target-arrow-shape': 'triangle',
            'curve-style': 'bezier'
          }
        }
      ],
      layout: {
        name: 'dagre',
        rankDir: 'LR',
        nodeSep: 50,
        rankSep: 100
      }
    });

    // Handle node clicks and push event back to LiveView
    this.cy.on('tap', 'node', (evt) => {
      let node = evt.target;
      this.pushEvent("select_node", { id: node.id() });
    });

    const updateElements = (data) => {
      if (data && data.elements) {
        this.cy.json({ elements: data.elements });
        this.cy.layout({ name: 'dagre', rankDir: 'LR' }).run();
      }
    };

    this.handleEvent("update_graph", updateElements);
    this.handleEvent("graph_updated", updateElements);
  },

  updated() {
    if (this.el.dataset.elements) {
      this.cy.json({ elements: JSON.parse(this.el.dataset.elements) });
      this.cy.layout({ name: 'dagre', rankDir: 'LR' }).run();
    }
  },

  destroyed() {
    if (this.cy) {
      this.cy.destroy();
    }
  }
};
