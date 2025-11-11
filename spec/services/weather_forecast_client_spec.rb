require "rails_helper"
require "webmock/rspec"

RSpec.describe WeatherForecastClient, type: :service do
  let(:api_key) { "test_api_key" }
  let(:client) { described_class.new(api_key: api_key) }

  before do
    Rails.cache.clear
  end

  it "fetches and caches forecast by key_zipcode and returns from_cache flag" do
    lat = 37.33182
    lon = -122.03118
    stub_request(:get, /api.openweathermap.org/).to_return(
      status: 200,
      body: {
        main: { temp: 20.0, temp_min: 18.0, temp_max: 22.0 },
        weather: [{ description: "clear sky" }]
      }.to_json,
      headers: { "Content-Type" => "application/json" }
    )

    key = "95014"
    forecast, from_cache = client.fetch_forecast(key, lat: lat, lon: lon, zip: key)
    expect(from_cache).to be false
    expect(forecast["temperature_c"]).to eq(20.0)

    forecast2, from_cache2 = client.fetch_forecast(key, lat: lat, lon: lon)
    expect(from_cache2).to be true
    expect(forecast2["temperature_c"]).to eq(20.0)
  end

  it "raises when api key missing" do
    expect { described_class.new(api_key: nil) }.to raise_error(RuntimeError, /Missing OPENWEATHERMAP_API_KEY/)
  end
end
