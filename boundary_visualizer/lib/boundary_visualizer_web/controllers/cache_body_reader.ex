defmodule BoundaryVisualizerWeb.CacheBodyReader do
  @moduledoc """
  Caches the raw request body into `conn.private[:raw_body]` for cryptographic signature verification (e.g. GitHub Webhooks).
  """

  def read_body(conn, opts) do
    {:ok, body, conn} = Plug.Conn.read_body(conn, opts)
    conn = Plug.Conn.put_private(conn, :raw_body, body)
    {:ok, body, conn}
  end
end
