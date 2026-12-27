defmodule PhoenixBlogWeb.SEOTest do
  use PhoenixBlogWeb.ConnCase, async: true

  alias PhoenixBlogWeb.SEO

  @name "Juan Carlos Martinez de la Torre"

  test "landing identifies the author", %{conn: conn} do
    html = conn |> get("/") |> html_response(200)

    assert html =~ "<title>#{@name} - Senior Backend Engineer</title>"
    assert html =~ ~r/<h1>[^<]*#{@name}/
    assert html =~ ~s(<link rel="canonical" href="https://www.jkmrto.dev/">)
    assert html =~ ~s(<meta name="description")
    assert %{"@type" => "Person", "name" => @name} = json_ld(html)
  end

  test "resume has the name as h1 and in the title", %{conn: conn} do
    html = conn |> get("/resume") |> html_response(200)

    assert html =~ "<title>Resume - #{@name}</title>"
    assert html =~ ~s(<h1 id="resume-name">#{@name}</h1>)
    assert html =~ ~s(<link rel="canonical" href="https://www.jkmrto.dev/resume">)
  end

  test "every post has a byline, description and structured data", %{conn: conn} do
    for post <- PhoenixBlog.Crawler.list_posts() do
      html = conn |> get("/posts/#{post.slug}?utm_source=x") |> html_response(200)
      description = SEO.post_description(post)

      assert html =~ ~s(<a href="/" rel="author">#{@name}</a>)
      assert html =~ ~s(<link rel="canonical" href="#{SEO.post_url(post)}">)
      assert String.length(description) in 1..160
      refute description =~ "]("
      assert %{"@type" => "BlogPosting", "headline" => headline} = json_ld(html)
      assert headline == post.title
    end
  end

  test "sitemap lists pages and posts", %{conn: conn} do
    conn = get(conn, "/sitemap.xml")
    xml = response(conn, 200)

    assert response_content_type(conn, :xml)
    assert xml =~ "<loc>https://www.jkmrto.dev/</loc>"

    for post <- PhoenixBlog.Crawler.list_posts() do
      assert xml =~ "<loc>#{SEO.post_url(post)}</loc>"
    end
  end

  describe "canonical host" do
    test "redirects the apex domain keeping path and query", %{conn: conn} do
      conn = get(%{conn | host: "jkmrto.dev"}, "/posts?a=1")
      assert redirected_to(conn, 301) == "https://www.jkmrto.dev/posts?a=1"
    end

    test "redirects plain http visits", %{conn: conn} do
      conn = conn |> visit("http") |> get("/resume")
      assert redirected_to(conn, 301) == "https://www.jkmrto.dev/resume"
    end

    test "does not redirect https visits, even if the proxy hop is http", %{conn: conn} do
      conn = conn |> visit("https") |> put_req_header("x-forwarded-proto", "http") |> get("/")
      assert html_response(conn, 200)
    end

    test "does not redirect other hosts", %{conn: conn} do
      assert %{conn | host: "localhost"} |> get("/") |> html_response(200)
    end
  end

  defp visit(conn, scheme) do
    put_req_header(%{conn | host: "www.jkmrto.dev"}, "cf-visitor", ~s({"scheme":"#{scheme}"}))
  end

  defp json_ld(html) do
    [_, json] = Regex.run(~r/<script type="application\/ld\+json">(.*?)<\/script>/s, html)
    Jason.decode!(json)
  end
end
