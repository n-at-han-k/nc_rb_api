require_relative '../test_helper'

class NotificationsApiTest < NextcloudTestCase
  def setup
    @api = build_ocs_api(Nc::NotificationsApi)
  end

  def test_get_all
    VCR.use_cassette('ocs/notifications/get_all') do
      result = @api.get_all
      assert_kind_of Array, result
    end
  end

  def test_delete_all
    VCR.use_cassette('ocs/notifications/delete_all') do
      result = @api.delete_all
      # delete_all returns empty data on success
      assert [[], nil, ''].include?(result) || result.is_a?(Array)
    end
  end
end
