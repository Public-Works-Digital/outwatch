# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Create a default municipality
default_municipality = Municipality.find_or_create_by!(slug: 'default') do |m|
  m.name = 'Default Municipality'
  m.active = true
  m.settings = {}
end

# Create a site administrator
site_admin = User.find_or_create_by!(email: 'admin@example.com') do |u|
  u.password = 'password123' # Change this in production!
  u.password_confirmation = 'password123'
  u.role = 'site_admin'
  u.verified = true
  # Site admins don't need a municipality
end

# Create additional sample municipalities (for development/testing)
if Rails.env.development?
  # Create sample municipalities
  city_municipality = Municipality.find_or_create_by!(slug: 'city-central') do |m|
    m.name = 'City Central'
    m.active = true
  end

  suburb_municipality = Municipality.find_or_create_by!(slug: 'riverside') do |m|
    m.name = 'Riverside'
    m.active = true
  end

  # Create a municipality admin for City Central
  city_admin = User.find_or_create_by!(email: 'cityadmin@example.com') do |u|
    u.password = 'password123'
    u.password_confirmation = 'password123'
    u.municipality = city_municipality
    u.role = 'municipality_admin'
    u.verified = true
  end

  # Create some regular users
  User.find_or_create_by!(email: 'user1@example.com') do |u|
    u.password = 'password123'
    u.password_confirmation = 'password123'
    u.municipality = city_municipality
    u.role = 'user'
    u.verified = true
  end

  User.find_or_create_by!(email: 'user2@example.com') do |u|
    u.password = 'password123'
    u.password_confirmation = 'password123'
    u.municipality = city_municipality
    u.role = 'user'
    u.verified = false
  end

  User.find_or_create_by!(email: 'user3@example.com') do |u|
    u.password = 'password123'
    u.password_confirmation = 'password123'
    u.municipality = suburb_municipality
    u.role = 'user'
    u.verified = true
  end
end

puts "Seeding complete!"
puts "Site admin login: admin@example.com / password123"
puts "Municipality admin login: cityadmin@example.com / password123" if Rails.env.development?
puts "Regular user login: user1@example.com / password123" if Rails.env.development?
