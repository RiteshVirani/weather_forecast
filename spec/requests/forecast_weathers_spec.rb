require 'rails_helper'
require "webmock/rspec"

RSpec.describe "ForecastWeathers", type: :request do
  before do
    Rails.cache.clear
  end

  it "returns forecast after POST and shows cache indicator on repeat" do
    allow(Geocoder).to receive(:search).and_return([OpenStruct.new(
      postal_code: "95014",
      latitude: 37.33182,
      longitude: -122.03118
    )])

    stub_request(:get, /api.openweathermap.org/).to_return(
      status: 200,
      body: {
        main: { temp: 25.0, temp_min: 23.0, temp_max: 27.0 },
        weather: [{ description: "sunny" }]
      }.to_json,
      headers: { "Content-Type" => "application/json" }
    )

    post forecast_weathers_path, params: { forecast_weather: { address: "Bangalore, India" } }
    expect(response.body).to include("Fresh Forecast")
    expect(response.body).to include("25.0")

    
    expect(WebMock).to have_requested(:get, /api.openweathermap.org/).once

    post forecast_weathers_path, params: { forecast_weathert: { address: "Bangalore, India" } }
    expect(response.body).to include("Result pulled from cache")
  end
end
