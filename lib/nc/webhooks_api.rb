module Nc
  class WebhooksApi < OcsApi
    # No official bundled OpenAPI spec for webhook_listeners app.
    def self.openapi_spec_file
      nil
    end

    # GET /ocs/v1.php/apps/webhook_listeners/api/v1/webhooks
    def list_webhooks
      ocs_get('/ocs/v1.php/apps/webhook_listeners/api/v1/webhooks')
    end

    # GET /ocs/v1.php/apps/webhook_listeners/api/v1/webhooks/{webhook_id}
    def get_webhook(webhook_id)
      ocs_get("/ocs/v1.php/apps/webhook_listeners/api/v1/webhooks/#{webhook_id}")
    end

    # POST /ocs/v1.php/apps/webhook_listeners/api/v1/webhooks
    def register(http_method:, uri:, event:, event_filter: nil, user_id_filter: nil, headers: nil, auth_method: nil,
                 auth_data: nil)
      body = { httpMethod: http_method, uri: uri, event: event }
      body[:eventFilter] = event_filter if event_filter
      body[:userIdFilter] = user_id_filter if user_id_filter
      body[:headers] = headers if headers
      body[:authMethod] = auth_method if auth_method
      body[:authData] = auth_data if auth_data
      ocs_post('/ocs/v1.php/apps/webhook_listeners/api/v1/webhooks', body: body)
    end

    # POST /ocs/v1.php/apps/webhook_listeners/api/v1/webhooks/{webhook_id}
    def update(webhook_id, http_method: nil, uri: nil, event: nil, event_filter: nil, user_id_filter: nil,
               headers: nil, auth_method: nil, auth_data: nil)
      body = {}
      body[:httpMethod] = http_method if http_method
      body[:uri] = uri if uri
      body[:event] = event if event
      body[:eventFilter] = event_filter if event_filter
      body[:userIdFilter] = user_id_filter if user_id_filter
      body[:headers] = headers if headers
      body[:authMethod] = auth_method if auth_method
      body[:authData] = auth_data if auth_data
      ocs_post("/ocs/v1.php/apps/webhook_listeners/api/v1/webhooks/#{webhook_id}", body: body)
    end

    # DELETE /ocs/v1.php/apps/webhook_listeners/api/v1/webhooks/{webhook_id}
    def unregister(webhook_id)
      ocs_delete("/ocs/v1.php/apps/webhook_listeners/api/v1/webhooks/#{webhook_id}")
    end

    # DELETE /ocs/v1.php/apps/webhook_listeners/api/v1/webhooks/byappid/{app_id}
    def unregister_all(app_id)
      ocs_delete("/ocs/v1.php/apps/webhook_listeners/api/v1/webhooks/byappid/#{app_id}")
    end
  end
end
