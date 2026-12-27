defmodule PhoenixBlogWeb.LandingController do
  use PhoenixBlogWeb, :controller

  alias PhoenixBlogWeb.SEO

  def index(conn, _) do
    conn
    |> assign(:title, "Landing")
    |> assign(:page_title, "#{SEO.author()} - Senior Backend Engineer")
    |> assign(
      :description,
      "Personal site and blog of #{SEO.author()}, senior backend engineer working with Elixir and Go."
    )
    |> assign(:json_ld, SEO.person())
    |> assign(:latest_posts, Enum.take(PhoenixBlog.Crawler.list_posts(), 3))
    |> render("index.html")
  end
end
