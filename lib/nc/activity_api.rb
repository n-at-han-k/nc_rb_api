module Nc
  class ActivityApi < OcsApi
    # No official bundled OpenAPI spec for activity app.
    def self.openapi_spec_file
      nil
    end

    # GET /ocs/v1.php/apps/activity/api/v2/activity
    # GET /ocs/v1.php/apps/activity/api/v2/activity/{filter_id}
    # GET /ocs/v1.php/apps/activity/api/v2/activity/filter  (when object_id given)
    def get_activities(filter_id: nil, since: nil, limit: nil, sort: nil, object_type: nil, object_id: nil)
      path = if object_id && object_type
               '/ocs/v1.php/apps/activity/api/v2/activity/filter'
             elsif filter_id
               "/ocs/v1.php/apps/activity/api/v2/activity/#{filter_id}"
             else
               '/ocs/v1.php/apps/activity/api/v2/activity'
             end

      params = {}
      params[:since] = since if since
      params[:limit] = limit if limit
      params[:sort] = sort if sort
      params[:object_type] = object_type if object_type
      params[:object_id] = object_id if object_id
      ocs_get(path, params: params)
    end

    # GET /ocs/v1.php/apps/activity/api/v2/activity/filters
    def get_filters
      ocs_get('/ocs/v1.php/apps/activity/api/v2/activity/filters')
    end
  end
end
