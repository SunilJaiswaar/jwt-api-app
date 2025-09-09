FactoryBot.define do
  factory :user do
    name { Faker::Name.name }
    email { Faker::Internet.unique.email.downcase }
    password { 'password' }
    password_confirmation { 'password' }
  end
end
