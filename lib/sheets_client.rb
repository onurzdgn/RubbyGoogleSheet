require "google/apis/sheets_v4"
require "googleauth"

module SheetsClient
  SCOPES = ["https://www.googleapis.com/auth/spreadsheets"].freeze

  def self.service
    @service ||= begin
      creds = Google::Auth::ServiceAccountCredentials.make_creds(
        json_key_io: File.open(Rails.root.join("config/credentials/service-account.json")),
        scope: SCOPES
      )
      creds.fetch_access_token!
      svc = Google::Apis::SheetsV4::SheetsService.new
      svc.authorization = creds
      svc
    end
  end
end
