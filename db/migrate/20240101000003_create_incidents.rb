class CreateIncidents < ActiveRecord::Migration[7.1]
  def change
    create_table :incidents do |t|
      t.references :service, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.integer :severity, null: false, default: 0
      t.integer :status, null: false, default: 0
      t.datetime :resolved_at
      t.timestamps
    end

    add_index :incidents, :status
    add_index :incidents, :severity
  end
end
