module Nc
  class Error < StandardError
    attr_reader :status_code, :response_body

    def initialize(message = nil, status_code: nil, response_body: nil)
      @status_code = status_code
      @response_body = response_body
      super(message || "Nextcloud API error (HTTP #{status_code})")
    end
  end

  class OcsError < Error
    attr_reader :ocs_status, :ocs_message

    def initialize(ocs_meta, status_code: nil, response_body: nil)
      @ocs_status = ocs_meta['statuscode']
      @ocs_message = ocs_meta['message']
      super(
        "OCS error #{@ocs_status}: #{@ocs_message}",
        status_code: status_code,
        response_body: response_body
      )
    end
  end

  class NotFoundError < OcsError; end
  class NotModifiedError < OcsError; end
  class PasswordConfirmationRequired < OcsError; end

  class DavError < Error
    attr_reader :dav_status

    def initialize(message = nil, status_code: nil, dav_status: nil, response_body: nil)
      @dav_status = dav_status
      super(
        message || "WebDAV error (HTTP #{status_code})",
        status_code: status_code,
        response_body: response_body
      )
    end
  end

  class DavNotFoundError < DavError; end
  class DavConflictError < DavError; end
end
