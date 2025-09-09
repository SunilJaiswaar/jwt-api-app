FactoryBot.define do
  factory :refresh_token do
    token_digest { "MyString" }
    user { nil }
    revoked { false }
    replaced_by_digest { "MyString" }
    expires_at { "2025-09-10 00:48:58" }
  end
end
