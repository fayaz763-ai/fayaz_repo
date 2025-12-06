class PasswordResetsController < ApplicationController
  def new; end

  def create
    @user = User.find_by(email: params[:email].to_s.strip.downcase)
    if @user
      token = @user.generate_reset_password_token!
      Rails.logger.info("[PasswordResets] Generated token for user=#{@user.id} token=#{token}")
      PasswordResetMailer.with(user: @user).reset_email.deliver_now
      flash[:notice] = 'Password reset instructions have been sent to your email.'
      redirect_to login_path
    else
      flash.now[:alert] = 'Email not found'
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @token = params[:id].to_s
    @user = User.find_by(reset_password_token: @token)
    unless @user&.reset_password_token_valid?
      Rails.logger.warn("[PasswordResets] Invalid or expired token=#{@token}")
      redirect_to new_password_reset_path, alert: 'Invalid or expired token.'
    end
  end

  def update
    @token = params[:id].to_s
    @user = User.find_by(reset_password_token: @token)
    unless @user&.reset_password_token_valid?
      Rails.logger.warn("[PasswordResets] Update attempt with invalid/expired token=#{@token}")
      return redirect_to new_password_reset_path, alert: 'Invalid or expired token.'
    end
    if params[:password].blank?
      flash.now[:alert] = 'Password cannot be blank'
      return render :edit, status: :unprocessable_entity
    end
    if params[:password] != params[:password_confirmation]
      flash.now[:alert] = 'Password confirmation does not match'
      return render :edit, status: :unprocessable_entity
    end
    if @user.update(password: params[:password])
      @user.clear_reset_password_token!
      Rails.logger.info("[PasswordResets] Password updated for user=#{@user.id}")
      redirect_to login_path, notice: 'Password updated. Please login.'
    else
      flash.now[:alert] = @user.errors.full_messages.to_sentence
      render :edit, status: :unprocessable_entity
    end
  end
end
