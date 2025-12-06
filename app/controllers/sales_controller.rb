class SalesController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!
  before_action :set_product, only: %i[index new create]
  before_action :set_sale, only: %i[show destroy]

  def index
    @sales = @product.sales.order(performed_at: :desc)
  end

  def show; end

  def new
    @sale = @product.sales.build
  end

  def create
    @sale = @product.sales.build(sale_params)
    if @sale.save
      redirect_to @product, notice: 'Sale recorded.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    product = @sale.product
    @sale.destroy
    redirect_to product, notice: 'Sale deleted.'
  end

  private

  def set_product
    @product = Product.find(params[:product_id])
  end

  def set_sale
    @sale = Sale.find(params[:id])
  end

  def sale_params
    params.require(:sale).permit(:quantity, :unit_price, :performed_at)
  end
end
