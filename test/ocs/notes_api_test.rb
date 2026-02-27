require_relative '../test_helper'

class NotesApiTest < NextcloudTestCase
  def setup
    @api = build_ocs_api(Nc::NotesApi)
  end

  def test_list_notes
    VCR.use_cassette('ocs/notes/list_notes') do
      result = @api.list_notes
      assert_kind_of Array, result
    end
  end

  def test_create_get_update_delete_note
    VCR.use_cassette('ocs/notes/crud') do
      # Create
      note = @api.create_note(title: 'Test Note', content: 'Hello from Ruby tests')
      assert_kind_of Hash, note
      assert_equal 'Test Note', note['title']
      assert note['id']
      note_id = note['id']

      # Get
      fetched = @api.get_note(note_id)
      assert_kind_of Hash, fetched
      assert_equal 'Test Note', fetched['title']
      assert_equal 'Hello from Ruby tests', fetched['content']

      # Update
      updated = @api.update_note(note_id, title: 'Updated Note', content: 'Updated content')
      assert_kind_of Hash, updated
      assert_equal 'Updated Note', updated['title']

      # List should include our note
      notes = @api.list_notes
      assert(notes.any? { |n| n['id'] == note_id })

      # Delete
      @api.delete_note(note_id)

      # Verify deleted
      notes = @api.list_notes
      refute(notes.any? { |n| n['id'] == note_id })
    end
  end

  def test_create_note_with_category
    VCR.use_cassette('ocs/notes/create_with_category') do
      note = @api.create_note(title: 'Categorized Note', category: 'Testing')
      assert_kind_of Hash, note
      assert_equal 'Testing', note['category']

      # Cleanup
      @api.delete_note(note['id'])
    end
  end

  def test_get_settings
    VCR.use_cassette('ocs/notes/get_settings') do
      result = @api.get_settings
      assert_kind_of Hash, result
      assert result.key?('notesPath')
    end
  end

  def test_update_settings
    VCR.use_cassette('ocs/notes/update_settings') do
      # Get current settings
      original = @api.get_settings
      original_path = original['notesPath']

      # Update
      result = @api.update_settings(notes_path: 'Notes')
      assert_kind_of Hash, result

      # Restore
      @api.update_settings(notes_path: original_path)
    end
  end
end
