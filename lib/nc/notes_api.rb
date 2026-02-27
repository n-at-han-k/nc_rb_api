module Nc
  class NotesApi < OcsApi
    # Notes uses a direct REST API, not OCS envelope.
    # No official OpenAPI spec bundled.
    def self.openapi_spec_file
      nil
    end

    # GET /index.php/apps/notes/api/v1/notes
    def list_notes(category: nil, exclude: nil, pruneBefore: nil, chunkSize: nil, chunkCursor: nil)
      params = {}
      params[:category] = category if category
      params[:exclude] = exclude if exclude
      params[:pruneBefore] = pruneBefore if pruneBefore
      params[:chunkSize] = chunkSize if chunkSize
      params[:chunkCursor] = chunkCursor if chunkCursor
      # Notes API returns JSON directly, not OCS-wrapped
      get('/index.php/apps/notes/api/v1/notes', params: params)
    end

    # GET /index.php/apps/notes/api/v1/notes/{note_id}
    def get_note(note_id, exclude: nil)
      params = {}
      params[:exclude] = exclude if exclude
      get("/index.php/apps/notes/api/v1/notes/#{note_id}", params: params)
    end

    # POST /index.php/apps/notes/api/v1/notes
    def create_note(title: nil, content: nil, category: nil, favorite: nil)
      body = {}
      body[:title] = title if title
      body[:content] = content if content
      body[:category] = category if category
      body[:favorite] = favorite unless favorite.nil?
      post('/index.php/apps/notes/api/v1/notes', body: body)
    end

    # PUT /index.php/apps/notes/api/v1/notes/{note_id}
    def update_note(note_id, title: nil, content: nil, category: nil, favorite: nil)
      body = {}
      body[:title] = title if title
      body[:content] = content if content
      body[:category] = category if category
      body[:favorite] = favorite unless favorite.nil?
      put("/index.php/apps/notes/api/v1/notes/#{note_id}", body: body)
    end

    # DELETE /index.php/apps/notes/api/v1/notes/{note_id}
    def delete_note(note_id)
      delete("/index.php/apps/notes/api/v1/notes/#{note_id}")
    end

    # GET /index.php/apps/notes/api/v1/settings
    def get_settings
      get('/index.php/apps/notes/api/v1/settings')
    end

    # PUT /index.php/apps/notes/api/v1/settings
    def update_settings(notes_path: nil, file_suffix: nil)
      body = {}
      body[:notesPath] = notes_path if notes_path
      body[:fileSuffix] = file_suffix if file_suffix
      put('/index.php/apps/notes/api/v1/settings', body: body)
    end
  end
end
