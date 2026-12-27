class CreateDocuments < ActiveRecord::Migration[8.1]
  def change
    create_table :documents do |t|
      t.references :author, foreign_key: { to_table: :members }
      t.string :title, null: false
      t.string :url, index: { unique: true }

      t.timestamps
    end

    create_table :answer_documents do |t|
      t.references :answer, null: false, foreign_key: true, index: false
      t.references :document, null: false, foreign_key: true

      t.timestamps
      t.index %i[answer_id document_id], unique: true
    end
  end
end
