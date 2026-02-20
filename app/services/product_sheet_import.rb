require Rails.root.join("lib/sheets_client")

class ProductSheetImport
  EXPECTED_HEADER = %w[id name category stock price is_active created_at updated_at].freeze

  Result = Struct.new(:imported, :errors, keyword_init: true)

  def self.call(sheet_id:, tab_name: "Sayfa1")
    header_range = "#{tab_name}!A1:H"
    response = SheetsClient.service.get_spreadsheet_values(sheet_id, header_range)
    values = response.values || []
    return Result.new(imported: 0, errors: ["Sheet boş"]) if values.empty?

    header = values.shift.map(&:to_s)
    unless header.first(EXPECTED_HEADER.size) == EXPECTED_HEADER
      return Result.new(
        imported: 0,
        errors: ["Başlık beklenenden farklı. Beklenen: #{EXPECTED_HEADER.join(', ')}; Gelen: #{header.join(', ')}"]
      )
    end

    imported = 0
    errors = []

    values.each_with_index do |row, idx|
      row_hash = EXPECTED_HEADER.zip(row).to_h
      next if row_hash.values.all?(&:blank?)

      attrs = {
        name: row_hash["name"],
        category: row_hash["category"],
        stock: row_hash["stock"].to_i,
        price: row_hash["price"].to_f,
        is_active: ActiveModel::Type::Boolean.new.cast(row_hash["is_active"])
      }

      product = if row_hash["id"].present?
                  Product.find_or_initialize_by(id: row_hash["id"])
                else
                  Product.new
                end

      if product.update(attrs)
        imported += 1
      else
        errors << "Satır #{idx + 2}: #{product.errors.full_messages.join(', ')}"
      end
    end

    Result.new(imported:, errors:)
  end
end
