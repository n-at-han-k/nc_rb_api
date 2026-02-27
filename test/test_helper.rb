require 'bundler/setup'
require 'minitest/autorun'
require 'vcr'
require 'webmock/minitest'
require 'nc'

# Default test credentials — match docker-compose.test.yml
NC_TEST_URL      = ENV.fetch('NC_TEST_URL', 'http://localhost:8080')
NC_TEST_USER     = ENV.fetch('NC_TEST_USER', 'admin')
NC_TEST_PASSWORD = ENV.fetch('NC_TEST_PASSWORD', 'admin')

VCR.configure do |config|
  config.cassette_library_dir = File.expand_path('cassettes', __dir__)
  config.hook_into :webmock
  config.default_cassette_options = {
    record: ENV.fetch('VCR_RECORD_MODE', 'none').to_sym,
    match_requests_on: %i[method uri body],
    decode_compressed_response: true
  }

  # Filter sensitive data
  config.filter_sensitive_data('<REDACTED_AUTH>') do |interaction|
    interaction.request.headers['Authorization']&.first
  end

  # Allow localhost connections when recording
  config.ignore_localhost = false
end

# Base test class with helpers
class NextcloudTestCase < Minitest::Test
  private

  def build_client
    Nc::Client.new(
      url: NC_TEST_URL,
      username: NC_TEST_USER,
      password: NC_TEST_PASSWORD
    )
  end

  def build_ocs_api(klass)
    klass.new(
      base_url: NC_TEST_URL,
      username: NC_TEST_USER,
      password: NC_TEST_PASSWORD
    )
  end

  def build_dav_api(klass)
    klass.new(
      base_url: NC_TEST_URL,
      username: NC_TEST_USER,
      password: NC_TEST_PASSWORD
    )
  end
end
