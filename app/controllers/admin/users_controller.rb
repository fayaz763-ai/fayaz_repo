module Admin
  class UsersController < ApplicationController
    before_action :authenticate_user!
    before_action :require_admin!
    before_action :set_user, only: %i[show edit update destroy]

    def index
      @users = User.order(:email)
    end

    def show; end

    def new
      @user = User.new
    end

    def edit; end

    def create
      @user = User.new(user_params)
      if @user.save
        redirect_to admin_user_path(@user), notice: 'User created.'
      else
        render :new, status: :unprocessable_entity
      end
    end

    def update
      # Prevent removing the last admin role
      if @user.admin? && user_params.key?(:role) && user_params[:role] == 'user' && User.where(role: 'admin').count == 1
        @user.errors.add(:role, "can't remove the last admin")
        return render :edit, status: :unprocessable_entity
      end
      if @user.update(user_params)
        redirect_to admin_user_path(@user), notice: 'User updated.'
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      if @user == current_user
        return redirect_to admin_users_path, alert: 'Cannot delete current logged-in user.'
      end
      if @user.admin? && User.where(role: 'admin').count == 1
        return redirect_to admin_users_path, alert: 'Cannot delete the last admin.'
      end
      @user.destroy
      redirect_to admin_users_path, notice: 'User deleted.'
    end

    private

    def set_user
      @user = User.find(params[:id])
    end

    def user_params
      permitted = params.require(:user).permit(:email, :role, :password, :password_confirmation)
      if permitted[:password].blank?
        permitted.delete(:password)
        permitted.delete(:password_confirmation)
      end
      permitted
    end
  end
end
