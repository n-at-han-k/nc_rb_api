require_relative 'test_helper'

class ClientTest < NextcloudTestCase
  def setup
    @client = build_client
  end

  def test_client_initializes_all_apis
    assert_kind_of Nc::UsersApi, @client.users
    assert_kind_of Nc::UsersGroupsApi, @client.groups
    assert_kind_of Nc::SharingApi, @client.sharing
    assert_kind_of Nc::UserStatusApi, @client.user_status
    assert_kind_of Nc::AppsApi, @client.apps
    assert_kind_of Nc::NotificationsApi, @client.notifications
    assert_kind_of Nc::ActivityApi, @client.activity
    assert_kind_of Nc::NotesApi, @client.notes
    assert_kind_of Nc::TalkApi, @client.talk
    assert_kind_of Nc::WeatherStatusApi, @client.weather_status
    assert_kind_of Nc::WebhooksApi, @client.webhooks
    assert_kind_of Nc::PreferencesApi, @client.preferences
    assert_kind_of Nc::FilesApi, @client.files
    assert_kind_of Nc::TrashbinApi, @client.trashbin
    assert_kind_of Nc::VersionsApi, @client.versions
    assert_kind_of Nc::TagsApi, @client.tags
  end

  def test_server_status
    VCR.use_cassette('client/server_status') do
      status = @client.server_status
      assert_kind_of Hash, status
      assert status.key?('installed')
      assert status.key?('version')
      assert status.key?('versionstring')
      assert_equal true, status['installed']
    end
  end

  def test_capabilities
    VCR.use_cassette('client/capabilities') do
      caps = @client.capabilities
      assert_kind_of Hash, caps
      assert caps.key?('version')
      assert caps.key?('capabilities')
    end
  end

  def test_client_delegates_to_sub_apis
    VCR.use_cassette('client/delegates') do
      # Users API via client
      users = @client.users.list_users
      assert_kind_of Hash, users
      assert_includes users['users'], 'admin'

      # Files API via client
      entries = @client.files.listdir('/')
      assert_kind_of Array, entries
    end
  end
end
