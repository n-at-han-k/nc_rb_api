require 'net/http'
require 'base64'
require 'uri'

module Nc
  # Lightweight response struct compatible with the interface callers expect
  # (.status, .headers, .body)
  DavResponse = Struct.new(:status, :headers, :body)

  class DavApi
    DAV_PATH = '/remote.php/dav'

    # Standard HTTP methods that have dedicated Net::HTTP classes
    STANDARD_METHODS = {
      'GET' => Net::HTTP::Get,
      'PUT' => Net::HTTP::Put,
      'POST' => Net::HTTP::Post,
      'DELETE' => Net::HTTP::Delete,
      'HEAD' => Net::HTTP::Head,
      'OPTIONS' => Net::HTTP::Options,
      'PATCH' => Net::HTTP::Patch
    }.freeze

    attr_reader :base_url, :username, :dav_base

    def initialize(
      base_url:,
      username:,
      password: nil,
      access_token: nil,
      cookie: nil,
      dav_path: DAV_PATH,
      default_headers: {},
      raise_on_error: true
    )
      @base_url = base_url.to_s.chomp('/')
      @username = username
      @password = password
      @access_token = access_token
      @cookie = cookie
      @dav_base = "#{@base_url}#{dav_path}"
      @default_headers = (default_headers || {}).transform_keys(&:to_s)
      @raise_on_error = raise_on_error

      @uri = URI.parse(@dav_base)
    end

    # ----- WebDAV verbs -----
    # Every method shows the full DAV path. No hidden construction.

    def propfind(path, properties: DavXml::DEFAULT_FILE_PROPERTIES, depth: 1)
      xml_body = DavXml.propfind_xml(properties)
      response = dav_request(:propfind, path, body: xml_body, headers: { 'Depth' => depth.to_s })
      DavXml.parse_multistatus(response.body)
    end

    def proppatch(path, set_props: {}, remove_props: [])
      xml_body = DavXml.proppatch_xml(set_props: set_props, remove_props: remove_props)
      response = dav_request(:proppatch, path, body: xml_body)
      response.status
    end

    def mkcol(path)
      response = dav_request(:mkcol, path)
      response.status
    end

    def dav_get(path, headers: {})
      response = dav_request(:get, path, headers: headers)
      response.body
    end

    def dav_put(path, body, headers: {})
      response = dav_request(:put, path, body: body, headers: headers)
      {
        status: response.status,
        etag: response.headers['oc-etag'] || response.headers['etag'],
        file_id: response.headers['oc-fileid']
      }
    end

    def dav_delete(path)
      response = dav_request(:delete, path)
      response.status
    end

    def dav_move(src, dest_path)
      dest_url = "#{@dav_base}#{encode_path(dest_path)}"
      response = dav_request(:move, src, headers: { 'Destination' => dest_url, 'Overwrite' => 'F' })
      response.status
    end

    def dav_copy(src, dest_path)
      dest_url = "#{@dav_base}#{encode_path(dest_path)}"
      response = dav_request(:copy, src, headers: { 'Destination' => dest_url, 'Overwrite' => 'F' })
      response.status
    end

    def lock(path, owner: nil, scope: 'exclusive', timeout: 1800)
      xml_body = DavXml.lock_xml(owner: owner, scope: scope)
      response = dav_request(:lock, path, body: xml_body, headers: { 'Timeout' => "Second-#{timeout}" })
      {
        status: response.status,
        lock_token: response.headers['lock-token'],
        body: response.body
      }
    end

    def unlock(path, lock_token:)
      response = dav_request(:unlock, path, headers: { 'Lock-Token' => lock_token })
      response.status
    end

    def report(path, filter_rules, properties: DavXml::DEFAULT_FILE_PROPERTIES)
      xml_body = DavXml.report_xml(filter_rules, properties)
      response = dav_request(:report, path, body: xml_body, headers: { 'Depth' => '0' })
      DavXml.parse_multistatus(response.body)
    end

    def search(path, query)
      xml_body = DavXml.search_xml(query)
      response = dav_request(:search, path, body: xml_body)
      DavXml.parse_multistatus(response.body)
    end

    private

    def dav_request(method, path, body: nil, headers: {})
      response = execute_http(method, path, body: body, headers: headers)

      if @raise_on_error
        case response.status
        when 200..299, 207
          # OK / Multistatus
        when 404
          raise Nc::DavNotFoundError.new(
            "Not found: #{path}",
            status_code: response.status,
            response_body: response.body
          )
        when 409
          raise Nc::DavConflictError.new(
            "Conflict: #{path}",
            status_code: response.status,
            response_body: response.body
          )
        else
          raise Nc::DavError.new(
            "WebDAV #{method.to_s.upcase} #{path} failed (HTTP #{response.status})",
            status_code: response.status,
            response_body: response.body
          )
        end
      end

      response
    end

    # Raw DAV request without error raising — used by subclasses for
    # move/copy/restore where they handle the status themselves.
    def dav_request_raw(method, path, body: nil, headers: {})
      execute_http(method, path, body: body, headers: headers)
    end

    # Core HTTP execution via Net::HTTP.
    # Supports arbitrary HTTP methods (PROPFIND, MKCOL, MOVE, etc.)
    # that Faraday 2.x cannot handle.
    def execute_http(method, path, body: nil, headers: {})
      encoded_path = encode_path(path)
      full_path = "#{@uri.path}#{encoded_path}"
      method_str = method.to_s.upcase

      # Build the request object
      request = build_request(method_str, full_path, body)

      # Apply auth headers
      apply_dav_auth(request)

      # Apply default headers
      @default_headers.each { |k, v| request[k] = v }

      # Apply content-type for XML bodies when not explicitly set
      request['Content-Type'] = 'application/xml; charset=utf-8' if body && !headers.key?('Content-Type')

      # Apply caller-supplied headers (last, so they win)
      headers.each { |k, v| request[k] = v }

      # Execute
      http = Net::HTTP.new(@uri.host, @uri.port)
      http.use_ssl = (@uri.scheme == 'https')

      net_response = http.request(request)

      # Convert Net::HTTPResponse to our DavResponse struct
      resp_headers = {}
      net_response.each_header { |k, v| resp_headers[k.downcase] = v }

      DavResponse.new(net_response.code.to_i, resp_headers, net_response.body)
    end

    def build_request(method_str, path, body)
      klass = STANDARD_METHODS[method_str]

      if klass
        req = klass.new(path)
        req.body = body if body
        req
      else
        # WebDAV custom method: use GenericRequest
        # GenericRequest.new(method, has_request_body?, has_response_body?, path)
        has_body = !body.nil?
        req = Net::HTTPGenericRequest.new(method_str, has_body, true, path)
        req.body = body if body
        req
      end
    end

    def apply_dav_auth(request)
      if @access_token
        request['Authorization'] = "Bearer #{@access_token}"
      elsif @username && @password
        request['Authorization'] = "Basic #{Base64.strict_encode64("#{@username}:#{@password}")}"
      end
      request['Cookie'] = @cookie if @cookie
    end

    def encode_path(path)
      # URI-encode each segment but preserve /
      path.split('/').map { |seg| URI.encode_www_form_component(seg).gsub('+', '%20') }.join('/')
    end

    # Helper for subclasses to build /files/{user}/... paths
    def user_path(relative_path, root: 'files')
      "/#{root}/#{@username}/#{relative_path.to_s.delete_prefix('/')}"
    end
  end
end
