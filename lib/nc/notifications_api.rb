module Nc
  class NotificationsApi < OcsApi
    # No official bundled OpenAPI spec for notifications app — introspection not available.
    # If you have the spec, override this in a subclass.
    def self.openapi_spec_file
      nil
    end

    # GET /ocs/v2.php/apps/notifications/api/v2/notifications
    def get_all
      ocs_get('/ocs/v2.php/apps/notifications/api/v2/notifications')
    end

    # GET /ocs/v2.php/apps/notifications/api/v2/notifications/{notification_id}
    def get_one(notification_id)
      ocs_get("/ocs/v2.php/apps/notifications/api/v2/notifications/#{notification_id}")
    end

    # DELETE /ocs/v2.php/apps/notifications/api/v2/notifications/{notification_id}
    def delete_one(notification_id)
      ocs_delete("/ocs/v2.php/apps/notifications/api/v2/notifications/#{notification_id}")
    end

    # DELETE /ocs/v2.php/apps/notifications/api/v2/notifications
    def delete_all
      ocs_delete('/ocs/v2.php/apps/notifications/api/v2/notifications')
    end

    # POST /ocs/v2.php/apps/notifications/api/v2/notifications/exists
    def exists(ids)
      ocs_post('/ocs/v2.php/apps/notifications/api/v2/notifications/exists', body: { ids: Array(ids) })
    end

    # POST /ocs/v1.php/apps/app_api/api/v1/notification
    # (ExApp notification creation)
    def create(short_message:, user_id: nil, subject: nil, long_message: nil)
      body = { shortMessage: short_message }
      body[:userId] = user_id if user_id
      body[:subject] = subject if subject
      body[:longMessage] = long_message if long_message
      ocs_post('/ocs/v1.php/apps/app_api/api/v1/notification', body: body)
    end
  end
end
