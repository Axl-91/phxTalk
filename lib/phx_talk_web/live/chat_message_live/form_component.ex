defmodule PhxTalkWeb.ChatMessageLive.FormComponent do
  use PhxTalkWeb, :live_component

  alias PhxTalk.ChatMessages

  @impl true
  def render(assigns) do
    ~H"""
    <div>
      <.chat_form for={@form} id="message-form" phx-target={@myself} phx-submit="save">
        <.input
          id="input-chat"
          field={@form[:message]}
          type="text"
          value=""
          disabled={!assigns.active_chat_room}
          placeholder={
            if @active_chat_room,
              do: "Write a message...",
              else: "Select a room to start writing..."
          }
          phx-hook="updateText"
          autocomplete="off"
        />
        <:actions>
          <.button
            disabled={!assigns.active_chat_room}
            class="w-full sm:w-auto"
          >
            <.icon name="hero-paper-airplane" class="h-4 w-4" /> Send
          </.button>
        </:actions>
      </.chat_form>
    </div>
    """
  end

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn ->
       to_form(ChatMessages.change_chat_message(%ChatMessages.ChatMessage{}))
     end)}
  end

  @impl true
  def handle_event("validate", %{"chat_message" => message_params}, socket) do
    changeset =
      %ChatMessages.ChatMessage{}
      |> ChatMessages.change_chat_message(message_params)
      |> Map.put(:action, nil)

    {:noreply, assign(socket, form: to_form(changeset))}
  end

  @impl true
  def handle_event("save", %{"chat_message" => message_params}, socket) do
    message_text = message_params |> Map.get("message", "") |> to_string() |> String.trim()

    if message_text == "" or is_nil(socket.assigns.active_chat_room) do
      {:noreply,
       assign(socket, :form, to_form(ChatMessages.change_chat_message(%ChatMessages.ChatMessage{})))}
    else
      user = socket.assigns.current_user
      chat_room = socket.assigns.active_chat_room

      case ChatMessages.create_chat_message(user, chat_room, message_params) do
        {:ok, message} ->
          message = message |> PhxTalk.Repo.preload(:user)

          PhxTalkWeb.Endpoint.broadcast("chat_room", "new_message", message)

          {:noreply,
           socket
           |> push_event("clear-text", %{})
           |> assign(:form, to_form(ChatMessages.change_chat_message(%ChatMessages.ChatMessage{})))}

        {:error, %Ecto.Changeset{}} ->
          {:noreply,
           assign(
             socket,
             :form,
             to_form(ChatMessages.change_chat_message(%ChatMessages.ChatMessage{}))
           )}
      end
    end
  end
end
