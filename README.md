# AKADEMİK PROJE VE BÜTÇE YÖNETİM SİSTEMİ (APBY_DB)
**Veritabanı Programlama Dersi Final Projesi Teknik Dokümantasyonu**

---

## 1. Proje Özeti ve Mimari Yapı
`APBY_DB`, üniversitelerin Bilimsel Araştırma Projeleri (BAP) ve dış kaynaklı (TÜBİTAK vb.) projelerinin organizasyonel, akademik, finansal ve envanter süreçlerini uçtan uca yöneten ilişkisel bir SQL Server veritabanı sistemidir.

Sistemde toplam **5 şema** altında **34 tablo** ve ilişkisel tutarlılığı doğrulanmış **~88.000+ sentetik kayıt** yer almaktadır:

1. **`org` (Organizasyon ve Akademik Yapı – 6 Tablo):**
   `Fakulteler`, `Bolumler`, `Unvanlar`, `Arastirmacilar`, `DisKurumlar`, `Laboratuvarlar`
2. **`prj` (Proje Süreç ve Çıktı Yönetimi – 10 Tablo):**
   `ProjeTurleri`, `ProjeDurumlari`, `Projeler`, `ProjeEkibi`, `HakemDegerlendirmeleri`, `IsPaketleri`, `ProjeGorevleri`, `ProjeRaporlari`, `ProjeCiktilari`, `EtikKurulOnaylari`
3. **`fin` (Finans, Bütçe ve Satın Alma – 11 Tablo):**
   `ButceKalemleri`, `ProjeButcePlanlari`, `ButceAktarimlari`, `Tedarikciler`, `HarcamaTalepleri`, `FaturaKayitlari`, `FaturaKalemleri`, `OdemeEmirleri`, `AvansTalepleri`, `AvansMahsuplasmasi`, `BursOdemeleri`
4. **`inv` (Demirbaş ve Envanter Yönetimi – 3 Tablo):**
   `DemirbasKategorileri`, `Demirbaslar`, `DemirbasZimmetleri`
5. **`app_sys` (Sistem Yönetimi ve Denetim Logları – 4 Tablo):**
   `SistemParametreleri`, `ButceAuditLog`, `HataLoglari`, `JobCalismaLoglari`

---

## 2. Dosya Yapısı ve Kurulum Sırası
Scriptler sıfırdan kurulumda aşağıdaki sırayla tek sefer çalıştırılmalıdır:

| Sıra | Dosya Adı | Görevi |
| :--- | :--- | :--- |
| **01** | `01_Schema_ve_Tablolar.sql` | Veritabanını, 5 şemayı, 34 tabloyu, PK/FK ilişkilerini, `CHECK`/`UNIQUE` kısıtlarını ve Computed Column yapılarını oluşturur. |
| **02** | `02_Seed_Data_85K.sql` | `#Tally` (sayı tablosu) ve `SHA2_256` hash dağıtımı kullanarak ~88.000+ satırlık tutarlı veriyi yükler ve bütçe bakiyelerini senkronize eder. |
| **03** | `03_Index_ve_Viewler.sql` | Covering, Composite ve Filtered indeksleri; Standart, `WITH CHECK OPTION` ve `SCHEMABINDING` Indexed View'ları kurar; SQL 2022/2025 analizlerini ve I/O performans testlerini çalıştırır. |
| **04** | `04_Fonksiyon_SP_Cursor_Trigger.sql` | 2 Fonksiyon, 1 Audit/Bakiye Trigger'ı ve 3 Stored Procedure (biri 180.000 TL burs tavan kontrolü yapan Cursor) oluşturur. |
| **05** | `05_Backup_ve_Agent_Jobs.sql` | Full, Differential ve Transaction Log yedeklerini alır; `DBCC CHECKDB` kontrolü yapar ve gece 02:00 / 03:00 Agent Job'larını kurar. |
| **06** | `06_Canli_Sunum_Demo.sql` | Transaction, Rollback, Savepoint, Trigger, Check Option ve Cursor mekanizmalarını canlı test eder. |
| **07** | `07_Tablo_İçerikleri.sql` | 34 tablonun tamamının içeriğini şema ve tablo etiketleriyle listeler. |

