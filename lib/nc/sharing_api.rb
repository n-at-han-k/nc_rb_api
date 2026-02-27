module Nc
  class SharingApi < OcsApi
    def self.openapi_spec_file
      File.expand_path('../../openapi/files_sharing.json', __dir__)
    end

    # GET /ocs/v1.php/apps/files_sharing/api/v1/shares
    def list_shares(path: nil, reshares: nil, subfiles: nil, shared_with_me: nil)
      params = {}
      params[:path] = path if path
      params[:reshares] = reshares unless reshares.nil?
      params[:subfiles] = subfiles unless subfiles.nil?
      params[:shared_with_me] = shared_with_me unless shared_with_me.nil?
      ocs_get('/ocs/v1.php/apps/files_sharing/api/v1/shares', params: params)
    end

    # GET /ocs/v1.php/apps/files_sharing/api/v1/shares/{share_id}
    def get_share(share_id)
      ocs_get("/ocs/v1.php/apps/files_sharing/api/v1/shares/#{share_id}")
    end

    # POST /ocs/v1.php/apps/files_sharing/api/v1/shares
    # share_type: 0=user, 1=group, 3=public_link, 4=email, 6=federated, 7=circle, 10=talk
    def create_share(path:, share_type:, share_with: nil, permissions: nil, password: nil, expire_date: nil, note: nil,
                     label: nil)
      body = { path: path, shareType: share_type }
      body[:shareWith] = share_with if share_with
      body[:permissions] = permissions if permissions
      body[:password] = password if password
      body[:expireDate] = expire_date if expire_date
      body[:note] = note if note
      body[:label] = label if label
      ocs_post('/ocs/v1.php/apps/files_sharing/api/v1/shares', body: body)
    end

    # PUT /ocs/v1.php/apps/files_sharing/api/v1/shares/{share_id}
    def update_share(share_id, permissions: nil, password: nil, expire_date: nil, note: nil, label: nil,
                     hide_download: nil)
      body = {}
      body[:permissions] = permissions if permissions
      body[:password] = password if password
      body[:expireDate] = expire_date if expire_date
      body[:note] = note if note
      body[:label] = label if label
      body[:hideDownload] = hide_download unless hide_download.nil?
      ocs_put("/ocs/v1.php/apps/files_sharing/api/v1/shares/#{share_id}", body: body)
    end

    # DELETE /ocs/v1.php/apps/files_sharing/api/v1/shares/{share_id}
    def delete_share(share_id)
      ocs_delete("/ocs/v1.php/apps/files_sharing/api/v1/shares/#{share_id}")
    end

    # GET /ocs/v1.php/apps/files_sharing/api/v1/shares/inherited
    def get_inherited(path:)
      ocs_get('/ocs/v1.php/apps/files_sharing/api/v1/shares/inherited', params: { path: path })
    end

    # GET /ocs/v1.php/apps/files_sharing/api/v1/shares/pending
    def get_pending
      ocs_get('/ocs/v1.php/apps/files_sharing/api/v1/shares/pending')
    end

    # POST /ocs/v1.php/apps/files_sharing/api/v1/pending/{share_id}
    def accept_share(share_id)
      ocs_post("/ocs/v1.php/apps/files_sharing/api/v1/pending/#{share_id}")
    end

    # DELETE /ocs/v1.php/apps/files_sharing/api/v1/pending/{share_id}
    def decline_share(share_id)
      ocs_delete("/ocs/v1.php/apps/files_sharing/api/v1/pending/#{share_id}")
    end

    # GET /ocs/v1.php/apps/files_sharing/api/v1/deletedshares
    def get_deleted
      ocs_get('/ocs/v1.php/apps/files_sharing/api/v1/deletedshares')
    end

    # POST /ocs/v1.php/apps/files_sharing/api/v1/deletedshares/{share_id}
    def undelete_share(share_id)
      ocs_post("/ocs/v1.php/apps/files_sharing/api/v1/deletedshares/#{share_id}")
    end
  end
end
