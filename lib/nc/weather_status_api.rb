module Nc
  class WeatherStatusApi < OcsApi
    def self.openapi_spec_file
      File.expand_path('../../openapi/weather_status.json', __dir__)
    end

    # GET /ocs/v1.php/apps/weather_status/api/v1/location
    def get_location
      ocs_get('/ocs/v1.php/apps/weather_status/api/v1/location')
    end

    # PUT /ocs/v1.php/apps/weather_status/api/v1/location
    def set_location(address: nil, lat: nil, lon: nil)
      body = {}
      body[:address] = address if address
      body[:lat] = lat if lat
      body[:lon] = lon if lon
      ocs_put('/ocs/v1.php/apps/weather_status/api/v1/location', body: body)
    end

    # GET /ocs/v1.php/apps/weather_status/api/v1/forecast
    def get_forecast
      ocs_get('/ocs/v1.php/apps/weather_status/api/v1/forecast')
    end

    # GET /ocs/v1.php/apps/weather_status/api/v1/favorites
    def get_favorites
      ocs_get('/ocs/v1.php/apps/weather_status/api/v1/favorites')
    end

    # PUT /ocs/v1.php/apps/weather_status/api/v1/favorites
    def set_favorites(favorites)
      ocs_put('/ocs/v1.php/apps/weather_status/api/v1/favorites', body: { favorites: favorites })
    end

    # PUT /ocs/v1.php/apps/weather_status/api/v1/mode
    def set_mode(mode)
      ocs_put('/ocs/v1.php/apps/weather_status/api/v1/mode', body: { mode: mode })
    end
  end
end
