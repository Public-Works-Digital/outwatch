FactoryBot.define do
  factory :user do
    email { Faker::Internet.unique.email }
    password { "password123" }
    password_confirmation { "password123" }
    verified { false }
    role { "user" }
    association :municipality

    trait :verified do
      verified { true }
    end

    trait :unverified do
      verified { false }
    end

    trait :site_admin do
      role { "site_admin" }
      municipality { nil }
      verified { true }
    end

    trait :municipality_admin do
      role { "municipality_admin" }
      verified { true }
    end

    trait :regular_user do
      role { "user" }
    end
  end
end
