defmodule PhoenixBlogWeb.ContactController do
  use PhoenixBlogWeb, :controller

  alias Recaptcha

  def index(conn, _) do
    conn
    |> assign(:title, "Contact")
    |> render("index.html")
  end

  require Logger

  def create(conn, %{"g-recaptcha-response" => captcha} = params) when captcha != "" do
    with {:ok, _response} <- Recaptcha.verify(captcha),
         {:ok, _info} <-
           PhoenixBlog.Email.email(
             params["name"],
             params["subject"],
             params["email"],
             params["message"]
           ) do
      conn
      |> put_flash(:info, "Email sent. Thanks for reaching out!")
      |> redirect(to: Routes.contact_path(conn, :index))
    else
      {:error, errors} ->
        Logger.error("#{inspect(errors)}")

        conn
        |> put_flash(
          :error,
          "Your message could not be sent. Please email me at jkmrto@gmail.com instead."
        )
        |> render_index()
    end
  end

  def create(conn, _) do
    conn
    |> put_flash(
      :error,
      "Please complete the captcha. If it doesn't appear, try disabling your ad blocker or email me at jkmrto@gmail.com."
    )
    |> render_index()
  end

  defp render_index(conn) do
    conn
    |> assign(:title, "Contact")
    |> render("index.html")
  end
end
