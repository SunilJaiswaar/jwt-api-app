class RefreshToken < ApplicationRecord
  belongs_to :user

  scope :active, -> { where(revoked: false).where('expires_at > ?', Time.current) }

  # create and return [raw_token, record]
  def self.generate_for(user, expires_in:)
    raw = SecureRandom.urlsafe_base64(64)
    digest = Digest::SHA256.hexdigest(raw)
    rec = user.refresh_tokens.create!(
      token_digest: digest,
      expires_at: Time.current + expires_in
    )
    [raw, rec]
  end

  def matches_raw?(raw_token)
    return false if revoked?
    return false if expires_at <= Time.current
    Digest::SHA256.hexdigest(raw_token) == token_digest
  end

  def revoke!(replaced_by: nil)
    update!(revoked: true, replaced_by_digest: replaced_by)
  end
end
