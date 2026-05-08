class CreateCategorizations < ActiveRecord::Migration[7.2]
  def change
    create_table :categorizations do |t|
      t.references :event, null: false, foreign_key: true
      t.string :category
      t.string :category_localized
      t.string :subcategory
      t.string :subcategory_localized
      t.string :event_type
      t.string :type_localized

      t.timestamps
    end
  end
end
