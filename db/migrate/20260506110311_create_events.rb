class CreateEvents < ActiveRecord::Migration[7.2]
  def change
    create_table :events do |t|
      t.bigint :external_id
      t.string :object
      t.string :kind
      t.string :state
      t.string :title
      t.string :description
      t.string :url
      t.string :branded_url
      t.string :image_link
      t.boolean :availability, default: false
      t.string :event_organizer_id
      t.string :event_organizer_name
      t.integer :minimum_price_in_cents
      t.string :minimum_price_currency
      t.string :event_organization_id
      t.string :event_organization_domain
      t.datetime :startdate
      t.datetime :enddate
      t.jsonb :headliner_data, default: {}

      t.timestamps
    end
    add_index :events, :external_id, unique: true
    add_index :events, [ :startdate, :enddate ], order: { startdate: :asc, enddate: :asc }
  end
end
