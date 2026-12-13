defmodule PhxTalkWeb.UserLoginLive do
  use PhxTalkWeb, :live_view

  def render(assigns) do
    ~H"""
    <div class="mx-auto flex min-h-[calc(100vh-10rem)] max-w-md items-center px-4 py-10 sm:px-6">
      <div class="w-full rounded-2xl border border-slate-200/80 bg-white/90 p-6 shadow-xl shadow-slate-200/50 backdrop-blur sm:p-8">
        <div class="mb-8 text-center">
          <div class="mx-auto mb-4 flex h-14 w-14 items-center justify-center rounded-2xl bg-indigo-100 text-indigo-600">
            <.icon name="hero-chat-bubble-left-right" class="h-7 w-7" />
          </div>
          <h1 class="text-2xl font-bold tracking-tight text-slate-900">Welcome back</h1>
          <p class="mt-2 text-sm text-slate-600">
            Log in to your account to keep chatting.
          </p>
          <p class="mt-2 text-sm text-slate-500">
            Don't have an account?
            <.link
              navigate={~p"/users/register"}
              class="font-semibold text-indigo-600 hover:text-indigo-500 hover:underline"
            >
              Sign up
            </.link>
          </p>
        </div>

        <.simple_form for={@form} id="login_form" action={~p"/users/log_in"} phx-update="ignore">
          <.input field={@form[:email]} type="email" label="Email" required />
          <.input field={@form[:password]} type="password" label="Password" required />

          <:actions>
            <.input field={@form[:remember_me]} type="checkbox" label="Keep me logged in" />
            <.link
              href={~p"/users/reset_password"}
              class="text-sm font-semibold text-indigo-600 hover:text-indigo-500"
            >
              Forgot your password?
            </.link>
          </:actions>
          <:actions>
            <.button phx-disable-with="Logging in..." class="w-full">
              Log in <span aria-hidden="true">→</span>
            </.button>
          </:actions>
        </.simple_form>
      </div>
    </div>
    """
  end

  def mount(_params, _session, socket) do
    email = Phoenix.Flash.get(socket.assigns.flash, :email)
    form = to_form(%{"email" => email}, as: "user")
    {:ok, assign(socket, form: form), temporary_assigns: [form: form]}
  end
end
