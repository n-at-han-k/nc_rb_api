require_relative '../test_helper'

class UsersGroupsApiTest < NextcloudTestCase
  def setup
    @api = build_ocs_api(Nc::UsersGroupsApi)
  end

  def test_list_groups
    VCR.use_cassette('ocs/groups/list_groups') do
      result = @api.list_groups
      assert_kind_of Hash, result
      assert_includes result.keys, 'groups'
      assert_kind_of Array, result['groups']
      assert_includes result['groups'], 'admin'
    end
  end

  def test_list_groups_details
    VCR.use_cassette('ocs/groups/list_groups_details') do
      result = @api.list_groups_details
      assert_kind_of Hash, result
      assert_includes result.keys, 'groups'
    end
  end

  def test_create_get_members_delete_group
    VCR.use_cassette('ocs/groups/create_get_delete') do
      # Create group
      @api.create_group('test-group-42')

      # Verify it exists
      groups = @api.list_groups
      assert_includes groups['groups'], 'test-group-42'

      # Get members (should be empty)
      members = @api.get_members('test-group-42')
      assert_kind_of Hash, members

      # Delete group
      @api.delete_group('test-group-42')

      # Verify gone
      groups = @api.list_groups
      refute_includes groups['groups'], 'test-group-42'
    end
  end

  def test_edit_group
    VCR.use_cassette('ocs/groups/edit_group') do
      @api.create_group('rename-group')
      @api.edit_group('rename-group', key: 'displayname', value: 'Renamed Group')

      # Cleanup
      @api.delete_group('rename-group')
    end
  end

  def test_add_remove_user_from_group
    VCR.use_cassette('ocs/groups/add_remove_user') do
      users_api = build_ocs_api(Nc::UsersApi)

      @api.create_group('membership-group')
      users_api.create_user('grouptest-user', password: 'TestPass123!')

      # Add user to group
      users_api.add_to_group('grouptest-user', 'membership-group')

      # Verify membership
      members = @api.get_members('membership-group')
      assert_includes Array(members['users']), 'grouptest-user'

      # Remove user from group
      users_api.remove_from_group('grouptest-user', 'membership-group')

      # Cleanup
      users_api.delete_user('grouptest-user')
      @api.delete_group('membership-group')
    end
  end
end
