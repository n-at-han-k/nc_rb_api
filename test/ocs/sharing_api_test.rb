require_relative '../test_helper'

class SharingApiTest < NextcloudTestCase
  def setup
    @api = build_ocs_api(Nc::SharingApi)
    @files = build_dav_api(Nc::FilesApi)
  end

  def test_list_shares
    VCR.use_cassette('ocs/sharing/list_shares') do
      result = @api.list_shares
      assert_kind_of Array, result
    end
  end

  def test_create_get_delete_public_link
    VCR.use_cassette('ocs/sharing/create_get_delete_link') do
      # Upload a file to share
      @files.upload('share-test.txt', 'hello sharing', content_type: 'text/plain')

      # Create public link share (share_type 3 = public link)
      share = @api.create_share(path: '/share-test.txt', share_type: 3)
      assert_kind_of Hash, share
      share_id = share['id']
      assert share_id
      assert share['url']
      assert share['token']

      # Get share by ID
      fetched = @api.get_share(share_id)
      # get_share wraps in array
      share_data = fetched.is_a?(Array) ? fetched.first : fetched
      assert_equal share_id.to_s, share_data['id'].to_s

      # Delete share
      @api.delete_share(share_id)

      # Cleanup file
      @files.delete('share-test.txt')
    end
  end

  def test_update_share
    VCR.use_cassette('ocs/sharing/update_share') do
      @files.upload('share-update.txt', 'update test', content_type: 'text/plain')

      share = @api.create_share(path: '/share-update.txt', share_type: 3)
      share_id = share['id']

      # Update: add a note
      updated = @api.update_share(share_id, note: 'Test note from Ruby')
      assert_kind_of Hash, updated

      # Cleanup
      @api.delete_share(share_id)
      @files.delete('share-update.txt')
    end
  end

  def test_get_pending
    VCR.use_cassette('ocs/sharing/get_pending') do
      result = @api.get_pending
      assert_kind_of Array, result
    end
  end

  def test_get_deleted
    VCR.use_cassette('ocs/sharing/get_deleted') do
      result = @api.get_deleted
      assert_kind_of Array, result
    end
  end

  def test_list_shares_for_path
    VCR.use_cassette('ocs/sharing/list_shares_path') do
      @files.upload('share-path-test.txt', 'path test', content_type: 'text/plain')

      share = @api.create_share(path: '/share-path-test.txt', share_type: 3)

      shares = @api.list_shares(path: '/share-path-test.txt')
      assert_kind_of Array, shares
      assert(shares.any? { |s| s['id'].to_s == share['id'].to_s })

      # Cleanup
      @api.delete_share(share['id'])
      @files.delete('share-path-test.txt')
    end
  end
end
