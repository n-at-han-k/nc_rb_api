require_relative '../test_helper'

class AppsApiTest < NextcloudTestCase
  def setup
    @api = build_ocs_api(Nc::AppsApi)
  end

  def test_list_apps
    VCR.use_cassette('ocs/apps/list_apps') do
      result = @api.list_apps
      assert_kind_of Hash, result
      assert_includes result.keys, 'apps'
      assert_kind_of Array, result['apps']
      assert result['apps'].length > 0
    end
  end

  def test_list_enabled_apps
    VCR.use_cassette('ocs/apps/list_enabled') do
      result = @api.list_apps(filter: 'enabled')
      assert_kind_of Hash, result
      assert_kind_of Array, result['apps']
    end
  end

  def test_list_disabled_apps
    VCR.use_cassette('ocs/apps/list_disabled') do
      result = @api.list_apps(filter: 'disabled')
      assert_kind_of Hash, result
      # NC28 may return apps as Hash {"0"=>"name",...} or Array
      assert [Array, Hash].include?(result['apps'].class), "Expected Array or Hash, got #{result['apps'].class}"
    end
  end

  def test_installed?
    VCR.use_cassette('ocs/apps/installed') do
      # 'activity' is always installed (note: 'files' is core, not listed as an app)
      assert @api.installed?('activity')
    end
  end

  def test_enabled?
    VCR.use_cassette('ocs/apps/enabled') do
      # 'activity' is always enabled
      assert @api.enabled?('activity')
    end
  end

  def test_disabled?
    VCR.use_cassette('ocs/apps/disabled') do
      # 'activity' should not be disabled
      refute @api.disabled?('activity')
    end
  end

  def test_enable_disable_app
    VCR.use_cassette('ocs/apps/enable_disable') do
      # Disable an optional app, then re-enable it
      # 'weather_status' is usually safe to toggle
      @api.disable_app('weather_status')
      assert @api.disabled?('weather_status')

      @api.enable_app('weather_status')
      assert @api.enabled?('weather_status')
    end
  end
end
