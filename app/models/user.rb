class User < ApplicationRecord
  has_secure_password                # bcrypt hashing, Rails helper. :contentReference[oaicite:3]{index=3}
  has_many :refresh_tokens, dependent: :delete_all

  validates :email, presence: true, uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 6 }, if: -> { password.present? }
end
