class CreateMunicipalities < ActiveRecord::Migration[8.0]
  def change
    create_table :municipalities do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.boolean :active, default: true, null: false
      t.json :settings, default: {}

      t.timestamps
    end
    add_index :municipalities, :slug, unique: true
    add_index :municipalities, :name
  end
end
