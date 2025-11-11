class InvitationMailer < ApplicationMailer
  def invite(invitation)
    @invitation = invitation
    @municipality = invitation.municipality
    @inviter = invitation.inviter
    @invitation_url = invitation_url(token: invitation.token)

    mail(
      to: invitation.email,
      subject: "You've been invited to join #{@municipality.name} as #{invitation.role.humanize}"
    )
  end
end
