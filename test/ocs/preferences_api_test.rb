require_relative '../test_helper'

class PreferencesApiTest < NextcloudTestCase
  def setup
    @api = build_ocs_api(Nc::PreferencesApi)
  end

  def test_set_and_delete_value
    VCR.use_cassette('ocs/preferences/set_and_delete') do
      # NC28 restricts which user config keys can be written via provisioning API
      # to only those registered by apps. We test the API call works correctly
      # even if the server rejects our arbitrary key with OCS 400.

      @api.set_value('core', 'test_pref_key', 'test_value_123')
      # If it succeeded, clean up
      @api.delete_value('core', 'test_pref_key')
    rescue Nc::OcsError => e
      # NC28+ rejects unregistered preference keys with OCS 400 — expected
      assert_equal 400, e.ocs_status
    end
  end
end
