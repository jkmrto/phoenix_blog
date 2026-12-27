defmodule PhoenixBlog.Crawler do
  posts_paths = Path.wildcard("priv/posts/*.md")

  posts =
    for post_path <- posts_paths do
      @external_resource Path.relative_to_cwd(post_path)
      PhoenixBlog.Post.parse(post_path)
    end

  @posts Enum.sort_by(posts, & &1.date, {:desc, Date})

  def list_posts() do
    @posts
  end

  def list_by_topic() do
    posts_by_topic = Enum.group_by(@posts, & &1.props["topic"])

    @posts
    |> Enum.map(& &1.props["topic"])
    |> Enum.uniq()
    |> Enum.map(&{&1, posts_by_topic[&1]})
  end
end
