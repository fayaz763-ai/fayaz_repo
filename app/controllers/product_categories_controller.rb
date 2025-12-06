class ProductCategoriesController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!
  before_action :set_category, only: %i[edit update destroy]

  def index
    @categories = ProductCategory.alphabetical
    @category = ProductCategory.new
  end

  def new
    @category = ProductCategory.new
  end

  def create
    @category = ProductCategory.new(category_params)
    if @category.save
      redirect_to product_categories_path, notice: 'Category created.'
    else
      respond_to do |format|
        format.html do
          @categories = ProductCategory.alphabetical
          render :index, status: :unprocessable_entity
        end
      end
    end
  end

  def edit; end

  def update
    if @category.update(category_params)
      redirect_to product_categories_path, notice: 'Category updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @category.products.exists?
      redirect_to product_categories_path, alert: 'Cannot delete: category has products.'
    else
      @category.destroy
      redirect_to product_categories_path, notice: 'Category deleted.'
    end
  end

  private

  def set_category
    @category = ProductCategory.find(params[:id])
  end

  def category_params
    params.require(:product_category).permit(:name, :description)
  end
end

