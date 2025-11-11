FactoryBot.define do
  factory :forecast_weather do
    address { "MyString" }
    zipcode { "MyString" }
    latitude { 1.5 }
    longitude { 1.5 }
    response { "" }
    forecast_from_cache { false }
  end
end
