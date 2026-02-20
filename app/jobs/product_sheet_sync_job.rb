class ProductSheetSyncJob < ApplicationJob
  queue_as :default

  def perform
    sheet_id = ENV["SHEET_ID"].presence || Rails.application.credentials.try(:sheet_id)
    return unless sheet_id.present?

    tab_name = ENV["SHEET_TAB"].presence || Rails.application.credentials.try(:sheet_tab) || "Sayfa1"
    ProductSheetSync.call(sheet_id:, tab_name:)
  rescue StandardError => e
    Rails.logger.error("ProductSheetSyncJob failed: #{e.class} - #{e.message}")
  end
end
