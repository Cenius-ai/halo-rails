class CreateServiceStatusChanges < ActiveRecord::Migration[7.1]
  def change
    create_table :service_status_changes do |t|
      t.references :service, null: false, foreign_key: true
      t.integer :status, null: false
      t.datetime :changed_at, null: false
      t.timestamps
    end

    add_index :service_status_changes, [:service_id, :changed_at]
  end
end
