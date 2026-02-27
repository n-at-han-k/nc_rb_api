require 'faraday'
require 'json'
require 'base64'
require 'openapi_parser'

module Nc
  class OcsApi
    HTTP_METHODS = %w[get post put patch delete head options trace].freeze

    attr_reader :base_url

    def initialize(
      base_url:,
      username: nil,
      password: nil,
      access_token: nil,
      cookie: nil,
      default_headers: {},
      raise_on_error: true
    )
      @base_url = base_url.to_s.chomp('/')
      @username = username
      @password = password
      @access_token = access_token
      @cookie = cookie
      @default_headers = (default_headers || {}).transform_keys(&:to_s)
      @raise_on_error = raise_on_error

      @connection = Faraday.new(url: @base_url) do |builder|
        builder.request :json
        builder.response :json, content_type: /\bjson$/
        builder.adapter Faraday.default_adapter
      end
    end

    def self.openapi_spec_file
      raise NotImplementedError, 'Subclass must define self.openapi_spec_file'
    end

    def help(...) = self.class.help(...)
    def params(...) = self.class.params(...)
    def example(...) = self.class.example(...)
    def schema(...) = self.class.schema(...)
    def description(...) = self.class.description(...)
    def responses(...) = self.class.responses(...)

    # --- Public HTTP verbs ---

    # Standard HTTP verbs return the raw response body (parsed JSON hash).
    # Use these when you want full control.

    def get(path, params: {}, headers: {})
      perform_request(http_method: :get, path: path, query_params: params, headers: headers)
    end

    def post(path, body: {}, params: {}, headers: {})
      perform_request(http_method: :post, path: path, query_params: params, body: body, headers: headers)
    end

    def put(path, body: {}, params: {}, headers: {})
      perform_request(http_method: :put, path: path, query_params: params, body: body, headers: headers)
    end

    def patch(path, body: {}, params: {}, headers: {})
      perform_request(http_method: :patch, path: path, query_params: params, body: body, headers: headers)
    end

    def delete(path, params: {}, headers: {})
      perform_request(http_method: :delete, path: path, query_params: params, headers: headers)
    end

    # --- OCS convenience ---
    # These unwrap the {"ocs": {"meta": ..., "data": ...}} envelope and return just "data".

    def ocs_get(path, params: {}, headers: {})
      unwrap_ocs(get(path, params: params.merge(format: :json), headers: headers))
    end

    def ocs_post(path, body: {}, params: {}, headers: {})
      unwrap_ocs(post(path, body: body, params: params.merge(format: :json), headers: headers))
    end

    def ocs_put(path, body: {}, params: {}, headers: {})
      unwrap_ocs(put(path, body: body, params: params.merge(format: :json), headers: headers))
    end

    def ocs_delete(path, params: {}, headers: {})
      unwrap_ocs(delete(path, params: params.merge(format: :json), headers: headers))
    end

    # --- OpenAPI introspection (class methods) ---

    def self.openapi
      @openapi ||= OpenAPIParser.load(openapi_spec_file, strict_reference_validation: false)
    end

    def self.routes
      @routes ||= openapi.paths.path.keys
    end

    def self.base_api_url
      openapi.servers&.first&.url
    end

    def self.help(raw_path = '')
      raw_path.to_s == 'all' ? help_all : help_path(raw_path)

      return unless raw_path.to_s.empty? || raw_path.to_s == '/'

      puts 'Available Commands:'
      puts '- help(path)        # Navigate API paths'
      puts '- help(:all)        # List all endpoints'
      puts '- params(path)      # View parameters'
      puts '- example(path)     # View examples'
      puts '- schema(path)      # View request/response schemas'
      puts '- description(path) # View endpoint descriptions'
      puts '- responses(path)   # View response codes'
      puts
    end

    def self.help_all
      all_actions = routes
                    .lazy
                    .flat_map { |route_path| extract_operations(route_path) }
                    .force

      print_header(heading: 'All API Actions', path: '')
      all_actions.each do |method, node|
        puts "- #{method.ljust(6)} #{node[:path]}"
      end
      puts
    end

    def self.help_path(raw_path)
      path = normalize_api_path(raw_path)
      actions = actions_for_path(path)
      directories = directories_for_path(path)

      print_header(heading: 'Help Page for', path: path)

      puts 'Actions:'
      actions.each do |method, node|
        puts "- #{method.ljust(6)} #{node[:path]}"
      end
      puts
      puts 'Directories:'
      directories.each { |x| puts "- #{x.gsub('//', '/')}" }
      puts
    end

    def self.params(raw_path)
      path, operations = find_path_operations(raw_path)

      print_header(heading: 'Parameters for', path: path)

      operations.each do |method, operation|
        puts "#{method}:"
        params = operation.parameters&.map do |param|
          {
            name: param.name,
            in: param.in,
            required: param.required || false,
            type: param.schema&.type,
            description: param.description
          }
        end || []

        if params.empty?
          puts '  No parameters'
        else
          params.each do |p|
            required = p[:required] ? '*' : ' '
            puts "  #{required} #{p[:name]} (#{p[:in]}) - #{p[:type]}"
            puts "      #{p[:description]}" if p[:description]
          end
        end
        puts
      end
    end

    def self.example(raw_path)
      path, operations = find_path_operations(raw_path)

      print_header(heading: 'Examples for', path: path)

      operations.each do |method, operation|
        puts "#{method} #{path}:"
        puts

        if operation.request_body
          content = operation.request_body.content['application/json']
          ex = content&.example || content&.schema&.example
          if ex
            puts '  Request Body:'
            puts(JSON.pretty_generate(ex).lines.map { |l| "    #{l}" })
            puts
          end
        end

        operation.responses&.each do |status, response|
          content = response.content&.[]('application/json')
          ex = content&.example || content&.schema&.example
          next unless ex

          puts "  Response (#{status}):"
          puts(JSON.pretty_generate(ex).lines.map { |l| "    #{l}" })
          puts
        end
        puts
      end
    end

    def self.schema(raw_path)
      path, operations = find_path_operations(raw_path)

      print_header(heading: 'Schema for', path: path)

      operations.each do |method, operation|
        puts "#{method} #{path}:"
        puts

        if operation.request_body
          content = operation.request_body.content['application/json']
          if content&.schema
            puts '  Request Body Schema:'
            display_schema(content.schema, indent: 4)
            puts
          end
        end

        operation.responses&.each do |status, response|
          content = response.content&.[]('application/json')
          next unless content&.schema

          puts "  Response Schema (#{status}):"
          display_schema(content.schema, indent: 4)
          puts
        end
        puts
      end
    end

    def self.description(raw_path)
      path, operations = find_path_operations(raw_path)

      print_header(heading: 'Description for', path: path)

      operations.each do |method, operation|
        puts "#{method} #{path}:"
        puts
        puts "  Summary: #{operation.summary}" if operation.summary
        puts
        if operation.description
          puts '  Description:'
          puts operation.description.lines.map { |l| "    #{l}" }.join
        end
        puts
      end
    end

    def self.responses(raw_path)
      path, operations = find_path_operations(raw_path)

      print_header(heading: 'Responses for', path: path)

      operations.each do |method, operation|
        puts "#{method} #{path}:"
        puts
        operation.responses&.each do |status, response|
          puts "  #{status}: #{response.description}"
        end
        puts
      end
    end

    private

    def perform_request(http_method:, path:, query_params: nil, body: nil, headers: {})
      @connection.headers.clear
      apply_authentication_headers(@connection.headers)
      @connection.headers.merge!(@default_headers)
      @connection.headers.merge!(headers.transform_keys(&:to_s)) if headers && !headers.empty?

      response = @connection.send(http_method) do |request|
        request.url(path)
        request.params.update(query_params) if query_params && !query_params.empty?
        request.body = body unless body.nil?
      end

      if @raise_on_error && !response.status.between?(200, 299)
        raise Nc::Error.new(
          "HTTP #{response.status}: #{safe_preview(response.body)}",
          status_code: response.status,
          response_body: response.body
        )
      end

      response.body
    end

    def apply_authentication_headers(header_hash)
      if @access_token
        header_hash['Authorization'] = "Bearer #{@access_token}"
      elsif @username && @password
        header_hash['Authorization'] = "Basic #{Base64.strict_encode64("#{@username}:#{@password}")}"
      end
      header_hash['Cookie'] = @cookie if @cookie
      header_hash['OCS-APIRequest'] = 'true'
      header_hash['Accept'] = 'application/json'
    end

    def unwrap_ocs(response_body)
      return [] if response_body.nil? || response_body.empty?

      ocs = response_body.dig('ocs')
      raise Nc::Error.new('Response is not OCS format', response_body: response_body) unless ocs

      meta = ocs['meta']
      data = ocs['data']

      if meta && meta['status'] != 'ok'
        statuscode = meta['statuscode']
        case statuscode
        when 404, 998
          raise Nc::NotFoundError.new(meta, response_body: response_body)
        when 304
          raise Nc::NotModifiedError.new(meta, response_body: response_body)
        when 403
          if meta['message'].to_s.downcase.include?('password confirmation')
            raise Nc::PasswordConfirmationRequired.new(meta, response_body: response_body)
          end

          raise Nc::OcsError.new(meta, response_body: response_body)
        else
          raise Nc::OcsError.new(meta, response_body: response_body)
        end
      end

      data
    end

    def safe_preview(body)
      body.is_a?(String) ? body : JSON.dump(body)
    rescue StandardError
      body.inspect
    end

    # --- OpenAPI class-level helpers ---

    def self.print_header(heading:, path:)
      path = normalize_api_path(path)
      heading_length = heading.length + 1
      padding_length = heading_length - 1

      puts "**#{' * ' * (heading_length + [0, path.length - heading_length].max)}**"
      puts "* #{heading}:#{' ' * [0, (path.length - heading_length)].max} *"
      puts "* #{path.empty? ? '/' : path}#{' ' * [0, [padding_length, (heading_length - path.length)].min].max} *"
      puts "**#{' * ' * (heading_length + [0, path.length - heading_length].max)}**"
      puts
    end

    def self.routes_starting_with(prefix)
      routes.select { |route| route.start_with?(prefix) }
    end

    def self.actions_for_path(path)
      routes_starting_with(path)
        .select { |route_path| is_action_at_level?(path, route_path) }
        .flat_map { |route_path| extract_operations(route_path) }
    end

    def self.directories_for_path(path)
      routes_starting_with(path)
        .lazy
        .map { |route_path| first_directory_segment(path, route_path) }
        .compact
        .uniq
        .force
    end

    def self.is_action_at_level?(prefix, route_path)
      remaining_segments(prefix, route_path).all? { |seg| parameter_segment?(seg) }
    end

    def self.remaining_segments(prefix, route_path)
      route_path.sub(/^#{Regexp.escape(prefix)}/, '').split('/').reject(&:empty?)
    end

    def self.parameter_segment?(segment)
      segment.start_with?('{') && segment.end_with?('}')
    end

    def self.first_directory_segment(prefix, route_path)
      segments = remaining_segments(prefix, route_path)
      first_non_param_index = segments.find_index { |seg| !parameter_segment?(seg) }
      return nil if first_non_param_index.nil?

      [prefix, *segments[0..first_non_param_index]].reject(&:empty?).join('/')
    end

    def self.extract_operations(route_path)
      path_item = openapi.paths.path[route_path]

      HTTP_METHODS
        .lazy
        .select { |method| path_item.respond_to?(method) && !path_item.send(method).nil? }
        .map { |method| [method.upcase, { path: route_path, operation: path_item.send(method) }] }
        .force
    end

    def self.find_path_operations(raw_path)
      path = normalize_api_path(raw_path)
      matching_route = routes.find { |route| route == path }
      raise "Path not found: #{path}" unless matching_route

      path_item = openapi.paths.path[matching_route]

      operations = HTTP_METHODS
                   .select { |method| path_item.respond_to?(method) && !path_item.send(method).nil? }
                   .map { |method| [method.upcase, path_item.send(method)] }

      [matching_route, operations]
    end

    def self.normalize_api_path(raw_path)
      path = raw_path.to_s.sub(%r{/$}, '').strip
      path = "/#{path}" unless path.start_with?('/')
      path
    end

    def self.display_schema(schema, indent: 0)
      spaces = ' ' * indent

      puts "#{spaces}type: #{schema.type}" if schema.type
      puts "#{spaces}required: #{schema.required.join(', ')}" if schema.required&.any?

      if schema.properties
        puts "#{spaces}properties:"
        schema.properties.each do |name, prop|
          puts "#{spaces}  #{name}:"
          display_schema(prop, indent: indent + 4)
        end
      end

      puts "#{spaces}description: #{schema.description}" if schema.description
      puts "#{spaces}example: #{schema.example}" if schema.example
      puts "#{spaces}enum: #{schema.enum.join(', ')}" if schema.enum

      return unless schema.items

      puts "#{spaces}items:"
      display_schema(schema.items, indent: indent + 2)
    end
  end
end
