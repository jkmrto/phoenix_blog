defmodule PhoenixBlogWeb.PageControllerTest do
  use PhoenixBlogWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, "/")
    html = html_response(conn, 200)
    assert html =~ "Hi, I'm Juan Carlos"
    assert html =~ "Posts by topic"
    assert html =~ ~s(href="https://www.equalture.com/")
    assert html =~ ~s(href="https://paack.co/")
    assert html =~ ~s(href="https://remote.com/")

    for post <- PhoenixBlog.Crawler.list_posts() do
      assert is_binary(post.props["topic"])
      assert html =~ ~s(href="/posts/#{post.slug}")
    end
  end
end
