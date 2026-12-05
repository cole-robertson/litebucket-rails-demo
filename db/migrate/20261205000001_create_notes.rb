# frozen_string_literal: true

class CreateNotes < ActiveRecord::Migration[8.1]
  def change
    create_table :notes do |t|
      t.string :title, null: false
      t.text :body
      t.string :author
      t.boolean :durable, default: false, null: false
      t.string :boot_id
      t.timestamps
    end

    add_index :notes, :created_at
  end
end
