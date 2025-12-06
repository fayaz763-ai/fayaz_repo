module ApplicationHelper
  # Format amount in Indian Rupees (simple format – does not apply lakh/crore grouping)
  def inr(amount)
    number_to_currency(amount, unit: '₹', format: '%u%n', precision: 2)
  end

  def product_thumb(product, size: 80)
    if product.image.attached?
      image_tag product.image_variant([size, size]), class: 'rounded border bg-white', style: 'object-fit:cover; width:'+size.to_s+'px; height:'+size.to_s+'px;' , alt: product.name
    else
      content_tag :div, product.name.first&.upcase, class: 'd-flex align-items-center justify-content-center bg-secondary text-white rounded', style: "width:#{size}px;height:#{size}px;font-weight:600;"
    end
  end

  def sortable(key, label)
    current_sort = @sort
    current_dir  = @dir
    new_dir = (current_sort == key && current_dir == 'asc') ? 'desc' : 'asc'
    icon = ''
    if current_sort == key
      icon = current_dir == 'asc' ? ' ▲' : ' ▼'
    end
    cls = ['text-white','text-decoration-none','sort-link']
    cls << 'active' if current_sort == key
    query = request.query_parameters.symbolize_keys.except(:page, :stock_lt, :per).merge(sort: key, dir: new_dir)
    link_to (label + icon).html_safe, url_for(query), class: cls.join(' ')
  end
end
