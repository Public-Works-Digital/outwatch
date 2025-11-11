require "rails_helper"

RSpec.describe InvitationMailer, type: :mailer do
  describe "invite" do
    let(:municipality) { create(:municipality, name: "Test City") }
    let(:inviter) { create(:user, :site_admin, email: "admin@example.com") }
    let(:invitation) do
      create(:invitation,
        email: "newuser@example.com",
        municipality: municipality,
        inviter: inviter,
        role: "municipality_admin"
      )
    end
    let(:mail) { InvitationMailer.invite(invitation) }

    it "renders the headers" do
      expect(mail.subject).to eq("You've been invited to join Test City as Municipality admin")
      expect(mail.to).to eq([ "newuser@example.com" ])
      expect(mail.from).to eq([ "from@example.com" ])
    end

    it "renders the body" do
      # Check that body contains expected content (checking the text part)
      expect(mail.text_part.body.encoded).to match("You're invited to join Test City")
      expect(mail.text_part.body.encoded).to match("admin@example.com has invited you")
      expect(mail.text_part.body.encoded).to match("Municipality admin")

      # Also check HTML part
      expect(mail.html_part.body.encoded).to match("You're invited to join Test City")
      expect(mail.html_part.body.encoded).to match("Municipality admin")
    end
  end
end
