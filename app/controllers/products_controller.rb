class ProductsController < ApplicationController
  before_action :set_product, only: %i[show edit update destroy]

  def index
    @products = Product.order(created_at: :desc)
  end

  def show; end

  def new
    @product = Product.new
  end

  def edit; end

  def create
    @product = Product.new(product_params)

    if @product.save
      redirect_to @product, notice: t(".created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @product.update(product_params)
      redirect_to @product, notice: t(".updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @product.destroy
    redirect_to products_path, notice: t(".destroyed")
  end

  def sync
    sheet_id = ENV["SHEET_ID"].presence || Rails.application.credentials.try(:sheet_id)
    tab_name = ENV["SHEET_TAB"].presence || Rails.application.credentials.try(:sheet_tab) || "Sayfa1"

    unless sheet_id.present?
      redirect_to products_path, alert: "SHEET_ID ayarlı değil (.env içine ekleyin)." and return
    end

    begin
      count = ProductSheetSync.call(sheet_id:, tab_name:)
      redirect_to products_path, notice: "Google Sheet'e #{count} ürün aktarıldı."
    rescue StandardError => e
      Rails.logger.error("Sheet sync failed: #{e.message}")
      redirect_to products_path, alert: "Senkronizasyon başarısız: #{e.message}"
    end
  end

  def import
    sheet_id = ENV["SHEET_ID"].presence || Rails.application.credentials.try(:sheet_id)
    tab_name = ENV["SHEET_TAB"].presence || Rails.application.credentials.try(:sheet_tab) || "Sayfa1"

    unless sheet_id.present?
      redirect_to products_path, alert: "SHEET_ID ayarlı değil (.env içine ekleyin)." and return
    end

    result = ProductSheetImport.call(sheet_id:, tab_name:)
    if result.errors.empty?
      redirect_to products_path, notice: "Google Sheet'ten #{result.imported} ürün içe aktarıldı/güncellendi."
    else
      redirect_to products_path, alert: "İçe aktarma hataları: #{result.errors.first}"
    end
  end

  def full_sync
    sheet_id = ENV["SHEET_ID"].presence || Rails.application.credentials.try(:sheet_id)
    tab_name = ENV["SHEET_TAB"].presence || Rails.application.credentials.try(:sheet_tab) || "Sayfa1"

    unless sheet_id.present?
      redirect_to products_path, alert: "SHEET_ID ayarlı değil (.env içine ekleyin)." and return
    end

    import_result = ProductSheetImport.call(sheet_id:, tab_name:)
    if import_result.errors.present?
      redirect_to products_path, alert: "İçe aktarma hatası: #{import_result.errors.first}" and return
    end

    synced = ProductSheetSync.call(sheet_id:, tab_name:)
    redirect_to products_path, notice: "Sheet'ten #{import_result.imported} ürün alındı, #{synced} ürün Sheet'e yazıldı."
  rescue StandardError => e
    Rails.logger.error("Full sync failed: #{e.message}")
    redirect_to products_path, alert: "Tam senkron başarısız: #{e.message}"
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end

  def product_params
    params.require(:product).permit(:name, :category, :stock, :price, :is_active)
  end
end
