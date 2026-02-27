module Nc
  class UsersGroupsApi < OcsApi
    def self.openapi_spec_file
      File.expand_path('../../openapi/provisioning_api.json', __dir__)
    end

    # GET /ocs/v1.php/cloud/groups
    def list_groups(search: nil, limit: nil, offset: nil)
      params = {}
      params[:search] = search if search
      params[:limit] = limit if limit
      params[:offset] = offset if offset
      ocs_get('/ocs/v1.php/cloud/groups', params: params)
    end

    # GET /ocs/v1.php/cloud/groups/details
    def list_groups_details(search: nil, limit: nil, offset: nil)
      params = {}
      params[:search] = search if search
      params[:limit] = limit if limit
      params[:offset] = offset if offset
      ocs_get('/ocs/v1.php/cloud/groups/details', params: params)
    end

    # POST /ocs/v1.php/cloud/groups
    def create_group(group_id, display_name: nil)
      body = { groupid: group_id }
      body[:displayname] = display_name if display_name
      ocs_post('/ocs/v1.php/cloud/groups', body: body)
    end

    # PUT /ocs/v1.php/cloud/groups/{group_id}
    def edit_group(group_id, key:, value:)
      ocs_put("/ocs/v1.php/cloud/groups/#{group_id}", body: { key: key, value: value })
    end

    # DELETE /ocs/v1.php/cloud/groups/{group_id}
    def delete_group(group_id)
      ocs_delete("/ocs/v1.php/cloud/groups/#{group_id}")
    end

    # GET /ocs/v1.php/cloud/groups/{group_id}
    def get_members(group_id)
      ocs_get("/ocs/v1.php/cloud/groups/#{group_id}")
    end

    # GET /ocs/v1.php/cloud/groups/{group_id}/subadmins
    def get_subadmins(group_id)
      ocs_get("/ocs/v1.php/cloud/groups/#{group_id}/subadmins")
    end
  end
end
