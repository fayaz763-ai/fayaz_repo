class PasswordResetMailer < ApplicationMailer
  default from: 'no-reply@bakery.local'

  def reset_email
    @user = params[:user]
    @reset_url = edit_password_reset_url(@user.reset_password_token)
    mail to: @user.email, subject: 'Password Reset Instructions'
  end
end
