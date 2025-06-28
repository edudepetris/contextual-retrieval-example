class CreateChunks < ActiveRecord::Migration[8.0]
  def change
    create_table :chunks do |t|
      t.text :content
      t.binary :embedding, limit: 1536

      t.timestamps
    end
  end
end
