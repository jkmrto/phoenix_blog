defmodule PhoenixBlogWeb.ContactControllerTest do
  use PhoenixBlogWeb.ConnCase

  import Swoosh.TestAssertions

  @message %{
    "name" => "Ana",
    "email" => "ana@example.com",
    "subject" => "Hello",
    "message" => "A long message"
  }

  defp message(seconds_ago, extra \\ %{}) do
    opened_at = System.system_time(:second) - seconds_ago

    token =
      Phoenix.Token.sign(PhoenixBlogWeb.Endpoint, "contact form", opened_at, signed_at: opened_at)

    @message |> Map.put("form_token", token) |> Map.merge(extra)
  end

  test "the form includes the token and the hidden field", %{conn: conn} do
    html = conn |> get("/contact") |> html_response(200)

    assert html =~ ~r/name="form_token" value="[^"]+"/
    assert html =~ ~s(name="website")
    refute html =~ "recaptcha"
  end

  test "sends a normal message", %{conn: conn} do
    conn = post(conn, "/contact", message(10))

    assert redirected_to(conn) == "/contact"

    assert_email_sent(fn email ->
      assert email.subject == "Hello"
      assert email.text_body =~ "ana@example.com"
      assert email.text_body =~ "A long message"
    end)
  end

  test "rejects a message with the hidden field filled in", %{conn: conn} do
    html =
      conn |> post("/contact", message(10, %{"website" => "http://spam"})) |> html_response(200)

    assert html =~ "could not be sent"
    assert_no_email_sent()
  end

  test "asks to retry when sent too fast or too late, keeping the message", %{conn: conn} do
    for seconds_ago <- [0, 25 * 60 * 60] do
      html = conn |> post("/contact", message(seconds_ago)) |> html_response(200)

      assert html =~ "press Send again"
      assert html =~ "A long message"
    end

    assert_no_email_sent()
  end

  test "rejects a missing or forged token", %{conn: conn} do
    for extra <- [%{"form_token" => nil}, %{"form_token" => "forged"}] do
      html = conn |> post("/contact", message(10, extra)) |> html_response(200)
      assert html =~ "could not be sent"
    end

    assert_no_email_sent()
  end
end
