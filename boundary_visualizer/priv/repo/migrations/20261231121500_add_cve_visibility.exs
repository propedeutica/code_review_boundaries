defmodule BoundaryVisualizer.Repo.Migrations.AddCveVisibility do
  use Ecto.Migration

  def up do
    execute """
    ALTER TABLE cve_entries
    ADD COLUMN IF NOT EXISTS visibility varchar(255) NOT NULL DEFAULT 'public'
    """
  end

  def down do
    execute "ALTER TABLE cve_entries DROP COLUMN IF EXISTS visibility"
  end
end
