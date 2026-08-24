class CreateIncidentUpdates < ActiveRecord::Migration[7.1]
  def change
    create_table :incident_updates do |t|
      t.references :incident, null: false, foreign_key: true
      t.text :content, null: false
      t.timestamps
    end

    add_index :incident_updates, :created_at
  end
end
