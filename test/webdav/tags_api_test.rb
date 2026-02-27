require_relative '../test_helper'

class TagsApiTest < NextcloudTestCase
  def setup
    @tags = build_dav_api(Nc::TagsApi)
    @files = build_dav_api(Nc::FilesApi)
  end

  def test_list_tags
    VCR.use_cassette('webdav/tags/list') do
      result = @tags.list_tags
      assert_kind_of Array, result
    end
  end

  def test_create_and_delete_tag
    VCR.use_cassette('webdav/tags/create_delete') do
      # Create tag
      status = @tags.create_tag('ruby-test-tag')
      assert_includes [201, 207], status

      # List tags to find it
      tags = @tags.list_tags
      tag = tags.find { |t| t[:properties]&.[]('display-name') == 'ruby-test-tag' }
      assert tag, 'Expected to find created tag'
      tag_id = tag[:properties]['id']

      # Delete tag
      @tags.delete_tag(tag_id)

      # Verify gone
      tags = @tags.list_tags
      refute(tags.any? { |t| t[:properties]&.[]('display-name') == 'ruby-test-tag' })
    end
  end

  def test_assign_and_unassign_tag
    VCR.use_cassette('webdav/tags/assign_unassign') do
      # Create a tag
      @tags.create_tag('assign-test-tag')
      tags = @tags.list_tags
      tag = tags.find { |t| t[:properties]&.[]('display-name') == 'assign-test-tag' }
      tag_id = tag[:properties]['id']

      # Upload a file
      @files.upload('tag-test.txt', 'tag test', content_type: 'text/plain')
      stat = @files.stat('tag-test.txt')
      file_id = stat[:properties]['fileid']

      # Assign tag to file
      result = @tags.assign_tag(file_id, tag_id)
      assert_kind_of Hash, result

      # Get file tags
      file_tags = @tags.get_file_tags(file_id)
      assert_kind_of Array, file_tags
      assert(file_tags.any? { |t| t[:properties]&.[]('display-name') == 'assign-test-tag' })

      # Unassign tag
      @tags.unassign_tag(file_id, tag_id)

      # Verify unassigned
      file_tags = @tags.get_file_tags(file_id)
      refute(file_tags.any? { |t| t[:properties]&.[]('display-name') == 'assign-test-tag' })

      # Cleanup
      @tags.delete_tag(tag_id)
      @files.delete('tag-test.txt')
    end
  end

  def test_find_tag_by_name
    VCR.use_cassette('webdav/tags/find_by_name') do
      @tags.create_tag('findme-tag')

      result = @tags.find_tag_by_name('findme-tag')
      assert_kind_of Hash, result
      assert_equal 'findme-tag', result[:properties]['display-name']

      # Cleanup
      tag_id = result[:properties]['id']
      @tags.delete_tag(tag_id)
    end
  end

  def test_update_tag
    VCR.use_cassette('webdav/tags/update') do
      @tags.create_tag('update-tag')
      tags = @tags.list_tags
      tag = tags.find { |t| t[:properties]&.[]('display-name') == 'update-tag' }
      tag_id = tag[:properties]['id']

      # Update name
      @tags.update_tag(tag_id, name: 'renamed-tag')

      # Verify
      result = @tags.find_tag_by_name('renamed-tag')
      assert result, 'Expected to find renamed tag'

      # Cleanup
      @tags.delete_tag(tag_id)
    end
  end
end
