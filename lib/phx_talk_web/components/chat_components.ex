defmodule PhxTalkWeb.ChatComponents do
  use Phoenix.Component
  import PhxTalkWeb.CoreComponents

  use Phoenix.VerifiedRoutes,
    endpoint: PhxTalkWeb.Endpoint,
    router: PhxTalkWeb.Router

  @color_palette [
    "text-rose-500",
    "text-emerald-500",
    "text-amber-500",
    "text-cyan-500",
    "text-violet-500",
    "text-sky-500",
    "text-fuchsia-500",
    "text-lime-500",
    "text-indigo-500",
    "text-pink-500"
  ]

  def chat_header(assigns) do
    ~H"""
    <div class="flex flex-col gap-3 border-b border-slate-200/80 bg-gradient-to-r from-indigo-600 via-violet-600 to-fuchsia-500 px-4 py-4 text-white sm:flex-row sm:items-center sm:justify-between sm:px-6">
      <div class="flex items-center gap-3">
        <div class="flex h-10 w-10 items-center justify-center rounded-xl bg-white/15 ring-1 ring-white/25 backdrop-blur">
          <.icon name="hero-chat-bubble-left-right" class="h-6 w-6 text-white" />
        </div>
        <div>
          <h1 class="text-2xl font-bold tracking-tight sm:text-3xl">PhxTalk</h1>
          <p class="text-xs text-indigo-100/90 sm:text-sm">Real-time conversations</p>
        </div>
      </div>
      <.link
        patch={~p"/chat_room/new"}
        class="inline-flex items-center justify-center gap-2 self-start rounded-xl bg-white px-4 py-2 text-sm font-semibold text-indigo-700 shadow-md shadow-indigo-900/10 transition hover:-translate-y-0.5 hover:bg-indigo-50 hover:shadow-lg sm:self-auto"
      >
        <.icon name="hero-plus" class="h-4 w-4" /> New ChatRoom
      </.link>
    </div>
    """
  end

  def chat_rooms(assigns) do
    ~H"""
    <aside class="flex min-h-0 w-[38%] min-w-[150px] max-w-[320px] flex-col border-r border-slate-200 bg-slate-50/80 sm:w-72 md:w-80 md:min-w-80">
      <div class="px-4 pt-4 pb-2">
        <p class="text-xs font-semibold uppercase tracking-[0.18em] text-slate-500">Rooms</p>
      </div>

      <div class="px-3">
        <div class="grid grid-cols-2 gap-1 rounded-xl bg-slate-200/70 p-1">
          <button
            type="button"
            phx-click="switch_tab"
            phx-value-tab="public"
            class={[
              "flex items-center justify-center gap-2 rounded-lg px-3 py-2 text-sm font-medium transition-all duration-200",
              @active_tab == "public" &&
                "bg-white text-indigo-700 shadow-sm ring-1 ring-slate-200",
              @active_tab != "public" && "text-slate-600 hover:text-slate-900"
            ]}
          >
            <.icon name="hero-globe-alt" class="h-4 w-4" />
            <span class="hidden sm:inline">Public</span>
            <span class={[
              "rounded-full px-1.5 py-0.5 text-[10px] font-semibold",
              @active_tab == "public" && "bg-indigo-100 text-indigo-700",
              @active_tab != "public" && "bg-slate-300/70 text-slate-600"
            ]}>
              {length(public(@chat_rooms))}
            </span>
          </button>
          <button
            type="button"
            phx-click="switch_tab"
            phx-value-tab="private"
            class={[
              "flex items-center justify-center gap-2 rounded-lg px-3 py-2 text-sm font-medium transition-all duration-200",
              @active_tab == "private" &&
                "bg-white text-indigo-700 shadow-sm ring-1 ring-slate-200",
              @active_tab != "private" && "text-slate-600 hover:text-slate-900"
            ]}
          >
            <.icon name="hero-lock-closed" class="h-4 w-4" />
            <span class="hidden sm:inline">Private</span>
            <span class={[
              "rounded-full px-1.5 py-0.5 text-[10px] font-semibold",
              @active_tab == "private" && "bg-indigo-100 text-indigo-700",
              @active_tab != "private" && "bg-slate-300/70 text-slate-600"
            ]}>
              {length(private(@current_user, @chat_rooms))}
            </span>
          </button>
        </div>
      </div>

      <div class="mt-3 max-h-56 flex-1 overflow-y-auto px-3 pb-4 md:max-h-none">
        <div class="space-y-1.5">
          <%= if @active_tab == "public" do %>
            {render_room_list(assigns, public(@chat_rooms), "No public rooms yet.")}
          <% else %>
            {render_room_list(
              assigns,
              private(@current_user, @chat_rooms),
              "No private rooms for you yet."
            )}
          <% end %>
        </div>
      </div>
    </aside>
    """
  end

  defp render_room_list(assigns, rooms, empty_message) do
    assigns = assign(assigns, rooms: rooms, empty_message: empty_message)

    ~H"""
    <%= if @rooms == [] do %>
      <div class="rounded-xl border border-dashed border-slate-300 bg-white/60 px-4 py-8 text-center">
        <.icon name="hero-chat-bubble-left-ellipsis" class="mx-auto h-8 w-8 text-slate-300" />
        <p class="mt-2 text-sm text-slate-500">{@empty_message}</p>
      </div>
    <% else %>
      <%= for chat_room <- @rooms do %>
        <% assigns = assign(assigns, :chat_room, chat_room) %>
        {show_chat_rooms(assigns)}
      <% end %>
    <% end %>
    """
  end

  defp show_chat_rooms(assigns) do
    active? = assigns.chat_room.id == assigns.active_chat_room.id
    assigns = assign(assigns, :active?, active?)

    ~H"""
    <div class={[
      "group flex w-full items-center gap-2 rounded-xl px-2 py-2.5 transition-all duration-200 sm:px-3",
      @active? &&
        "bg-indigo-600 text-white shadow-md shadow-indigo-200 ring-1 ring-indigo-500/50",
      !@active? &&
        "bg-white text-slate-700 ring-1 ring-slate-200/80 hover:bg-indigo-50/70 hover:ring-indigo-200"
    ]}>
      <button
        type="button"
        class="flex min-w-0 flex-1 items-center gap-2 text-left sm:gap-3"
        phx-click="change_chatroom"
        phx-value-id={@chat_room.id}
      >
        <div class={[
          "flex h-8 w-8 flex-none items-center justify-center rounded-lg text-xs font-semibold sm:h-9 sm:w-9 sm:text-sm",
          @active? && "bg-white/20 text-white",
          !@active? && "bg-indigo-100 text-indigo-700"
        ]}>
          {room_initial(@chat_room.name)}
        </div>
        <div class="min-w-0 flex-1">
          <p class="truncate text-sm font-semibold">{@chat_room.name}</p>
          <p class={[
            "hidden truncate text-xs sm:block",
            @active? && "text-indigo-100",
            !@active? && "text-slate-500"
          ]}>
            {if(@chat_room.description && @chat_room.description != "",
              do: @chat_room.description,
              else: "No description"
            )}
          </p>
        </div>
      </button>

      <%= if @chat_room.user_id == @current_user.id do %>
        <div class="flex flex-none items-center gap-0.5 sm:gap-1">
          <.link
            patch={~p"/chat_room/edit/#{@chat_room.id}"}
            class={[
              "inline-flex rounded-md p-1.5 transition hover:scale-110",
              @active? && "text-white hover:bg-white/15",
              !@active? && "text-indigo-600 hover:bg-indigo-100"
            ]}
            aria-label="Edit room"
          >
            <.icon name="hero-pencil-square" class="h-4 w-4" />
          </.link>
          <button
            type="button"
            class={[
              "inline-flex rounded-md p-1.5 transition hover:scale-110",
              @active? && "text-rose-100 hover:bg-white/15",
              !@active? && "text-rose-500 hover:bg-rose-50"
            ]}
            phx-click="delete_chatroom"
            phx-value-id={@chat_room.id}
            data-confirm="Are you sure?"
            aria-label="Delete room"
          >
            <.icon name="hero-trash" class="h-4 w-4" />
          </button>
        </div>
      <% end %>
    </div>
    """
  end

  def chat_messages(assigns) do
    ~H"""
    <section class="flex min-h-0 min-w-0 flex-1 flex-col bg-gradient-to-b from-slate-50 to-white">
      <div class="border-b border-slate-200 bg-white/80 px-4 py-3 sm:px-6">
        <div class="flex items-center justify-between gap-3">
          <div class="min-w-0">
            <%= if @active_chat_room do %>
              <div class="flex items-center gap-3">
                <div class="flex h-10 w-10 flex-none items-center justify-center rounded-xl bg-indigo-100 text-indigo-700">
                  <.icon
                    name={if(@active_chat_room.private, do: "hero-lock-closed", else: "hero-hashtag")}
                    class="h-5 w-5"
                  />
                </div>
                <div class="min-w-0">
                  <h2 class="truncate text-base font-semibold text-slate-900">
                    {@active_chat_room.name}
                  </h2>
                  <p class="truncate text-sm text-slate-500">
                    {if(@active_chat_room.description && @active_chat_room.description != "",
                      do: @active_chat_room.description,
                      else: "No description"
                    )}
                  </p>
                </div>
              </div>
            <% else %>
              <div class="flex items-center gap-3">
                <div class="flex h-10 w-10 items-center justify-center rounded-xl bg-slate-100 text-slate-500">
                  <.icon name="hero-chat-bubble-left-right" class="h-5 w-5" />
                </div>
                <div>
                  <h2 class="text-base font-semibold text-slate-900">No room selected</h2>
                  <p class="text-sm text-slate-500">Create or pick a room to get started.</p>
                </div>
              </div>
            <% end %>
          </div>

          <label class="inline-flex flex-none cursor-pointer items-center gap-2 rounded-lg border border-slate-200 bg-white px-3 py-2 text-sm font-medium text-slate-600 shadow-sm transition hover:bg-slate-50 hover:text-slate-900">
            <input
              type="checkbox"
              id="sound-toggle"
              phx-hook="SoundToggle"
              checked
              class="h-4 w-4 rounded border-slate-300 text-indigo-600 focus:ring-indigo-500"
            />
            <span data-sound-label>Message sound</span>
          </label>
        </div>
      </div>

      <div
        id="messages_table"
        class="flex-1 overflow-y-auto px-3 py-3 sm:px-4"
        phx-hook="updateTable"
      >
        <div id="table-div" class="transition-opacity duration-300">
          <%= if @active_chat_room do %>
            <div id="chat_messages" phx-update="stream" phx-hook="FadeIn" class="space-y-2">
              <div
                :for={{id, chat_message} <- @streams.chat_messages}
                id={id}
                class="message-row"
              >
                <% mine? = chat_message.user_id == @current_user.id %>
                <div class={["flex", mine? && "justify-end", !mine? && "justify-start"]}>
                  <div class={[
                    "max-w-[85%] rounded-2xl px-3 py-2 shadow-sm ring-1 sm:max-w-[75%]",
                    mine? && "rounded-br-md bg-indigo-600 text-white ring-indigo-500/40",
                    !mine? && "rounded-bl-md bg-white text-slate-800 ring-slate-200"
                  ]}>
                    <div class="flex items-baseline gap-2">
                      <span class={[
                        "text-xs font-semibold leading-none",
                        mine? && "text-indigo-100",
                        !mine? && get_user_color(@current_user.id, chat_message.user_id)
                      ]}>
                        {if mine?, do: "You", else: chat_message.user.nickname}
                      </span>
                      <span class={[
                        "text-[11px] leading-none",
                        mine? && "text-indigo-200",
                        !mine? && "text-slate-400"
                      ]}>
                        {get_time_chat(chat_message)}
                      </span>
                    </div>
                    <p class={[
                      "mt-3 break-words text-[13px] sm:text-sm",
                      mine? && "text-white",
                      !mine? && "text-slate-700"
                    ]}>
                      {chat_message.message}
                    </p>
                  </div>
                </div>
              </div>
            </div>
          <% else %>
            <div class="flex h-full min-h-[280px] flex-col items-center justify-center py-16 text-center">
              <div class="flex h-16 w-16 items-center justify-center rounded-2xl bg-indigo-50 text-indigo-500">
                <.icon name="hero-chat-bubble-bottom-center-text" class="h-8 w-8" />
              </div>
              <h3 class="mt-4 text-lg font-semibold text-slate-800">Start a conversation</h3>
              <p class="mt-1 max-w-sm text-sm text-slate-500">
                Select a public or private room from the left, or create a new one.
              </p>
            </div>
          <% end %>
        </div>
      </div>
    </section>
    """
  end

  defp get_user_color(id, id), do: "text-indigo-600"

  defp get_user_color(_, user_id) do
    index = :erlang.phash2(user_id, length(@color_palette))
    Enum.at(@color_palette, index)
  end

  defp public(chat_rooms), do: Enum.filter(chat_rooms, fn cr -> not cr.private end)

  defp private(user, chat_rooms) do
    Enum.filter(chat_rooms, fn cr ->
      cr.private and Enum.any?(cr.users, fn u -> u.id == user.id end)
    end)
  end

  defp room_initial(nil), do: "?"
  defp room_initial(""), do: "?"

  defp room_initial(name) do
    name
    |> String.trim()
    |> String.first()
    |> case do
      nil -> "?"
      char -> String.upcase(char)
    end
  end

  defp get_time_chat(chat_message) do
    inserted_at =
      chat_message.inserted_at
      |> DateTime.shift_zone!("America/Argentina/Buenos_Aires")

    today =
      DateTime.now!("America/Argentina/Buenos_Aires")
      |> NaiveDateTime.to_date()

    if NaiveDateTime.to_date(inserted_at) == today do
      Calendar.strftime(inserted_at, "%H:%M")
    else
      if today.year == inserted_at.year,
        do: Calendar.strftime(inserted_at, "%d/%m %H:%M"),
        else: Calendar.strftime(inserted_at, "%d/%m/%Y %H:%M")
    end
  end
end
