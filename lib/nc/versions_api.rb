module Nc
  class VersionsApi < DavApi
    # PROPFIND /versions/{user}/versions/{file_id}
    def list(file_id, properties: DavXml::VERSIONS_PROPERTIES)
      results = propfind("/versions/#{@username}/versions/#{file_id}", properties: properties, depth: 1)
      results[1..] # skip the versions root
    end

    # MOVE /versions/{user}/versions/{file_id}/{version_id} -> /versions/{user}/restore/target
    def restore(file_id, version_id)
      src = "/versions/#{@username}/versions/#{file_id}/#{version_id}"
      dest = "/versions/#{@username}/restore/target"
      dest_url = "#{@dav_base}#{encode_path(dest)}"
      response = dav_request_raw(:move, src, headers: { 'Destination' => dest_url, 'Overwrite' => 'T' })
      response.status
    end
  end
end
