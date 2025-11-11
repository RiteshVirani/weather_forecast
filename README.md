# WeatherForecast (Rails)

Accept an address from the user, retrieve the current temperature and high/low temp, cache by Address/Zipcode for 30 minutes, and display whether a result was pulled from cache.

## Features
- Accept address input via web form
- Geocode address to obtain zipcode
- Retrieve current forecast from OpenWeatherMap
- Cache forecast results for 30 minutes keyed by zip code
- Show a "From cache" indicator when result served from cache
- PostgreSQL DB (for persistence and future needs)
- RSpec tests with WebMock

## Requirements
- Ruby 3.3.0 (compatible with Rails 6.1/7.x — adjust as needed)
- PostgreSQL
- Bundler
- Enable caching in development and test environments
- Run tests - bundle exec rspec

* ...
