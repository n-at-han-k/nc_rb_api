module Nc
  class FilesApi < DavApi
    # --- Directory listing ---

    # PROPFIND /files/{user}/{path}
    def listdir(path, depth: 1, properties: DavXml::DEFAULT_FILE_PROPERTIES)
      results = propfind(user_path(path), properties: properties, depth: depth)
      # First result is the directory itself; skip it for depth > 0
      depth > 0 ? results[1..] : results
    end

    # PROPFIND /files/{user}/{path}  (depth: 0)
    def stat(path, properties: DavXml::DEFAULT_FILE_PROPERTIES)
      results = propfind(user_path(path), properties: properties, depth: 0)
      results&.first
    end

    # --- File CRUD ---

    # PUT /files/{user}/{path}
    def upload(path, content, content_type: 'application/octet-stream')
      dav_put(user_path(path), content, headers: { 'Content-Type' => content_type })
    end

    # GET /files/{user}/{path}
    def download(path)
      dav_get(user_path(path))
    end

    # MKCOL /files/{user}/{path}
    def mkdir(path)
      mkcol(user_path(path))
    end

    # MKCOL for each segment
    def makedirs(path)
      segments = path.to_s.delete_prefix('/').split('/')
      current = ''
      segments.each do |seg|
        current = "#{current}/#{seg}"
        begin
          mkcol(user_path(current))
        rescue DavError => e
          raise unless e.status_code == 405 # Method Not Allowed = already exists
        end
      end
    end

    # DELETE /files/{user}/{path}
    def delete(path)
      dav_delete(user_path(path))
    end

    # MOVE /files/{user}/{src} -> /files/{user}/{dest}
    def move(src, dest, overwrite: false)
      response = dav_request_raw(:move, user_path(src), headers: {
                                   'Destination' => "#{@dav_base}#{encode_path(user_path(dest))}",
                                   'Overwrite' => overwrite ? 'T' : 'F'
                                 })
      response.status
    end

    # COPY /files/{user}/{src} -> /files/{user}/{dest}
    def copy(src, dest, overwrite: false)
      response = dav_request_raw(:copy, user_path(src), headers: {
                                   'Destination' => "#{@dav_base}#{encode_path(user_path(dest))}",
                                   'Overwrite' => overwrite ? 'T' : 'F'
                                 })
      response.status
    end

    # --- Favorites ---

    # PROPPATCH /files/{user}/{path} — set oc:favorite to 1
    def set_favorite(path)
      proppatch(user_path(path), set_props: { 'oc:favorite' => '1' })
    end

    # PROPPATCH /files/{user}/{path} — set oc:favorite to 0
    def unset_favorite(path)
      proppatch(user_path(path), set_props: { 'oc:favorite' => '0' })
    end

    # REPORT /files/{user}/ — list favorites
    def list_favorites(path: '/', properties: DavXml::DEFAULT_FILE_PROPERTIES)
      report(user_path(path), { 'oc:favorite' => '1' }, properties: properties)
    end

    # --- Locking ---

    # LOCK /files/{user}/{path}
    def lock_file(path, owner: nil, timeout: 1800)
      lock(user_path(path), owner: owner, timeout: timeout)
    end

    # UNLOCK /files/{user}/{path}
    def unlock_file(path, lock_token:)
      unlock(user_path(path), lock_token: lock_token)
    end

    # --- Chunked upload ---

    # Creates upload directory, uploads chunks, then assembles via MOVE
    def upload_chunked(path, io_or_string, chunk_size: 10 * 1024 * 1024)
      content = io_or_string.respond_to?(:read) ? io_or_string.read : io_or_string
      upload_id = "ruby-upload-#{SecureRandom.hex(8)}"
      upload_dir = "/uploads/#{@username}/#{upload_id}"

      # Create upload directory
      mkcol(upload_dir)

      # Upload chunks
      offset = 0
      chunk_num = 0
      while offset < content.bytesize
        chunk = content.byteslice(offset, chunk_size)
        chunk_name = format('%05d', chunk_num)
        dav_put("#{upload_dir}/#{chunk_name}", chunk)
        offset += chunk_size
        chunk_num += 1
      end

      # Assemble via MOVE
      dest_url = "#{@dav_base}#{encode_path(user_path(path))}"
      response = dav_request_raw(:move, "#{upload_dir}/.file", headers: {
                                   'Destination' => dest_url,
                                   'Overwrite' => 'T'
                                 })

      {
        status: response.status,
        etag: response.headers['oc-etag'] || response.headers['etag'],
        file_id: response.headers['oc-fileid']
      }
    end
  end
end
