require_relative '../test_helper'

class FilesApiTest < NextcloudTestCase
  def setup
    @api = build_dav_api(Nc::FilesApi)
  end

  def test_listdir_root
    VCR.use_cassette('webdav/files/listdir_root') do
      result = @api.listdir('/')
      assert_kind_of Array, result
      # Root should have some default folders (Documents, Photos, etc.)
      assert result.length > 0
      # Each entry should be a hash with :href and :properties
      first = result.first
      assert_kind_of Hash, first
      assert first.key?(:href)
      assert first.key?(:properties)
    end
  end

  def test_upload_and_download
    VCR.use_cassette('webdav/files/upload_download') do
      content = 'Hello from Ruby test!'

      # Upload
      result = @api.upload('ruby-test-file.txt', content, content_type: 'text/plain')
      assert_kind_of Hash, result
      assert result[:status]

      # Download
      downloaded = @api.download('ruby-test-file.txt')
      assert_equal content, downloaded

      # Cleanup
      @api.delete('ruby-test-file.txt')
    end
  end

  def test_stat
    VCR.use_cassette('webdav/files/stat') do
      @api.upload('stat-test.txt', 'stat test content', content_type: 'text/plain')

      result = @api.stat('stat-test.txt')
      assert_kind_of Hash, result
      assert result[:properties]
      assert result[:properties]['getetag']
      assert result[:properties]['getcontentlength']

      # Cleanup
      @api.delete('stat-test.txt')
    end
  end

  def test_mkdir_and_listdir
    VCR.use_cassette('webdav/files/mkdir_listdir') do
      # Create directory
      status = @api.mkdir('ruby-test-dir')
      assert_equal 201, status

      # List it
      entries = @api.listdir('ruby-test-dir')
      assert_kind_of Array, entries
      assert_equal 0, entries.length # empty dir

      # Upload a file inside
      @api.upload('ruby-test-dir/nested.txt', 'nested content', content_type: 'text/plain')

      # List again
      entries = @api.listdir('ruby-test-dir')
      assert_equal 1, entries.length

      # Cleanup
      @api.delete('ruby-test-dir')
    end
  end

  def test_makedirs
    VCR.use_cassette('webdav/files/makedirs') do
      @api.makedirs('deep/nested/path')

      # Verify exists
      result = @api.stat('deep/nested/path')
      assert_kind_of Hash, result
      assert_equal 'collection', result[:properties]['resourcetype']

      # Cleanup
      @api.delete('deep')
    end
  end

  def test_move
    VCR.use_cassette('webdav/files/move') do
      @api.upload('move-src.txt', 'move test', content_type: 'text/plain')

      status = @api.move('move-src.txt', 'move-dest.txt')
      assert_includes [201, 204], status

      # Verify dest exists
      result = @api.stat('move-dest.txt')
      assert_kind_of Hash, result

      # Verify src is gone
      assert_raises(Nc::DavNotFoundError) do
        @api.stat('move-src.txt')
      end

      # Cleanup
      @api.delete('move-dest.txt')
    end
  end

  def test_copy
    VCR.use_cassette('webdav/files/copy') do
      @api.upload('copy-src.txt', 'copy test', content_type: 'text/plain')

      status = @api.copy('copy-src.txt', 'copy-dest.txt')
      assert_includes [201, 204], status

      # Both should exist
      src = @api.stat('copy-src.txt')
      dest = @api.stat('copy-dest.txt')
      assert_kind_of Hash, src
      assert_kind_of Hash, dest

      # Cleanup
      @api.delete('copy-src.txt')
      @api.delete('copy-dest.txt')
    end
  end

  def test_set_and_list_favorites
    VCR.use_cassette('webdav/files/favorites') do
      @api.upload('fav-test.txt', 'favorite test', content_type: 'text/plain')

      # Set favorite
      @api.set_favorite('fav-test.txt')

      # List favorites
      favorites = @api.list_favorites
      assert_kind_of Array, favorites
      assert(favorites.any? { |f| f[:href]&.include?('fav-test.txt') })

      # Unset favorite
      @api.unset_favorite('fav-test.txt')

      # Verify removed from favorites
      favorites = @api.list_favorites
      refute(favorites.any? { |f| f[:href]&.include?('fav-test.txt') })

      # Cleanup
      @api.delete('fav-test.txt')
    end
  end

  def test_delete_nonexistent_raises
    VCR.use_cassette('webdav/files/delete_nonexistent') do
      assert_raises(Nc::DavNotFoundError) do
        @api.delete('nonexistent-file-xyz-123.txt')
      end
    end
  end
end
