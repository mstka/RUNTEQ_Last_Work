class CreateTopicsAndQuestions < ActiveRecord::Migration[8.1]
  def change
    create_table :topics do |t|
      t.string :name, null: false, index: { unique: true }

      t.timestamps
    end

    # 投稿本文は保存しないため、本文のカラムは作らない
    create_table :questions do |t|
      t.references :asker, null: false, foreign_key: { to_table: :members }
      t.references :topic, foreign_key: true
      t.string :slack_channel_id, null: false
      t.string :slack_message_ts, null: false, index: { unique: true }
      t.string :slack_permalink
      t.datetime :asked_at, null: false, index: true
      t.datetime :confirmed_at

      t.timestamps
    end
  end
end