---

## 3. Finansal Kurallar ve Matematiksel Model

### 3.1. Kalem Bazlı Bütçe Dağılımı
Her projenin (`2.000` proje) toplam bütçesi 3 farklı bütçe kalemine (`KalemID` 1–10) **%40**, **%35** ve **%25** oranlarıyla dağıtılır (`2.000 × 3 = 6.000` plan satırı).

### 3.2. Çift Kademeli Bakiye Koruması (Computed Column)
`fin.ProjeButcePlanlari` tablosunda kullanılabilir net bakiye (`KalanTutar`) veritabanı motoru tarafından şu formülle otomatik hesaplanır:

$$\text{KalanTutar} = \text{PlanlananTutar} - \text{HarcananTutar} - \text{BlokeTutar}$$

* **`HarcananTutar`:** `fin.FaturaKayitlari` tablosundaki kesinleşmiş faturaların proje ve kalem bazlı toplamıdır (`PlanID` 1–4500).
* **`BlokeTutar`:** Henüz faturalanmamış ancak `fin.HarcamaTalepleri` tablosunda `Beklemede` veya `Onaylandı` statüsünde olan taleplerin toplamıdır (`PlanID` 4501–5000). `Reddedildi` talepler bloke oluşturmaz.
* **Kullanılmamış Bütçeler:** Henüz talep açılmamış projelerde (`PlanID` 5001–6000) harcanan ve bloke tutarlar `0.00`'dır.

### 3.3. Deterministik ve Örüntüsüz Veri Üretimi
* **Set-Based Yükleme:** `WHILE` döngüleri yerine `#Tally` tablosu ile tek seferde `INSERT ... SELECT` yapılarak yüksek performans sağlanmıştır.
* **Modülo (`%`) ile Kalem Aktarımı:** `fin.ButceAktarimlari` tablosunda kaynak kalem `((ProjeID - 1) % 10) + 1`, hedef kalem `((ProjeID + 2) % 10) + 1` formülüyle üretilerek bir kalemin kendisine ödenek aktarması matematiksel olarak engellenmiştir.
* **SHA2_256 ile Doğal Dağılım:** `prj.ProjeCiktilari` tablosunda çıktı türleri, indeks türleri (`SCI-Expanded`, `Scopus`, `ESCI`, `TR Dizin`, `Diğer`) ve yayın tarihleri `HASHBYTES('SHA2_256', ...)` ile dağıtılmış; yalnızca akademik yayınlara (`Makale`, `Bildiri`, `Kitap Bölümü`) DOI atanırken `Patent`, `Yazılım` ve `Prototip` çıktılarında DOI alanı ilişkisel standarda uygun şekilde `NULL` bırakılmıştır.

---

## 4. Öne Çıkan Teknik Özellikler (Sunum Özeti)
* **İndeksleme Mimarisi:** Key Lookup önleyen **Covering Index**, çok kolonlu sıralama hızlandıran **Composite Index**, yalnızca aktif projeleri tutan **Filtered Index** ve diskte fiziksel tutulan **Indexed View (`WITH NOEXPAND`)**.
* **Modern T-SQL Fonksiyonları:** `DATETRUNC`, `DATE_BUCKET`, `GREATEST`, `LEAST` ve `IS NOT DISTINCT FROM`.
* **Veri Bütünlüğü ve Denetim:** `TRY...CATCH` + `ROLLBACK` + `SAVEPOINT` transaction yönetimi, `WITH CHECK OPTION` görünüm koruması, otomatik bakiye ve audit log tetikleyicisi (`Trigger`) ve `Cursor` tabanlı burs tavan denetimi.