class UsersController < ApplicationController
  before_action :authenticate_user!, only: %i[edit_password update_password]

  def new
    if user_signed_in?
      redirect_to root_path, notice: 'Already logged in.' and return
    end
    @user = User.new
  end

  def create
    if user_signed_in?
      redirect_to root_path, notice: 'Already logged in.' and return
    end
    @user = User.new(user_params.merge(role: 'user'))
    if @user.save
      session[:user_id] = @user.id
      redirect_to root_path, notice: 'Account created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit_password; end

  def update_password
    unless current_user.authenticate(params[:current_password].to_s)
      flash.now[:alert] = 'Current password is incorrect'
      return render :edit_password, status: :unprocessable_entity
    end
    if params[:password].blank?
      flash.now[:alert] = 'New password cannot be blank'
      return render :edit_password, status: :unprocessable_entity
    end
    if params[:password] != params[:password_confirmation]
      flash.now[:alert] = 'Password confirmation does not match'
      return render :edit_password, status: :unprocessable_entity
    end
    if current_user.update(password: params[:password])
      redirect_to root_path, notice: 'Password updated.'
    else
      flash.now[:alert] = current_user.errors.full_messages.to_sentence
      render :edit_password, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation)
  end
end
