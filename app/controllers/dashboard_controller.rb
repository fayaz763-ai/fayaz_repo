class DashboardController < ApplicationController
  before_action :authenticate_user!

  def index
    @products = Product.by_name
    @recent_sales = Sale.recent
    @total_revenue = Sale.sum(:total_price)
    @total_stock_value = Product.all.sum(&:stock_value)
    @low_stock = Product.low_stock
    @products_count = @products.size
    @low_stock_count = @low_stock.size
  end

  private

  def set_sale
    @sale = Sale.find(params[:id])
  end

  def sale_params
    params.require(:sale).permit(:quantity, :unit_price, :performed_at)
  end
end
