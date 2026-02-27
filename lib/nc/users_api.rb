module Nc
  class UsersApi < OcsApi
    def self.openapi_spec_file
      File.expand_path('../../openapi/provisioning_api.json', __dir__)
    end

    # GET /ocs/v1.php/cloud/users
    # Returns list of user IDs
    def list_users(search: nil, limit: nil, offset: nil)
      params = {}
      params[:search] = search if search
      params[:limit] = limit if limit
      params[:offset] = offset if offset
      ocs_get('/ocs/v1.php/cloud/users', params: params)
    end

    # GET /ocs/v1.php/cloud/users/{user_id}
    # Returns user details hash
    def get_user(user_id)
      ocs_get("/ocs/v1.php/cloud/users/#{user_id}")
    end

    # GET /ocs/v1.php/cloud/user
    # Returns current user details
    def get_current_user
      ocs_get('/ocs/v1.php/cloud/user')
    end

    # POST /ocs/v1.php/cloud/users
    # Create a new user
    def create_user(user_id, password: nil, email: nil, display_name: nil, groups: nil, subadmin: nil, quota: nil,
                    language: nil, manager: nil)
      body = { userid: user_id }
      body[:password] = password if password
      body[:email] = email if email
      body[:displayName] = display_name if display_name
      body[:groups] = groups if groups
      body[:subadmin] = subadmin if subadmin
      body[:quota] = quota if quota
      body[:language] = language if language
      body[:manager] = manager if manager
      ocs_post('/ocs/v1.php/cloud/users', body: body)
    end

    # DELETE /ocs/v1.php/cloud/users/{user_id}
    def delete_user(user_id)
      ocs_delete("/ocs/v1.php/cloud/users/#{user_id}")
    end

    # PUT /ocs/v1.php/cloud/users/{user_id}/enable
    def enable_user(user_id)
      ocs_put("/ocs/v1.php/cloud/users/#{user_id}/enable")
    end

    # PUT /ocs/v1.php/cloud/users/{user_id}/disable
    def disable_user(user_id)
      ocs_put("/ocs/v1.php/cloud/users/#{user_id}/disable")
    end

    # PUT /ocs/v1.php/cloud/users/{user_id}
    # Edit a user field. key is one of: email, quota, displayname, phone, address, website, twitter, fediverse, password
    def edit_user(user_id, key:, value:)
      ocs_put("/ocs/v1.php/cloud/users/#{user_id}", body: { key: key, value: value })
    end

    # POST /ocs/v2.php/cloud/users/{user_id}/wipe
    def wipe_user(user_id)
      ocs_post("/ocs/v2.php/cloud/users/#{user_id}/wipe")
    end

    # POST /ocs/v1.php/cloud/users/{user_id}/welcome
    def resend_welcome_email(user_id)
      ocs_post("/ocs/v1.php/cloud/users/#{user_id}/welcome")
    end

    # GET /ocs/v1.php/cloud/user/fields
    def editable_fields
      ocs_get('/ocs/v1.php/cloud/user/fields')
    end

    # POST /ocs/v1.php/cloud/users/{user_id}/groups
    def add_to_group(user_id, group_id)
      ocs_post("/ocs/v1.php/cloud/users/#{user_id}/groups", body: { groupid: group_id })
    end

    # DELETE /ocs/v1.php/cloud/users/{user_id}/groups
    def remove_from_group(user_id, group_id)
      ocs_delete("/ocs/v1.php/cloud/users/#{user_id}/groups", params: { groupid: group_id })
    end

    # POST /ocs/v1.php/cloud/users/{user_id}/subadmins
    def promote_to_subadmin(user_id, group_id)
      ocs_post("/ocs/v1.php/cloud/users/#{user_id}/subadmins", body: { groupid: group_id })
    end

    # DELETE /ocs/v1.php/cloud/users/{user_id}/subadmins
    def demote_from_subadmin(user_id, group_id)
      ocs_delete("/ocs/v1.php/cloud/users/#{user_id}/subadmins", params: { groupid: group_id })
    end

    # GET /index.php/avatar/{user_id}/{size}
    # Returns raw avatar bytes (not OCS — direct GET)
    def get_avatar(user_id, size: 64, dark: false)
      path = "/index.php/avatar/#{user_id}/#{size}"
      path += '/dark' if dark
      get(path)
    end

    # GET /index.php/avatar/guest/{user_id}/{size}
    def get_guest_avatar(user_id, size: 64, dark: false)
      path = "/index.php/avatar/guest/#{user_id}/#{size}"
      path += '/dark' if dark
      get(path)
    end
  end
end
