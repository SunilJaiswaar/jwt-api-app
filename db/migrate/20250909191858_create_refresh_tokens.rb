class CreateRefreshTokens < ActiveRecord::Migration[8.0]
  def change
    create_table :refresh_tokens do |t|
      t.string :token_digest
      t.references :user, null: false, foreign_key: true
      t.boolean :revoked
      t.string :replaced_by_digest
      t.datetime :expires_at

      t.timestamps
    end
    add_index :refresh_tokens, :token_digest
  end
end
