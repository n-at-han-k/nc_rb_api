require_relative '../test_helper'

class TrashbinApiTest < NextcloudTestCase
  def setup
    @trashbin = build_dav_api(Nc::TrashbinApi)
    @files = build_dav_api(Nc::FilesApi)
  end

  def test_list_trashbin
    VCR.use_cassette('webdav/trashbin/list') do
      result = @trashbin.list
      assert_kind_of Array, result
    end
  end

  def test_delete_and_list_trashbin
    VCR.use_cassette('webdav/trashbin/delete_and_list') do
      # Upload then delete a file (sends to trash)
      @files.upload('trash-test.txt', 'trash test content', content_type: 'text/plain')
      @files.delete('trash-test.txt')

      # List trashbin — should contain our file
      items = @trashbin.list
      assert_kind_of Array, items
      trash_item = items.find do |item|
        item[:properties]&.[]('trashbin-filename')&.include?('trash-test')
      end
      assert trash_item, 'Expected to find deleted file in trashbin'
    end
  end

  def test_restore_from_trashbin
    VCR.use_cassette('webdav/trashbin/restore') do
      # Upload and delete
      @files.upload('restore-test.txt', 'restore me', content_type: 'text/plain')
      @files.delete('restore-test.txt')

      # Find in trash
      items = @trashbin.list
      trash_item = items.find do |item|
        item[:properties]&.[]('trashbin-filename')&.include?('restore-test')
      end
      assert trash_item, 'Expected to find deleted file in trashbin'

      # Extract the trash path from href
      trash_href = trash_item[:href]
      # The trash path is relative to /remote.php/dav/
      trash_path = trash_href.sub(%r{^.*/trashbin/#{NC_TEST_USER}/}, '')

      # Restore
      status = @trashbin.restore(trash_path, 'restore-test.txt')
      assert_includes [201, 204], status

      # Verify restored
      stat = @files.stat('restore-test.txt')
      assert_kind_of Hash, stat

      # Cleanup
      @files.delete('restore-test.txt')
    end
  end

  def test_cleanup_trashbin
    VCR.use_cassette('webdav/trashbin/cleanup') do
      # Upload and delete a file to ensure trash has something
      @files.upload('cleanup-test.txt', 'cleanup', content_type: 'text/plain')
      @files.delete('cleanup-test.txt')

      # Cleanup (empty) the trashbin
      status = @trashbin.cleanup
      assert_equal 204, status

      # Trashbin should be empty now
      items = @trashbin.list
      assert_equal 0, items.length
    end
  end
end
