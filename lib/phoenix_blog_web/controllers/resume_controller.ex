defmodule PhoenixBlogWeb.ResumeController do
  use PhoenixBlogWeb, :controller

  alias PhoenixBlogWeb.SEO

  def index(conn, _) do
    conn
    |> assign(:title, "Resume")
    |> assign(
      :description,
      "Resume of #{SEO.author()}, senior backend engineer with more than 10 years of experience, mainly in Elixir and Go."
    )
    |> assign(:json_ld, SEO.person())
    |> render("index.html")
  end
end
