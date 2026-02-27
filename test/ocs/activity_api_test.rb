require_relative '../test_helper'

class ActivityApiTest < NextcloudTestCase
  def setup
    @api = build_ocs_api(Nc::ActivityApi)
  end

  def test_get_activities
    VCR.use_cassette('ocs/activity/get_activities') do
      result = @api.get_activities
      assert_kind_of Array, result
    end
  end

  def test_get_activities_with_limit
    VCR.use_cassette('ocs/activity/get_activities_limit') do
      result = @api.get_activities(limit: 5)
      assert_kind_of Array, result
      assert result.length <= 5
    end
  end

  def test_get_filters
    VCR.use_cassette('ocs/activity/get_filters') do
      result = @api.get_filters
      assert_kind_of Array, result
      # Should have at least 'all' filter
      assert(result.any? { |f| %w[all by].include?(f['id']) })
    end
  end

  def test_get_activities_with_filter_id
    VCR.use_cassette('ocs/activity/get_activities_filter') do
      result = @api.get_activities(filter_id: 'all')
      assert_kind_of Array, result
    end
  end
end
