FactoryBot.define do
  factory :invitation do
    email { Faker::Internet.unique.email }
    token { SecureRandom.urlsafe_base64 }
    association :municipality
    association :inviter, factory: [ :user, :site_admin ]
    role { "municipality_admin" }
    accepted_at { nil }
    expires_at { 7.days.from_now }

    trait :accepted do
      accepted_at { Time.current }
    end

    trait :expired do
      expires_at { 1.day.ago }
    end

    trait :pending do
      accepted_at { nil }
      expires_at { 7.days.from_now }
    end
  end
end
