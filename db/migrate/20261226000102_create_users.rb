class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.references :member, null: false, foreign_key: true, index: { unique: true }
      t.string :password_digest, null: false
      t.datetime :approved_at

      t.timestamps
    end
  end
end
