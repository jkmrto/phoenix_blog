defmodule PhoenixBlogWeb.Plugs.CanonicalHost do
  @moduledoc """
  Redirects the apex domain and plain HTTP visits to https://www.jkmrto.dev.

  Cloudflare terminates TLS and talks to Fly over HTTP, so `conn.scheme` and
  `x-forwarded-proto` are always "http" here. Only `cf-visitor` carries the
  scheme used by the visitor; relying on the others causes a redirect loop.
  """

  import Plug.Conn

  alias PhoenixBlogWeb.SEO

  def init(opts), do: opts

  def call(conn, _opts) do
    if conn.host == "jkmrto.dev" or plain_http_visit?(conn) do
      conn
      |> put_resp_header("location", SEO.base_url() <> request_target(conn))
      |> send_resp(:moved_permanently, "")
      |> halt()
    else
      conn
    end
  end

  defp plain_http_visit?(%{host: "www.jkmrto.dev"} = conn) do
    get_req_header(conn, "cf-visitor") == [~s({"scheme":"http"})]
  end

  defp plain_http_visit?(_conn), do: false

  defp request_target(%{query_string: ""} = conn), do: conn.request_path
  defp request_target(conn), do: conn.request_path <> "?" <> conn.query_string
end
