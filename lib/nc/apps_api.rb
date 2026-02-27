module Nc
  class AppsApi < OcsApi
    def self.openapi_spec_file
      File.expand_path('../../openapi/core.json', __dir__)
    end

    # GET /ocs/v1.php/cloud/apps
    # filter: nil=all, "enabled", "disabled"
    def list_apps(filter: nil)
      params = {}
      params[:filter] = filter if filter
      ocs_get('/ocs/v1.php/cloud/apps', params: params)
    end

    # POST /ocs/v1.php/cloud/apps/{app_id}
    def enable_app(app_id)
      ocs_post("/ocs/v1.php/cloud/apps/#{app_id}")
    end

    # DELETE /ocs/v1.php/cloud/apps/{app_id}
    def disable_app(app_id)
      ocs_delete("/ocs/v1.php/cloud/apps/#{app_id}")
    end

    def installed?(app_id)
      apps = list_apps
      extract_app_list(apps['apps']).include?(app_id)
    end

    def enabled?(app_id)
      apps = list_apps(filter: 'enabled')
      extract_app_list(apps['apps']).include?(app_id)
    end

    def disabled?(app_id)
      apps = list_apps(filter: 'disabled')
      extract_app_list(apps['apps']).include?(app_id)
    end

    private

    # NC28 returns apps as a Hash {"0"=>"app_name",...} for some filters
    # and as an Array ["app_name",...] for others. Normalize to Array of names.
    def extract_app_list(apps)
      case apps
      when Array then apps
      when Hash  then apps.values
      else []
      end
    end

    # --- ExApp (AppAPI) endpoints ---

    # PUT /ocs/v1.php/apps/app_api/api/v1/ex-app/{app_id}/enabled
    def ex_app_enable(app_id)
      ocs_put("/ocs/v1.php/apps/app_api/api/v1/ex-app/#{app_id}/enabled", body: { enabled: 1 })
    end

    # PUT /ocs/v1.php/apps/app_api/api/v1/ex-app/{app_id}/enabled
    def ex_app_disable(app_id)
      ocs_put("/ocs/v1.php/apps/app_api/api/v1/ex-app/#{app_id}/enabled", body: { enabled: 0 })
    end

    # GET /ocs/v1.php/apps/app_api/api/v1/ex-app/all
    def ex_app_list(enabled_only: false)
      endpoint = enabled_only ? 'enabled' : 'all'
      ocs_get("/ocs/v1.php/apps/app_api/api/v1/ex-app/#{endpoint}")
    end
  end
end
