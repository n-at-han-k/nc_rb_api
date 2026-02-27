require 'securerandom'

module Nc
  class Client
    attr_reader :users, :groups, :sharing, :user_status, :apps,
                :notifications, :activity, :notes, :talk,
                :weather_status, :webhooks, :preferences,
                :files, :trashbin, :versions, :tags

    def initialize(
      url:,
      username: nil,
      password: nil,
      access_token: nil,
      cookie: nil,
      default_headers: {},
      raise_on_error: true
    )
      base_url = url.to_s.chomp('/')
      ocs_opts = {
        base_url: base_url,
        username: username,
        password: password,
        access_token: access_token,
        cookie: cookie,
        default_headers: default_headers,
        raise_on_error: raise_on_error
      }
      dav_opts = {
        base_url: base_url,
        username: username,
        password: password,
        access_token: access_token,
        cookie: cookie,
        default_headers: default_headers,
        raise_on_error: raise_on_error
      }

      # OCS / REST APIs
      @users          = UsersApi.new(**ocs_opts)
      @groups         = UsersGroupsApi.new(**ocs_opts)
      @sharing        = SharingApi.new(**ocs_opts)
      @user_status    = UserStatusApi.new(**ocs_opts)
      @apps           = AppsApi.new(**ocs_opts)
      @notifications  = NotificationsApi.new(**ocs_opts)
      @activity       = ActivityApi.new(**ocs_opts)
      @notes          = NotesApi.new(**ocs_opts)
      @talk           = TalkApi.new(**ocs_opts)
      @weather_status = WeatherStatusApi.new(**ocs_opts)
      @webhooks       = WebhooksApi.new(**ocs_opts)
      @preferences    = PreferencesApi.new(**ocs_opts)

      # WebDAV APIs
      @files    = FilesApi.new(**dav_opts)
      @trashbin = TrashbinApi.new(**dav_opts)
      @versions = VersionsApi.new(**dav_opts)
      @tags     = TagsApi.new(**dav_opts)
    end

    # GET /ocs/v1.php/cloud/capabilities
    # Quick way to check what the server supports
    def capabilities
      @users.ocs_get('/ocs/v1.php/cloud/capabilities')
    end

    # GET /status.php
    def server_status
      @users.get('/status.php')
    end
  end
end
