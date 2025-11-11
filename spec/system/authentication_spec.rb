require 'rails_helper'

RSpec.describe 'Authentication', type: :system do
  before do
    driven_by(:rack_test)
  end

  let!(:municipality) { create(:municipality, name: 'Test City') }

  describe 'User Sign Up' do
    it 'allows a new user to sign up' do
      visit root_path
      click_link 'Sign Up'

      expect(page).to have_current_path(new_user_registration_path)
      expect(page).to have_content('Create your account')

      fill_in 'Email', with: 'newuser@example.com'
      select 'Test City', from: 'Municipality'
      fill_in 'Password', with: 'password123'
      fill_in 'Password confirmation', with: 'password123'
      click_button 'Create Account'

      expect(page).to have_content('Welcome! You have signed up successfully.')
      expect(page).to have_content('newuser@example.com')
      expect(page).to have_content('[Unverified]')
      expect(page).to have_link('Sign Out')
    end

    it 'shows errors for invalid signup' do
      visit new_user_registration_path

      fill_in 'Email', with: 'invalid'
      fill_in 'Password', with: '123'
      fill_in 'Password confirmation', with: '456'
      click_button 'Create Account'

      expect(page).to have_content('Email is invalid')
      expect(page).to have_content('Password is too short')
      expect(page).to have_content("Password confirmation doesn't match")
      expect(page).to have_content("Municipality can't be blank")
    end
  end

  describe 'User Sign In' do
    let!(:user) { create(:user, email: 'test@example.com', password: 'password123') }
    let!(:verified_user) { create(:user, :verified, email: 'verified@example.com', password: 'password123') }

    it 'allows an existing user to sign in' do
      visit root_path
      click_link 'Sign In'

      expect(page).to have_current_path(new_user_session_path)
      expect(page).to have_content('Sign in to your account')

      fill_in 'Email', with: 'test@example.com'
      fill_in 'Password', with: 'password123'
      check 'Remember me'
      click_button 'Sign in'

      expect(page).to have_content('Signed in successfully.')
      expect(page).to have_content('test@example.com')
      expect(page).to have_content('[Unverified]')
      expect(page).to have_link('Sign Out')
    end

    it 'displays verified status for verified users' do
      visit new_user_session_path

      fill_in 'Email', with: 'verified@example.com'
      fill_in 'Password', with: 'password123'
      click_button 'Sign in'

      expect(page).to have_content('verified@example.com')
      expect(page).to have_content('[Verified]')
    end

    it 'shows error for invalid credentials' do
      visit new_user_session_path

      fill_in 'Email', with: 'test@example.com'
      fill_in 'Password', with: 'wrongpassword'
      click_button 'Sign in'

      expect(page).to have_content('Invalid Email or password.')
      expect(page).to have_current_path(new_user_session_path)
    end
  end

  describe 'User Sign Out' do
    let!(:user) { create(:user) }

    it 'allows a signed-in user to sign out' do
      sign_in user
      visit root_path

      expect(page).to have_content(user.email)
      click_link 'Sign Out'

      expect(page).to have_content('Signed out successfully.')
      expect(page).to have_link('Sign In')
      expect(page).to have_link('Sign Up')
      expect(page).not_to have_link('Sign Out')
    end
  end

  describe 'Password Reset' do
    let!(:user) { create(:user, email: 'reset@example.com') }

    it 'allows user to request password reset' do
      visit new_user_session_path
      click_link 'Forgot your password?'

      expect(page).to have_current_path(new_user_password_path)
      expect(page).to have_content('Forgot your password?')

      fill_in 'Email', with: 'reset@example.com'
      click_button 'Send reset instructions'

      expect(page).to have_content('You will receive an email with instructions')
    end

    it 'shows error for non-existent email' do
      visit new_user_password_path

      fill_in 'Email', with: 'nonexistent@example.com'
      click_button 'Send reset instructions'

      expect(page).to have_content('Email not found')
    end
  end

  describe 'Account Edit' do
    let!(:user) { create(:user, email: 'edit@example.com', password: 'password123') }

    before do
      sign_in user
    end

    it 'allows user to update email' do
      visit edit_user_registration_path

      expect(page).to have_content('Account Settings')
      expect(page).to have_content('Your account is not yet verified')

      fill_in 'Email', with: 'newemail@example.com'
      fill_in 'Current password', with: 'password123'
      click_button 'Update Account'

      expect(page).to have_content('Your account has been updated successfully.')
    end

    it 'allows user to change password' do
      visit edit_user_registration_path

      fill_in 'Password', with: 'newpassword123'
      fill_in 'Password confirmation', with: 'newpassword123'
      fill_in 'Current password', with: 'password123'
      click_button 'Update Account'

      expect(page).to have_content('Your account has been updated successfully.')

      # Verify new password works
      click_link 'Sign Out'
      visit new_user_session_path
      fill_in 'Email', with: 'edit@example.com'
      fill_in 'Password', with: 'newpassword123'
      click_button 'Sign in'

      expect(page).to have_content('Signed in successfully.')
    end

    it 'shows errors for invalid updates' do
      visit edit_user_registration_path

      fill_in 'Email', with: 'invalid-email'
      fill_in 'Current password', with: 'wrongpassword'
      click_button 'Update Account'

      expect(page).to have_content('Email is invalid')
      expect(page).to have_content('Current password is invalid')
    end

    it 'shows verified status for verified users' do
      user.verify!
      visit edit_user_registration_path

      expect(page).to have_content('Your account is verified')
      expect(page).not_to have_content('Your account is not yet verified')
    end
  end

  describe 'Navigation Links' do
    it 'shows correct links for unauthenticated users' do
      visit root_path

      within('nav.bg-gray-800') do
        expect(page).to have_link('Outwatch')
        expect(page).to have_link('Sign In')
        expect(page).to have_link('Sign Up')
        expect(page).not_to have_link('Sign Out')
      end
    end

    it 'shows correct links for authenticated users' do
      user = create(:user)
      sign_in user
      visit root_path

      within('nav.bg-gray-800') do
        expect(page).to have_link('Outwatch')
        expect(page).to have_content(user.email)
        expect(page).to have_link('Sign Out')
        expect(page).not_to have_link('Sign In')
        expect(page).not_to have_link('Sign Up')
      end
    end
  end
end
