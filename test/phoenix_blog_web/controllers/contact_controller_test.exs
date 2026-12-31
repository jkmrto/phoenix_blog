defmodule PhoenixBlogWeb.ContactControllerTest do
  use PhoenixBlogWeb.ConnCase

  @message %{
    "name" => "Ana",
    "email" => "ana@example.com",
    "subject" => "Hello",
    "message" => "A long message"
  }

  test "asks for the captcha when it is missing or empty, keeping the message", %{conn: conn} do
    for params <- [@message, Map.put(@message, "g-recaptcha-response", "")] do
      html = conn |> post("/contact", params) |> html_response(200)

      assert html =~ "Please complete the captcha"
      assert html =~ "A long message"
    end
  end
end
