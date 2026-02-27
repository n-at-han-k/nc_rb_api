module Nc
  class TalkApi < OcsApi
    def self.openapi_spec_file
      File.expand_path('../../openapi/spreed.json', __dir__)
    end

    # --- Conversations ---

    # GET /ocs/v2.php/apps/spreed/api/v4/room
    def get_conversations
      ocs_get('/ocs/v2.php/apps/spreed/api/v4/room')
    end

    # GET /ocs/v2.php/apps/spreed/api/v4/room/{token}
    def get_conversation(token)
      ocs_get("/ocs/v2.php/apps/spreed/api/v4/room/#{token}")
    end

    # POST /ocs/v2.php/apps/spreed/api/v4/room
    # room_type: 1=one-to-one, 2=group, 3=public, 4=changelog
    def create_conversation(room_type:, invite: nil, room_name: nil, source: nil, object_type: nil, object_id: nil)
      body = { roomType: room_type }
      body[:invite] = invite if invite
      body[:roomName] = room_name if room_name
      body[:source] = source if source
      body[:objectType] = object_type if object_type
      body[:objectId] = object_id if object_id
      ocs_post('/ocs/v2.php/apps/spreed/api/v4/room', body: body)
    end

    # PUT /ocs/v2.php/apps/spreed/api/v4/room/{token}
    def rename_conversation(token, room_name)
      ocs_put("/ocs/v2.php/apps/spreed/api/v4/room/#{token}", body: { roomName: room_name })
    end

    # PUT /ocs/v2.php/apps/spreed/api/v4/room/{token}/description
    def set_description(token, description)
      ocs_put("/ocs/v2.php/apps/spreed/api/v4/room/#{token}/description", body: { description: description })
    end

    # DELETE /ocs/v2.php/apps/spreed/api/v4/room/{token}
    def delete_conversation(token)
      ocs_delete("/ocs/v2.php/apps/spreed/api/v4/room/#{token}")
    end

    # POST /ocs/v2.php/apps/spreed/api/v4/room/{token}/favorite
    def set_favorite(token)
      ocs_post("/ocs/v2.php/apps/spreed/api/v4/room/#{token}/favorite")
    end

    # DELETE /ocs/v2.php/apps/spreed/api/v4/room/{token}/favorite
    def unset_favorite(token)
      ocs_delete("/ocs/v2.php/apps/spreed/api/v4/room/#{token}/favorite")
    end

    # PUT /ocs/v2.php/apps/spreed/api/v4/room/{token}/password
    def set_password(token, password)
      ocs_put("/ocs/v2.php/apps/spreed/api/v4/room/#{token}/password", body: { password: password })
    end

    # PUT /ocs/v2.php/apps/spreed/api/v4/room/{token}/read-only
    def set_readonly(token, state)
      ocs_put("/ocs/v2.php/apps/spreed/api/v4/room/#{token}/read-only", body: { state: state })
    end

    # POST /ocs/v2.php/apps/spreed/api/v4/room/{token}/public
    def make_public(token)
      ocs_post("/ocs/v2.php/apps/spreed/api/v4/room/#{token}/public")
    end

    # DELETE /ocs/v2.php/apps/spreed/api/v4/room/{token}/public
    def make_private(token)
      ocs_delete("/ocs/v2.php/apps/spreed/api/v4/room/#{token}/public")
    end

    # POST /ocs/v2.php/apps/spreed/api/v4/room/{token}/notify
    def set_notification_level(token, level)
      ocs_post("/ocs/v2.php/apps/spreed/api/v4/room/#{token}/notify", body: { level: level })
    end

    # --- Participants ---

    # GET /ocs/v2.php/apps/spreed/api/v4/room/{token}/participants
    def list_participants(token)
      ocs_get("/ocs/v2.php/apps/spreed/api/v4/room/#{token}/participants")
    end

    # DELETE /ocs/v2.php/apps/spreed/api/v4/room/{token}/participants/self
    def leave_conversation(token)
      ocs_delete("/ocs/v2.php/apps/spreed/api/v4/room/#{token}/participants/self")
    end

    # --- Chat ---

    # POST /ocs/v2.php/apps/spreed/api/v1/chat/{token}
    def send_message(token, message:, reply_to: nil, reference_id: nil, silent: nil)
      body = { message: message }
      body[:replyTo] = reply_to if reply_to
      body[:referenceId] = reference_id if reference_id
      body[:silent] = silent unless silent.nil?
      ocs_post("/ocs/v2.php/apps/spreed/api/v1/chat/#{token}", body: body)
    end

    # GET /ocs/v2.php/apps/spreed/api/v1/chat/{token}
    def receive_messages(token, look_into_future: 0, limit: 100, last_known_message_id: nil, timeout: nil,
                         include_last_known: nil)
      params = { lookIntoFuture: look_into_future, limit: limit }
      params[:lastKnownMessageId] = last_known_message_id if last_known_message_id
      params[:timeout] = timeout if timeout
      params[:includeLastKnown] = include_last_known unless include_last_known.nil?
      ocs_get("/ocs/v2.php/apps/spreed/api/v1/chat/#{token}", params: params)
    end

    # DELETE /ocs/v2.php/apps/spreed/api/v1/chat/{token}/{message_id}
    def delete_message(token, message_id)
      ocs_delete("/ocs/v2.php/apps/spreed/api/v1/chat/#{token}/#{message_id}")
    end

    # --- Reactions ---

    # POST /ocs/v2.php/apps/spreed/api/v1/reaction/{token}/{message_id}
    def react_to_message(token, message_id, reaction)
      ocs_post("/ocs/v2.php/apps/spreed/api/v1/reaction/#{token}/#{message_id}", body: { reaction: reaction })
    end

    # DELETE /ocs/v2.php/apps/spreed/api/v1/reaction/{token}/{message_id}
    def delete_reaction(token, message_id, reaction)
      ocs_delete("/ocs/v2.php/apps/spreed/api/v1/reaction/#{token}/#{message_id}", params: { reaction: reaction })
    end

    # GET /ocs/v2.php/apps/spreed/api/v1/reaction/{token}/{message_id}
    def get_reactions(token, message_id, reaction: nil)
      params = {}
      params[:reaction] = reaction if reaction
      ocs_get("/ocs/v2.php/apps/spreed/api/v1/reaction/#{token}/#{message_id}", params: params)
    end

    # --- File sharing in chat ---

    # POST /ocs/v1.php/apps/files_sharing/api/v1/shares
    def send_file(token, path:, reference_id: nil)
      body = { path: path, shareType: 10, shareWith: token }
      body[:referenceId] = reference_id if reference_id
      ocs_post('/ocs/v1.php/apps/files_sharing/api/v1/shares', body: body)
    end

    # --- Bots ---

    # GET /ocs/v2.php/apps/spreed/api/v1/bot/admin
    def list_bots
      ocs_get('/ocs/v2.php/apps/spreed/api/v1/bot/admin')
    end

    # GET /ocs/v2.php/apps/spreed/api/v1/bot/{token}
    def conversation_list_bots(token)
      ocs_get("/ocs/v2.php/apps/spreed/api/v1/bot/#{token}")
    end

    # POST /ocs/v2.php/apps/spreed/api/v1/bot/{token}/{bot_id}
    def enable_bot(token, bot_id)
      ocs_post("/ocs/v2.php/apps/spreed/api/v1/bot/#{token}/#{bot_id}")
    end

    # DELETE /ocs/v2.php/apps/spreed/api/v1/bot/{token}/{bot_id}
    def disable_bot(token, bot_id)
      ocs_delete("/ocs/v2.php/apps/spreed/api/v1/bot/#{token}/#{bot_id}")
    end

    # --- Polls ---

    # POST /ocs/v2.php/apps/spreed/api/v1/poll/{token}
    def create_poll(token, question:, options:, result_mode: 0, max_votes: 0)
      body = { question: question, options: options, resultMode: result_mode, maxVotes: max_votes }
      ocs_post("/ocs/v2.php/apps/spreed/api/v1/poll/#{token}", body: body)
    end

    # GET /ocs/v2.php/apps/spreed/api/v1/poll/{token}/{poll_id}
    def get_poll(token, poll_id)
      ocs_get("/ocs/v2.php/apps/spreed/api/v1/poll/#{token}/#{poll_id}")
    end

    # POST /ocs/v2.php/apps/spreed/api/v1/poll/{token}/{poll_id}
    def vote_poll(token, poll_id, option_ids:)
      ocs_post("/ocs/v2.php/apps/spreed/api/v1/poll/#{token}/#{poll_id}", body: { optionIds: option_ids })
    end

    # DELETE /ocs/v2.php/apps/spreed/api/v1/poll/{token}/{poll_id}
    def close_poll(token, poll_id)
      ocs_delete("/ocs/v2.php/apps/spreed/api/v1/poll/#{token}/#{poll_id}")
    end

    # --- Avatar ---

    # POST /ocs/v2.php/apps/spreed/api/v1/room/{token}/avatar
    def set_avatar(token, file_data)
      ocs_post("/ocs/v2.php/apps/spreed/api/v1/room/#{token}/avatar", body: { file: file_data })
    end

    # POST /ocs/v2.php/apps/spreed/api/v1/room/{token}/avatar/emoji
    def set_emoji_avatar(token, emoji:, color: nil)
      body = { emoji: emoji }
      body[:color] = color if color
      ocs_post("/ocs/v2.php/apps/spreed/api/v1/room/#{token}/avatar/emoji", body: body)
    end

    # DELETE /ocs/v2.php/apps/spreed/api/v1/room/{token}/avatar
    def delete_avatar(token)
      ocs_delete("/ocs/v2.php/apps/spreed/api/v1/room/#{token}/avatar")
    end

    # GET /ocs/v2.php/apps/spreed/api/v1/room/{token}/avatar
    def get_avatar(token, dark: false)
      path = "/ocs/v2.php/apps/spreed/api/v1/room/#{token}/avatar"
      path += '/dark' if dark
      get(path)
    end
  end
end
