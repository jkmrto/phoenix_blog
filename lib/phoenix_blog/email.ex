defmodule PhoenixBlog.Mailer do
  use Swoosh.Mailer,
    otp_app: :phoenix_blog
end

defmodule PhoenixBlog.Email do
  import Swoosh.Email

  def email(name, subject, email, message) do
    domain = Application.fetch_env!(:phoenix_blog, PhoenixBlog.Mailer)[:domain]

    new()
    |> from({"jkmrto.dev", "blog@#{domain}"})
    |> to("jkmrto@gmail.com")
    |> subject(subject)
    |> text_body("[" <> email <> "] " <> name <> "\n\n" <> message)
    |> PhoenixBlog.Mailer.deliver()
  end
end
