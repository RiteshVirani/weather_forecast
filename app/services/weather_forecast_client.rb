class WeatherForecastClient
  CACHE_TTL = 30.minutes

  def initialize(api_key: Rails.application.credentials.dig(:openweathermap, :api_key))
    @api_key = api_key
    raise "Missing OPENWEATHERMAP_API_KEY" unless @api_key.present?
  end

  def fetch_forecast(zipcode_or_key, options = {})
    cache_key = "forecast:#{zipcode_or_key}"

    cached = Rails.cache.read(cache_key)
    if cached
      return [cached.merge("cached_at" => Time.current), true]
    end

    forecast = fetch_from_open_weather_map(options)
    forecast_with_meta = forecast.merge("fetched_at" => Time.current)

    Rails.cache.write(cache_key, forecast_with_meta, expires_in: CACHE_TTL)
    [forecast_with_meta, false]
  end

  private

  def fetch_from_open_weather_map(options = {})
    lat = options[:lat]
    lon = options[:lon]

    if lat && lon
      url = "https://api.openweathermap.org/data/2.5/weather?lat=#{lat}&lon=#{lon}&units=metric&appid=#{@api_key}"
    elsif options[:zip]
      url = "https://api.openweathermap.org/data/2.5/weather?zip=#{options[:zip]}&units=metric&appid=#{@api_key}"
    else
      raise ArgumentError, "Need lat/lon or zip to fetch weather"
    end

    response = HTTParty.get(url, timeout: 10)
    if response.code == 200
      payload = response.parsed_response
      {
        "provider" => "openweathermap",
        "temperature_c" => payload.dig("main", "temp"),
        "temp_min_c" => payload.dig("main", "temp_min"),
        "temp_max_c" => payload.dig("main", "temp_max"),
        "description" => payload.dig("weather", 0, "description"),
        "raw" => payload
      }
    else
      Rails.logger.error("Weather API error: #{response.code} #{response.body}")
      raise "Failed to fetch weather: #{response.code}"
    end
  end
end
