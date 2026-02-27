require_relative '../test_helper'

class VersionsApiTest < NextcloudTestCase
  def setup
    @versions = build_dav_api(Nc::VersionsApi)
    @files = build_dav_api(Nc::FilesApi)
  end

  def test_list_versions
    VCR.use_cassette('webdav/versions/list') do
      # Upload a file
      @files.upload('version-test.txt', 'version 1', content_type: 'text/plain')

      # Get file_id from stat
      stat = @files.stat('version-test.txt')
      file_id = stat[:properties]['fileid']
      assert file_id, 'Expected fileid in stat response'

      # Upload again to create a version
      @files.upload('version-test.txt', 'version 2', content_type: 'text/plain')

      # List versions
      versions = @versions.list(file_id)
      assert_kind_of Array, versions
      # Should have at least one version (the original content)
      assert versions.length >= 1, "Expected at least 1 version, got #{versions.length}"

      # Cleanup
      @files.delete('version-test.txt')
    end
  end

  def test_restore_version
    VCR.use_cassette('webdav/versions/restore') do
      # Upload initial version
      @files.upload('version-restore.txt', 'original content', content_type: 'text/plain')

      # Get file_id
      stat = @files.stat('version-restore.txt')
      file_id = stat[:properties]['fileid']

      # Upload new version
      @files.upload('version-restore.txt', 'updated content', content_type: 'text/plain')

      # Verify current content
      current = @files.download('version-restore.txt')
      assert_equal 'updated content', current

      # List versions
      versions = @versions.list(file_id)
      if versions.any?
        # Get the version ID from the href
        version_href = versions.first[:href]
        version_id = version_href.split('/').last

        # Restore
        status = @versions.restore(file_id, version_id)
        assert_includes [201, 204], status

        # Verify content restored
        restored = @files.download('version-restore.txt')
        assert_equal 'original content', restored
      end

      # Cleanup
      @files.delete('version-restore.txt')
    end
  end
end
