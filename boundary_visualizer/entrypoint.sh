#!/bin/sh
set -e

# Run pending Ecto database migrations using release evaluation
echo "Running database migrations..."
/app/bin/boundary_visualizer eval "BoundaryVisualizer.ReleaseTasks.migrate()"

echo "Starting Boundary Visualizer..."
exec /app/bin/boundary_visualizer "$@"
