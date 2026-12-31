import cytoscape from "cytoscape";
import dagre from "cytoscape-dagre";

// Register the dagre layout extension
cytoscape.use(dagre);

export const BoundaryGraph = {
  mounted() {
    this.cy = cytoscape({
      container: this.el,
      elements: JSON.parse(this.el.dataset.elements),
      style: [
        {
          selector: 'node',
          style: {
            'label': 'data(label)',
            'text-valign': 'center',
            'text-halign': 'center',
            'font-size': '10px',
            'width': 'label',
            'height': 'label',
            'padding': '10px',
            'shape': 'round-rectangle',
            'background-color': '#e2e8f0', // slate-200
            'color': '#1e293b', // slate-800
            'border-width': '2px',
            'border-color': '#94a3b8' // slate-400
          }
        },
        {
          selector: 'node[status="added"]',
          style: { 'background-color': '#dcfce7', 'border-color': '#22c55e' } // green
        },
        {
          selector: 'node[status="modified"]',
          style: { 'background-color': '#fef9c3', 'border-color': '#eab308' } // yellow
        },
        {
          selector: 'node[status="breaking"]',
          style: { 'background-color': '#fee2e2', 'border-color': '#ef4444' } // red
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

    // Handle LiveView pushing updated graph data
    this.handleEvent("update_graph", (data) => {
      this.cy.json({ elements: data.elements });
      this.cy.layout({ name: 'dagre', rankDir: 'LR' }).run();
    });
  },

  updated() {
    // If the data attribute updates via normal DOM diffing
    this.cy.json({ elements: JSON.parse(this.el.dataset.elements) });
    this.cy.layout({ name: 'dagre', rankDir: 'LR' }).run();
  },

  destroyed() {
    if (this.cy) {
      this.cy.destroy();
    }
  }
};
