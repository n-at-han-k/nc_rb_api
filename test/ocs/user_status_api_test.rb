require_relative '../test_helper'

class UserStatusApiTest < NextcloudTestCase
  def setup
    @api = build_ocs_api(Nc::UserStatusApi)
  end

  def test_get_current
    VCR.use_cassette('ocs/user_status/get_current') do
      # Fresh NC instance has no status; set one first, then get it
      @api.set_status_type('online')
      result = @api.get_current
      assert_kind_of Hash, result
      assert_equal 'admin', result['userId']
    end
  end

  def test_get_predefined
    VCR.use_cassette('ocs/user_status/get_predefined') do
      result = @api.get_predefined
      assert_kind_of Array, result
      # Nextcloud ships with predefined statuses like "In a meeting", "Commuting", etc.
      assert result.length > 0
    end
  end

  def test_set_status_type
    VCR.use_cassette('ocs/user_status/set_status_type') do
      result = @api.set_status_type('away')
      assert_kind_of Hash, result
      assert_equal 'away', result['status']

      # Reset to online
      @api.set_status_type('online')
    end
  end

  def test_set_custom_and_clear
    VCR.use_cassette('ocs/user_status/set_custom_and_clear') do
      result = @api.set_custom(message: 'Testing from Ruby')
      assert_kind_of Hash, result
      assert_equal 'Testing from Ruby', result['message']

      # Clear
      @api.clear_message

      current = @api.get_current
      assert_nil current['message']
    end
  end

  def test_list_statuses
    VCR.use_cassette('ocs/user_status/list_statuses') do
      result = @api.list_statuses
      assert_kind_of Array, result
    end
  end

  def test_set_predefined
    VCR.use_cassette('ocs/user_status/set_predefined') do
      # Get predefined statuses first
      predefined = @api.get_predefined
      if predefined.any?
        first_id = predefined.first['id']
        result = @api.set_predefined(message_id: first_id)
        assert_kind_of Hash, result

        # Clear
        @api.clear_message
      end
    end
  end
end
