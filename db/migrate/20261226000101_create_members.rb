class CreateMembers < ActiveRecord::Migration[8.1]
  def change
    create_table :members do |t|
      t.string :slack_user_id, null: false, index: { unique: true }
      t.string :name, null: false

      t.timestamps
    end
  end
end
