class CreateForecastWeathers < ActiveRecord::Migration[7.1]
  def change
    create_table :forecast_weathers do |t|
      t.string :address
      t.string :zipcode
      t.float :latitude
      t.float :longitude
      t.jsonb :response, default: {}
      t.boolean :forecast_from_cache, default: false

      t.timestamps
    end
  end
end
