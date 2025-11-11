class ForecastWeathersController < ApplicationController
  def new
    @forecast_weather = ForecastWeather.new
  end

  def create
    address = params.require(:forecast_weather).permit(:address)[:address]
    @forecast_weather = ForecastWeather.create(address: address)

    results = Geocoder.search(address)
    if results.present?
      geo = results.first
      zipcode = geo.postal_code || geo.data.dig("address", "postcode") || geo.data.dig("postcode")
      lat = geo.latitude
      lon = geo.longitude
      @forecast_weather.update(latitude: lat, longitude: lon, zipcode: zipcode)
    else
      flash.now[:alert] = "Could not locate the address. Please try a different address."
      render :new and return
    end

    zipcode_or_key = @forecast_weather.zipcode.presence || "#{@forecast_weather.latitude},#{@forecast_weather.longitude}"
    client = WeatherForecastClient.new
    forecast, from_cache = client.fetch_forecast(zipcode_or_key, lat: @forecast_weather.latitude, lon: @forecast_weather.longitude, zip: @forecast_weather.zipcode)

    @forecast_weather.update(response: forecast, forecast_from_cache: from_cache)

    @from_cache = from_cache
    @forecast_data = forecast

    render :show
  end

  def show
    @forecast_weather = ForecastWeather.find(params[:id])
    @forecast_data = @forecast_weather.response
    @from_cache = @forecast_weather.forecast_from_cache
  end
end
