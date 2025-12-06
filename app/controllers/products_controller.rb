class ProductsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_product, only: %i[show edit update destroy]
  before_action :require_admin!, except: %i[index show]
  before_action :load_categories, only: %i[new edit create update]

  def index
    @filters = {
      q: params[:q],
      expiry_from: params[:expiry_from],
      expiry_to: params[:expiry_to]
    }

    base_scope = Product.includes(:product_category)
    # Apply filters
    base_scope = base_scope.name_contains(@filters[:q])
    from_date = parse_date(@filters[:expiry_from])
    to_date   = parse_date(@filters[:expiry_to])
    base_scope = base_scope.with_expiry_from(from_date) if from_date
    base_scope = base_scope.with_expiry_to(to_date) if to_date

    # Sorting
    allowed_sorts = {
      'name' => 'name',
      'price' => 'price',
      'stock' => 'stock',
      'expiry' => 'expiry_date',
      'created' => 'created_at',
      'location' => 'location'
    }
    @sort = params[:sort]
    @sort = 'name' unless allowed_sorts.key?(@sort)
    @dir = params[:dir]&.downcase == 'desc' ? 'desc' : 'asc'
    base_scope = base_scope.order("#{allowed_sorts[@sort]} #{@dir}")

    respond_to do |format|
      format.html do
        per_page = 20
        if defined?(Kaminari) && base_scope.respond_to?(:page)
          @products = base_scope.page(params[:page]).per(per_page)
          @pagination = { current_page: @products.current_page, total_pages: @products.total_pages, per: per_page, kaminari: true }
        else
          page = params[:page].to_i; page = 1 if page < 1
          total = base_scope.count
            @products = base_scope.offset((page - 1) * per_page).limit(per_page)
          total_pages = (total.to_f / per_page).ceil
          @pagination = { current_page: page, total_pages: total_pages, per: per_page, kaminari: false }
        end
      end
      format.csv do
        send_data Product.to_csv(base_scope), filename: "products-#{Time.current.strftime('%Y%m%d')}.csv"
      end
    end
  end

  def show
    @sales = @product.sales.order(performed_at: :desc).limit(20)
    @sale  = @product.sales.build
  end

  def new
    @product = Product.new
  end

  def edit; end

  def create
    @product = Product.new(product_params)
    assign_category_from_params
    Rails.logger.info("[ProductsController] Attempting create with params=#{product_params.inspect}")
    if @product.save
      Rails.logger.info("[ProductsController] Created product id=#{@product.id}")
      redirect_to @product, notice: 'Product created successfully.'
    else
      Rails.logger.warn("[ProductsController] Create failed errors=#{@product.errors.full_messages}")
      render :new, status: :unprocessable_entity
    end
  end

  def update
    Rails.logger.info("[ProductsController] Attempting update id=#{@product.id} params=#{product_params.inspect}")
    @product.assign_attributes(product_params)
    assign_category_from_params
    if @product.save
      Rails.logger.info("[ProductsController] Updated product id=#{@product.id}")
      redirect_to @product, notice: 'Product updated successfully.'
    else
      Rails.logger.warn("[ProductsController] Update failed id=#{@product.id} errors=#{@product.errors.full_messages}")
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    id = @product.id
    if @product.destroy
      Rails.logger.info("[ProductsController] Destroyed product id=#{id}")
      redirect_to products_url, notice: 'Product deleted.'
    else
      Rails.logger.error("[ProductsController] Failed destroy product id=#{id} errors=#{@product.errors.full_messages}")
      redirect_to @product, alert: 'Could not delete product.'
    end
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end

  def product_params
    params.require(:product).permit(:name, :price, :stock, :expiry_date, :location, :image, :product_category_id)
  end

  def load_categories
    @categories = ProductCategory.alphabetical
  end

  def assign_category_from_params
    name = params[:category_name].to_s.strip
    if name.present?
      cat = ProductCategory.where('LOWER(name)=?', name.downcase).first_or_create!(name: name)
      @product.product_category = cat
    else
      # if no free-text name provided, product_category_id mass-assignment (if any) remains
    end
  rescue ActiveRecord::RecordInvalid => e
    @product.errors.add(:product_category, e.record.errors.full_messages.to_sentence)
  end

  def parse_date(str)
    return nil if str.blank?
    Date.parse(str) rescue nil
  end
end
