require_relative '../test_helper'

class WeatherStatusApiTest < NextcloudTestCase
  def setup
    @api = build_ocs_api(Nc::WeatherStatusApi)
  end

  def test_get_location
    VCR.use_cassette('ocs/weather_status/get_location') do
      result = @api.get_location
      assert_kind_of Hash, result
    end
  end

  def test_set_mode
    VCR.use_cassette('ocs/weather_status/set_mode') do
      result = @api.set_mode(1)
      assert_kind_of Hash, result
      assert result.key?('success')
    end
  end

  def test_get_favorites
    VCR.use_cassette('ocs/weather_status/get_favorites') do
      result = @api.get_favorites
      # Favorites may be empty array or hash
      assert [Array, Hash].include?(result.class)
    end
  end

  def test_set_location
    VCR.use_cassette('ocs/weather_status/set_location') do
      result = @api.set_location(lat: 40.7128, lon: -74.0060)
      assert_kind_of Hash, result
    end
  end
end
