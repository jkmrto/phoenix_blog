defmodule PhoenixBlogWeb.SEO do
  alias PhoenixBlog.Post

  @base_url "https://www.jkmrto.dev"
  @author "Juan Carlos Martinez de la Torre"
  @max_description_length 160

  def base_url, do: @base_url
  def author, do: @author

  def canonical_url(conn), do: @base_url <> "/" <> Enum.join(conn.path_info, "/")

  def post_url(%Post{slug: slug}), do: "#{@base_url}/posts/#{slug}"

  def post_description(%Post{intro: intro}) do
    intro
    |> String.replace(~r/\[([^\]]*)\]\([^)]*\)/, "\\1")
    |> String.replace(["**", "`"], "")
    |> String.trim()
    |> truncate()
  end

  def person do
    %{
      "@context" => "https://schema.org",
      "@type" => "Person",
      "name" => @author,
      "alternateName" => "jkmrto",
      "url" => @base_url <> "/",
      "image" => @base_url <> "/images/perfil.jpeg",
      "jobTitle" => "Senior Backend Engineer",
      "worksFor" => %{"@type" => "Organization", "name" => "Remote"},
      "sameAs" => [
        "https://github.com/jkmrto",
        "https://www.linkedin.com/in/jkmrto",
        "https://twitter.com/jkmrto"
      ]
    }
  end

  def blog_posting(%Post{} = post) do
    %{
      "@context" => "https://schema.org",
      "@type" => "BlogPosting",
      "headline" => post.title,
      "description" => post_description(post),
      "datePublished" => Date.to_iso8601(post.date),
      "url" => post_url(post),
      "author" => %{"@type" => "Person", "name" => @author, "url" => @base_url <> "/"}
    }
  end

  defp truncate(text) do
    if String.length(text) <= @max_description_length do
      text
    else
      text
      |> String.slice(0, @max_description_length - 1)
      |> String.replace(~r/\s+\S*$/, "")
      |> Kernel.<>("…")
    end
  end
end
