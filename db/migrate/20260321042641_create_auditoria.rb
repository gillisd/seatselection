class CreateAuditoria < ActiveRecord::Migration[8.1]
  def change
    create_table :auditoria do |t|
      t.string :name
      t.json :rows_config

      t.timestamps
    end
  end
end
