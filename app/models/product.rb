class Product < ApplicationRecord
  after_commit :enqueue_sheet_sync, on: %i[create update destroy]
  before_validation :normalize_strings

  validates :name, presence: true, length: { maximum: 120 }
  validates :category, presence: true, length: { maximum: 60 }
  validates :stock, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0, less_than: 1_000_000 }
  validates :is_active, inclusion: { in: [true, false] }

  validate :price_scale_within_two_decimals

  private

  def normalize_strings
    self.name = name&.strip
    self.category = category&.strip
  end

  def price_scale_within_two_decimals
    return if price.nil?
    return if price == price.round(2)

    errors.add(:price, :too_many_decimals)
  end

  def enqueue_sheet_sync
    ProductSheetSyncJob.perform_later
  end
end
