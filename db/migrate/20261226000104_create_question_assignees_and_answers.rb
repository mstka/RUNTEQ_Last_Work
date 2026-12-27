class CreateQuestionAssigneesAndAnswers < ActiveRecord::Migration[8.1]
  def change
    create_table :question_assignees do |t|
      t.references :question, null: false, foreign_key: true, index: false
      t.references :member, null: false, foreign_key: true

      t.timestamps
      t.index %i[question_id member_id], unique: true
    end

    create_table :answers do |t|
      t.references :question, null: false, foreign_key: true
      t.references :member, null: false, foreign_key: true
      t.string :slack_message_ts, null: false, index: { unique: true }
      t.boolean :is_excluded, null: false, default: false
      t.datetime :answered_at, null: false

      t.timestamps
    end
  end
end
