module Nc
  class TrashbinApi < DavApi
    # PROPFIND /trashbin/{user}/trash
    def list(properties: DavXml::TRASHBIN_PROPERTIES)
      results = propfind(trash_path, properties: properties, depth: 1)
      results[1..] # skip the trashbin root itself
    end

    # MOVE /trashbin/{user}/{trash_path} -> /trashbin/{user}/restore/{filename}
    def restore(trash_item_path, filename)
      src = "/trashbin/#{@username}/#{trash_item_path.to_s.delete_prefix('/')}"
      dest = "/trashbin/#{@username}/restore/#{filename}"
      dest_url = "#{@dav_base}#{encode_path(dest)}"
      response = dav_request_raw(:move, src, headers: { 'Destination' => dest_url, 'Overwrite' => 'T' })
      response.status
    end

    # DELETE /trashbin/{user}/{trash_path}
    def delete_item(trash_item_path)
      path = "/trashbin/#{@username}/#{trash_item_path.to_s.delete_prefix('/')}"
      dav_delete(path)
    end

    # DELETE /trashbin/{user}/trash
    def cleanup
      dav_delete(trash_path)
    end

    private

    def trash_path
      "/trashbin/#{@username}/trash"
    end
  end
end
