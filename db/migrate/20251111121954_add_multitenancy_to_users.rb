class AddMultitenancyToUsers < ActiveRecord::Migration[8.0]
  def change
    add_reference :users, :municipality, null: true, foreign_key: true
    add_column :users, :role, :integer, default: 0, null: false
    add_index :users, :role
    add_index :users, [ :municipality_id, :role ]
  end
end
