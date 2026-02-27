module Nc
  class UserStatusApi < OcsApi
    def self.openapi_spec_file
      File.expand_path('../../openapi/user_status.json', __dir__)
    end

    # GET /ocs/v1.php/apps/user_status/api/v1/statuses
    def list_statuses(limit: nil, offset: nil)
      params = {}
      params[:limit] = limit if limit
      params[:offset] = offset if offset
      ocs_get('/ocs/v1.php/apps/user_status/api/v1/statuses', params: params)
    end

    # GET /ocs/v1.php/apps/user_status/api/v1/statuses/{user_id}
    def get_status(user_id)
      ocs_get("/ocs/v1.php/apps/user_status/api/v1/statuses/#{user_id}")
    end

    # GET /ocs/v1.php/apps/user_status/api/v1/user_status
    def get_current
      ocs_get('/ocs/v1.php/apps/user_status/api/v1/user_status')
    end

    # GET /ocs/v1.php/apps/user_status/api/v1/predefined_statuses
    def get_predefined
      ocs_get('/ocs/v1.php/apps/user_status/api/v1/predefined_statuses')
    end

    # PUT /ocs/v1.php/apps/user_status/api/v1/user_status/status
    def set_status_type(status_type)
      ocs_put('/ocs/v1.php/apps/user_status/api/v1/user_status/status', body: { statusType: status_type })
    end

    # PUT /ocs/v1.php/apps/user_status/api/v1/user_status/message/predefined
    def set_predefined(message_id:, clear_at: nil)
      body = { messageId: message_id }
      body[:clearAt] = clear_at if clear_at
      ocs_put('/ocs/v1.php/apps/user_status/api/v1/user_status/message/predefined', body: body)
    end

    # PUT /ocs/v1.php/apps/user_status/api/v1/user_status/message/custom
    def set_custom(status_icon: nil, message: nil, clear_at: nil)
      body = {}
      body[:statusIcon] = status_icon if status_icon
      body[:message] = message if message
      body[:clearAt] = clear_at if clear_at
      ocs_put('/ocs/v1.php/apps/user_status/api/v1/user_status/message/custom', body: body)
    end

    # DELETE /ocs/v1.php/apps/user_status/api/v1/user_status/message
    def clear_message
      ocs_delete('/ocs/v1.php/apps/user_status/api/v1/user_status/message')
    end

    # GET /ocs/v1.php/apps/user_status/api/v1/statuses/_{user_id}
    def get_backup_status(user_id)
      ocs_get("/ocs/v1.php/apps/user_status/api/v1/statuses/_#{user_id}")
    end

    # DELETE /ocs/v1.php/apps/user_status/api/v1/user_status/revert/{status_id}
    def restore_backup_status(status_id)
      ocs_delete("/ocs/v1.php/apps/user_status/api/v1/user_status/revert/#{status_id}")
    end
  end
end
