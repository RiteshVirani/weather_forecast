class ForecastWeather < ApplicationRecord
  validates :address, presence: true
end
