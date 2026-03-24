class CreateShortLinks < ActiveRecord::Migration[8.0]
  def change
    create_table :short_links do |t|
      t.string :short_code
      t.text :original_url
      t.datetime :expired_at

      t.timestamps
    end

    add_index :short_links, :short_code, unique: true
  end
end
