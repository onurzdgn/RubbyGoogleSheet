## Ürün–Google Sheets Senkron Özeti

Bu projede ürün verilerini Google Sheets ile çift yönlü senkron olacak şekilde kurdum. Tek tuşla (Senkronize Et) önce Sheet’teki kayıtları içeri alıp ardından uygulamadaki güncel veriyi tekrar Sheet’e yazıyorum. Ürün oluşturma/güncelleme/silme işlemleri arka planda otomatik olarak Sheet’e yansıyor.

### Sıfırdan Kurulum
1. Gereksinimler: Ruby 3.2.10, MySQL 8+, Bundler, Google Sheets API açık bir servis hesabı.
2. Depoyu klonla ve dizine gir:
   ```
   git clone <repo_url>
   cd crud_gsheet
   ```
3. Bağımlılıkları kur:
   ```
   bundle install
   ```
4. Ortam değişkenlerini ayarla: `.env` dosyasına Sheet bilgilerini yaz (dotenv yüklü):
   ```
   SHEET_ID=google_sheet_id
   SHEET_TAB=Sayfa1   # Sekme adı farklıysa değiştir, yazmak zorunda değilsin, varsayılan Sayfa1
   ```
5. Servis hesabı anahtarını `config/credentials/service-account.json` konumuna koy; Sheet’e “Düzenleyici” izni ver.
6. Veritabanını hazırla (MySQL çalışıyor olmalı):
   ```
   bin/rails db:create db:migrate
   ```
7. Uygulamayı çalıştır:
   ```
   bin/rails s
   ```
   Geliştirmede Active Job varsayılan async adaptörü ile çalışır; ekstra worker açmaya gerek yok. 

### Kurulum
1. `.env` dosyasına Sheet bilgilerini yazdım:
   ```
   SHEET_ID=google_sheet_id
   SHEET_TAB=Sayfa1   # Sekme adı farklıysa değiştir
   ```
2. Google Cloud’da Sheets API’yi açıp bir servis hesabı oluşturdum, JSON anahtarını `config/credentials/service-account.json` konumuna koydum (gitignore’da).
3. Servis hesabının e‑posta adresini Sheet’e “Düzenleyici” olarak ekledim.

### Sayfalar
- `/` ve `/products` (index): Ürün listesini gösterir; “Yeni Ürün” ve “Senkronize Et” butonları burada. Senkron butonu iki yönlü akışı tetikler.
- `/products/:id` (show): Tek ürünü gösterir.
- `/products/new` (new): Yeni ürün formu.
- `/products/:id/edit` (edit): Mevcut ürünü düzenleme formu.

### Çalışma Akışı
1. “Senkronize Et”:
   - Sheet’ten veriyi okur, ID eşleşirse günceller, yoksa yeni ürün açar.
   - Ardından uygulamadaki ürünleri başlıklarla birlikte A1’den başlayarak Sheet’e yazar (mevcut alt satırlara dokunmadan).
2. Otomatik senkron:
   - Ürün create/update/destroy sonrası `after_commit` ile job kuyruğa atılır, Sheet güncellenir.

### Teknik Notlar
- Sheets istemcisi: `lib/sheets_client.rb`
- Sheet’e yazan servis: `app/services/product_sheet_sync.rb`
- Sheet’ten okuyan servis: `app/services/product_sheet_import.rb`
- Tek tuş iki yönlü senkron: `products#full_sync` (route: `POST /products/full_sync`)
- Otomatik senkron job: `app/jobs/product_sheet_sync_job.rb` + `after_commit` içinde çağrılan `ProductSheetSyncJob.perform_later`.
