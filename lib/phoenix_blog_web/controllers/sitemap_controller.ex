defmodule PhoenixBlogWeb.SitemapController do
  use PhoenixBlogWeb, :controller

  alias PhoenixBlogWeb.SEO

  def index(conn, _) do
    pages = for path <- ["/", "/resume", "/posts", "/contact"], do: SEO.base_url() <> path
    posts = Enum.map(PhoenixBlog.Crawler.list_posts(), &SEO.post_url/1)

    conn
    |> put_resp_content_type("application/xml")
    |> send_resp(200, sitemap(pages ++ posts))
  end

  defp sitemap(urls) do
    """
    <?xml version="1.0" encoding="UTF-8"?>
    <urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
    #{Enum.map_join(urls, "\n", &"  <url><loc>#{Plug.HTML.html_escape(&1)}</loc></url>")}
    </urlset>
    """
  end
end
