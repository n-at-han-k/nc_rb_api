require_relative '../test_helper'

class UsersApiTest < NextcloudTestCase
  def setup
    @api = build_ocs_api(Nc::UsersApi)
  end

  def test_list_users
    VCR.use_cassette('ocs/users/list_users') do
      result = @api.list_users
      assert_kind_of Hash, result
      assert_includes result.keys, 'users'
      assert_kind_of Array, result['users']
      assert_includes result['users'], 'admin'
    end
  end

  def test_get_current_user
    VCR.use_cassette('ocs/users/get_current_user') do
      result = @api.get_current_user
      assert_kind_of Hash, result
      assert_equal 'admin', result['id']
      assert result.key?('email')
      assert result.key?('displayname')
    end
  end

  def test_get_user
    VCR.use_cassette('ocs/users/get_user') do
      result = @api.get_user('admin')
      assert_kind_of Hash, result
      assert_equal 'admin', result['id']
    end
  end

  def test_create_and_delete_user
    VCR.use_cassette('ocs/users/create_and_delete_user') do
      # Create
      result = @api.create_user('testuser42', password: 'TestPass123!')
      # OCS create returns empty array or nil on success
      refute_nil result

      # Verify exists
      users = @api.list_users
      assert_includes users['users'], 'testuser42'

      # Delete
      @api.delete_user('testuser42')

      # Verify gone
      users = @api.list_users
      refute_includes users['users'], 'testuser42'
    end
  end

  def test_enable_disable_user
    VCR.use_cassette('ocs/users/enable_disable_user') do
      # Create a user to test with
      @api.create_user('toggleuser', password: 'TestPass123!')

      @api.disable_user('toggleuser')
      user = @api.get_user('toggleuser')
      assert_equal false, user['enabled']

      @api.enable_user('toggleuser')
      user = @api.get_user('toggleuser')
      # Nextcloud returns enabled as true or string "true" depending on version
      assert user['enabled']

      # Cleanup
      @api.delete_user('toggleuser')
    end
  end

  def test_edit_user
    VCR.use_cassette('ocs/users/edit_user') do
      @api.create_user('edituser', password: 'TestPass123!')

      @api.edit_user('edituser', key: 'displayname', value: 'Edited Display Name')
      user = @api.get_user('edituser')
      assert_equal 'Edited Display Name', user['displayname']

      # Cleanup
      @api.delete_user('edituser')
    end
  end

  def test_editable_fields
    VCR.use_cassette('ocs/users/editable_fields') do
      result = @api.editable_fields
      assert_kind_of Array, result
    end
  end

  def test_list_users_with_search
    VCR.use_cassette('ocs/users/list_users_search') do
      result = @api.list_users(search: 'admin')
      assert_kind_of Hash, result
      assert_includes result['users'], 'admin'
    end
  end
end
