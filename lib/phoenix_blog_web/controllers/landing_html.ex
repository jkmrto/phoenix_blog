defmodule PhoenixBlogWeb.LandingHTML do
  use Phoenix.Component
  use PhoenixHTMLHelpers

  alias PhoenixBlogWeb.Router.Helpers, as: Routes

  def index(assigns) do
    ~H"""
    <div id="landing" class="index-page d-flex flex-column">
      <div class="d-flex flex-column m-auto" style="max-width: 650px;">
        <div class="d-flex flex-wrap">
          <div class="text-wrap">
            <h1>Hi, I'm Juan Carlos Martinez de la Torre</h1>
            <p class="landing-role">Senior Backend Engineer · Elixir &amp; Go</p>
            <p>
              I've been building backend systems for more than 10 years, mostly in Elixir. I currently work in the billing area at
              <.company
                name="Remote"
                description="Global HR, payroll and hiring platform"
                url="https://remote.com/"
              />, as one of the main contributors in a fintech department where correctness and stability are a must.
            </p>
            <p>
              Before that, I led the DevOps area and a team of three developers at
              <.company
                name="Equalture"
                description="Game-based assessments for bias-free hiring"
                url="https://www.equalture.com/"
              />, and built a routing platform in Go at
              <.company
                name="Paack"
                description="Parcel delivery and logistics for businesses"
                url="https://paack.co/"
              />.
            </p>
          </div>
          <div class="image-wrap ms-5">
            <div class="d-flex my-4">
              <img
                src="/images/avatar.svg"
                alt="Anime-style drawing of Juan Carlos at a mountain lake"
                width="160"
                height="160"
                style="border-radius: 25%"
              />
            </div>
          </div>
        </div>

        <div class="landing-actions">
          <.link
            href={Routes.post_path(PhoenixBlogWeb.Endpoint, :index)}
            class="landing-button landing-button-primary"
          >
            Read the posts
          </.link>
          <.link href={Routes.resume_path(PhoenixBlogWeb.Endpoint, :index)} class="landing-button">
            See my resume
          </.link>
          <.link href={Routes.contact_path(PhoenixBlogWeb.Endpoint, :index)} class="landing-button">
            Get in touch
          </.link>
        </div>

        <h2 class="landing-topics-title">Posts by topic</h2>
        <p>
          Notes on things I learn along the way: testing in Elixir, OTP, backend infrastructure, Vim and Git.
        </p>
        <details :for={{topic, posts} <- @topics} class="landing-topic">
          <summary>
            <i class={["fas", topic_icon(topic), "landing-topic-icon"]} aria-hidden="true"></i>
            <h3>{topic}</h3>
            <span class="landing-topic-count">{length(posts)}</span>
          </summary>
          <ul>
            <li :for={post <- posts}>
              <.link href={Routes.post_path(PhoenixBlogWeb.Endpoint, :show, post.slug)}>
                {post.title}
              </.link>
            </li>
          </ul>
        </details>

        <div id="resume-summary-contact">
          <a href="https://www.github.com/jkmrto" aria-label="GitHub">
            <i class="fab fa-github resume-icon" aria-hidden="true"></i>
          </a>
          <a href="https://www.linkedin.com/in/jkmrto" aria-label="LinkedIn">
            <i class="fab fa-linkedin resume-icon" aria-hidden="true"></i>
          </a>
          <a href="https://twitter.com/jkmrto" aria-label="Twitter">
            <i class="fab fa-twitter resume-icon" aria-hidden="true"></i>
          </a>
        </div>
      </div>
    </div>
    """
  end

  attr :name, :string, required: true
  attr :description, :string, required: true
  attr :url, :string, required: true

  defp company(assigns) do
    ~H"""
    <span class="company"><span
      class="company-name"
      role="button"
      tabindex="0"
      aria-describedby={"company-#{@name}"}
    >{@name}</span><span class="company-tooltip"><span class="company-tooltip-box"><span id={"company-#{@name}"}>{@description}</span><a
      href={@url}
      target="_blank"
      rel="noopener"
    >Visit {@name}</a></span></span></span>
    """
  end

  defp topic_icon("Testing in Elixir"), do: "fa-robot"
  defp topic_icon("Backend & infrastructure"), do: "fa-server"
  defp topic_icon("Vim & Git"), do: "fa-code-branch"
  defp topic_icon("Elixir & OTP"), do: "fa-tint"
  defp topic_icon(_topic), do: "fa-file-alt"
end
