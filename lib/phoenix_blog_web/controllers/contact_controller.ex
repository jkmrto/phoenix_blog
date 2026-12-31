defmodule PhoenixBlogWeb.ContactController do
  use PhoenixBlogWeb, :controller

  require Logger

  @token_salt "contact form"
  @min_seconds 3
  @max_seconds 24 * 60 * 60

  def index(conn, _), do: render_index(conn)

  def create(conn, params) do
    with :ok <- check_honeypot(params["website"]),
         :ok <- check_timing(conn, params["form_token"]),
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
      {:error, reason} when reason in [:too_fast, :expired] ->
        Logger.info("Contact form rejected: #{reason}")

        conn
        |> put_flash(:error, "Please wait a few seconds and press Send again.")
        |> render_index()

      {:error, reason} ->
        Logger.error("Contact form failed: #{inspect(reason)}")

        conn
        |> put_flash(
          :error,
          "Your message could not be sent. Please email me at jkmrto@gmail.com instead."
        )
        |> render_index()
    end
  end

  defp check_honeypot(value) when value in [nil, ""], do: :ok
  defp check_honeypot(_), do: {:error, :honeypot}

  defp check_timing(conn, token) do
    case Phoenix.Token.verify(conn, @token_salt, token, max_age: @max_seconds) do
      {:ok, opened_at} ->
        if System.system_time(:second) - opened_at >= @min_seconds,
          do: :ok,
          else: {:error, :too_fast}

      {:error, :expired} ->
        {:error, :expired}

      {:error, _} ->
        {:error, :invalid_token}
    end
  end

  defp render_index(conn) do
    conn
    |> assign(:title, "Contact")
    |> assign(
      :form_token,
      Phoenix.Token.sign(conn, @token_salt, System.system_time(:second))
    )
    |> render("index.html")
  end
end
