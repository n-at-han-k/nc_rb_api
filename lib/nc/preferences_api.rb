module Nc
  class PreferencesApi < OcsApi
    def self.openapi_spec_file
      File.expand_path('../../openapi/provisioning_api.json', __dir__)
    end

    # POST /ocs/v1.php/apps/provisioning_api/api/v1/config/users/{app_name}/{key}
    def set_value(app_name, key, value)
      ocs_post(
        "/ocs/v1.php/apps/provisioning_api/api/v1/config/users/#{app_name}/#{key}",
        body: { configValue: value }
      )
    end

    # DELETE /ocs/v1.php/apps/provisioning_api/api/v1/config/users/{app_name}/{key}
    def delete_value(app_name, key)
      ocs_delete("/ocs/v1.php/apps/provisioning_api/api/v1/config/users/#{app_name}/#{key}")
    end
  end
end
