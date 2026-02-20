require Rails.root.join("lib/sheets_client")

class ProductSheetSync
  def self.call(sheet_id:, tab_name: "Sayfa1")
    header = %w[id name category stock price is_active created_at updated_at]
    rows = Product.order(:id).pluck(:id, :name, :category, :stock, :price, :is_active, :created_at, :updated_at)

    serialized_rows = rows.map do |row|
      row.map do |value|
        case value
        when ActiveSupport::TimeWithZone, Time, DateTime
          value.iso8601
        when BigDecimal
          value.to_f
        else
          value
        end
      end
    end

    data = [ header ] + serialized_rows
    last_row = data.size
    range = "#{tab_name}!A1:H#{last_row}"
    value_range = Google::Apis::SheetsV4::ValueRange.new(values: data)

    service = SheetsClient.service
    service.update_spreadsheet_value(
      sheet_id,
      range,
      value_range,
      value_input_option: "USER_ENTERED"
    )

    data.size - 1
  end
end
