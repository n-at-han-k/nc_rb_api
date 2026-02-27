module Nc
  class TagsApi < DavApi
    # PROPFIND /systemtags
    def list_tags(properties: DavXml::TAG_PROPERTIES)
      results = propfind('/systemtags', properties: properties, depth: 1)
      results[1..] # skip root
    end

    # POST /systemtags
    def create_tag(name, user_visible: true, user_assignable: true, can_assign: true)
      DavXml.proppatch_xml(set_props: {
                             'oc:display-name' => name,
                             'oc:user-visible' => user_visible.to_s,
                             'oc:user-assignable' => user_assignable.to_s,
                             'oc:can-assign' => can_assign.to_s
                           })
      # Tags creation uses POST with JSON, not XML PROPPATCH
      response = dav_request_raw(:post, '/systemtags', body: {
        name: name,
        userVisible: user_visible,
        userAssignable: user_assignable,
        canAssign: can_assign
      }.to_json, headers: { 'Content-Type' => 'application/json' })
      response.status
    end

    # PROPPATCH /systemtags/{tag_id}
    def update_tag(tag_id, name: nil, user_visible: nil, user_assignable: nil)
      props = {}
      props['oc:display-name'] = name if name
      props['oc:user-visible'] = user_visible.to_s unless user_visible.nil?
      props['oc:user-assignable'] = user_assignable.to_s unless user_assignable.nil?
      proppatch("/systemtags/#{tag_id}", set_props: props)
    end

    # DELETE /systemtags/{tag_id}
    def delete_tag(tag_id)
      dav_delete("/systemtags/#{tag_id}")
    end

    # PROPFIND /systemtags-relations/files/{file_id}/
    def get_file_tags(file_id, properties: DavXml::TAG_PROPERTIES)
      results = propfind("/systemtags-relations/files/#{file_id}/", properties: properties, depth: 1)
      results[1..]
    end

    # PUT /systemtags-relations/files/{file_id}/{tag_id}
    def assign_tag(file_id, tag_id)
      dav_put("/systemtags-relations/files/#{file_id}/#{tag_id}", '')
    end

    # DELETE /systemtags-relations/files/{file_id}/{tag_id}
    def unassign_tag(file_id, tag_id)
      dav_delete("/systemtags-relations/files/#{file_id}/#{tag_id}")
    end

    # Convenience: find tag by name
    def find_tag_by_name(name)
      list_tags.find { |t| t.dig(:properties, 'display-name') == name }
    end
  end
end
