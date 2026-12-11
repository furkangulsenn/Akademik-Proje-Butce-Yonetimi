/* ============================================================================
   DOSYA ADI : 02_Seed_Data_85K.sql
   VERİTABANI: APBY_DB
   ============================================================================ */

USE [APBY_DB];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @BaslangicZamani DATETIME2(3) = SYSDATETIME();

BEGIN TRY
    BEGIN TRANSACTION;

    -- Hazırlık: Geçici Veri Havuzları
    CREATE TABLE #Tally (N INT PRIMARY KEY);
    INSERT INTO #Tally (N)
    SELECT TOP (20000) ROW_NUMBER() OVER (ORDER BY a.object_id)
    FROM sys.all_objects a CROSS JOIN sys.all_objects b;

    CREATE TABLE #Adlar (ID INT IDENTITY(1,1) PRIMARY KEY, Ad NVARCHAR(50));
    INSERT INTO #Adlar (Ad) VALUES
    (N'Ahmet'),(N'Mehmet'),(N'Mustafa'),(N'Emre'),(N'Furkan'),
    (N'Burak'),(N'Can'),(N'Kerem'),(N'Hakan'),(N'Tolga'),
    (N'Onur'),(N'Serkan'),(N'Murat'),(N'Oğuzhan'),(N'Enes'),
    (N'Yusuf'),(N'İbrahim'),(N'Alper'),(N'Sinan'),(N'Kaan'),
    (N'Umut'),(N'Barış'),(N'Volkan'),(N'Gökhan'),(N'Tarık'),
    (N'Zeynep'),(N'Elif'),(N'Ayşe'),(N'Fatma'),(N'Merve'),
    (N'Selin'),(N'Deniz'),(N'İrem'),(N'Özge'),(N'Esra'),
    (N'Büşra'),(N'Kübra'),(N'Gamze'),(N'Ebru'),(N'Derya'),
    (N'Seda'),(N'Ceren'),(N'Melis'),(N'Pınar'),(N'Gizem'),
    (N'Betül'),(N'Aslı'),(N'Tuğba'),(N'Hande'),(N'Nihan');

    CREATE TABLE #Soyadlar (ID INT IDENTITY(1,1) PRIMARY KEY, Soyad NVARCHAR(50));
    INSERT INTO #Soyadlar (Soyad) VALUES
    (N'Yılmaz'),(N'Kaya'),(N'Demir'),(N'Çelik'),(N'Şahin'),
    (N'Yıldız'),(N'Öztürk'),(N'Aydın'),(N'Özdemir'),(N'Arslan'),
    (N'Doğan'),(N'Kılıç'),(N'Aslan'),(N'Çetin'),(N'Kara'),
    (N'Koç'),(N'Kurt'),(N'Özkan'),(N'Şimşek'),(N'Polat'),
    (N'Korkmaz'),(N'Çakır'),(N'Erdoğan'),(N'Yavuz'),(N'Can'),
    (N'Acar'),(N'Şen'),(N'Aktaş'),(N'Güler'),(N'Yalçın'),
    (N'Güneş'),(N'Bozkurt'),(N'Bulut'),(N'Keskin'),(N'Ünal'),
    (N'Turan'),(N'Gül'),(N'Özer'),(N'Işık'),(N'Kaplan'),
    (N'Avcı'),(N'Sarı'),(N'Tekin'),(N'Taş'),(N'Köse'),
    (N'Yüksel'),(N'Ateş'),(N'Aksoy'),(N'Karaca'),(N'Uysal');

    CREATE TABLE #ProjeYontem (ID INT IDENTITY(1,1) PRIMARY KEY, Yontem NVARCHAR(120));
    INSERT INTO #ProjeYontem (Yontem) VALUES
    (N'Derin Öğrenme Tabanlı'),(N'Makine Öğrenmesi ve Görüntü İşleme Destekli'),
    (N'Nesnelerin İnterneti (IoT) ve Uç Bilişim Mimarili'),(N'Bulanık Mantık ve Evrimsel Algoritma Tabanlı'),
    (N'Konvolüsyonel Sinir Ağları (CNN) ile'),(N'Çoklu Sensör Füzyonu ve Kalman Filtresi Tabanlı'),
    (N'Büyük Dil Modelleri (LLM) ve Doğal Dil İşleme Destekli'),(N'Blokzincir Tabanlı Dağıtık ve Güvenli'),
    (N'Pekiştirmeli Öğrenme (Reinforcement Learning) ile'),(N'Sayısal İkiz (Digital Twin) ve Simülasyon Tabanlı'),
    (N'FPGA Tabanlı Gerçek Zamanlı Donanım Hızlandırmalı'),(N'Zaman Serisi Analizi ve Transformer Mimarili'),
    (N'Hafifletilmiş Yapay Zeka (TinyML) Tabanlı'),(N'Spektral Görüntüleme ve Kemometri Destekli'),
    (N'Biyoinformatik ve Makine Öğrenmesi Yaklaşımlı'),(N'Kuantum İlhamlı Optimizasyon Algoritmaları ile'),
    (N'Adaptif Kontrol ve Model Öngörülü'),(N'Graf Sinir Ağları (GNN) Tabanlı'),
    (N'Hibrit Yenilenebilir Enerji ve Akıllı Şebeke Tabanlı'),(N'Otonom Sürü Zekası ve Dağıtık Haberleşme Tabanlı');

    CREATE TABLE #ProjeKonu (ID INT IDENTITY(1,1) PRIMARY KEY, Konu NVARCHAR(160));
    INSERT INTO #ProjeKonu (Konu) VALUES
    (N'İHA Görüntülerinden Tarımsal Hastalık Tespiti'),(N'Akıllı Kampüs Enerji Tüketimi Yük Dengeleme'),
    (N'Gömülü Sistemlerde Gerçek Zamanlı Siber Saldırı Tespiti'),(N'Mobil Sensör Füzyonu ile Konum Tabanlı Bina Tanıma'),
    (N'Otonom Dronlar İçin Uçuş Kontrol Algoritmaları'),(N'Endüstriyel Üretim Hatlarında Kestirimci Bakım'),
    (N'Radyolojik Görüntülerden Erken Evre Tümör Segmentasyonu'),(N'Lityum-İyon Batarya Paketlerinde Sağlık Durumu Kestirimi'),
    (N'Kentsel Trafik Akışı ve Akıllı Kavşak Yönetimi'),(N'Deprem Sonrası Enkaz Altı Canlı Tespiti Radar İşleme'),
    (N'Su Kaynaklarında Ağır Metal Kirliliği Uzaktan İzleme'),(N'Akıllı Seralarda Mikro İklim ve Sulama Kontrolü'),
    (N'Elektrikli Araç Şarj İstasyonları Dinamik Güç Yönetimi'),(N'SCADA Kontrol Sistemlerinde Sıfır Gün Saldırı Analizi'),
    (N'Yüksek İrtifa İHA Haberleşmesinde Anti-Jamming Anten'),(N'EEG/ECG Sinyallerinden Uyku Apnesi ve Aritmi Tanısı'),
    (N'KOBİ Üretim Süreçlerinde Karbon Ayak İzi İzleme'),(N'Otonom Kara Araçları İçin LIDAR Tabanlı Engelden Kaçınma'),
    (N'Fotovoltaik Güneş Panellerinde Termal Hücre Hatası Tespiti'),(N'Türkçe Bilimsel Metinlerde İntihal ve İçerik Doğrulama');

    CREATE TABLE #ProjeOdak (ID INT IDENTITY(1,1) PRIMARY KEY, Odak NVARCHAR(80));
    INSERT INTO #ProjeOdak (Odak) VALUES
    (N'Sisteminin Geliştirilmesi'),
    (N'Modelinin Optimizasyonu'),
    (N'Prototip Tasarımı ve Gerçeklenmesi'),
    (N'Performans ve Güvenilirlik Analizi'),
    (N'Karar Destek ve Otomasyon Uygulaması');

    CREATE TABLE #MalzemeHavuzu (ID INT IDENTITY(1,1) PRIMARY KEY, Ad NVARCHAR(180));
    INSERT INTO #MalzemeHavuzu (Ad) VALUES
    (N'NVIDIA RTX 4070 Ti GPU İş İstasyonu'),
    (N'Pixhawk 6C Otopilot Kontrol Kartı'),
    (N'LIDAR 360 Derece Mesafe Sensörü'),
    (N'Endüstriyel Radyometrik Termal Kamera'),
    (N'Yüksek Hassasiyetli RTK GPS Modülü'),
    (N'42U 19 İnç Sunucu Raf Kabini'),
    (N'Endüstriyel 3D Yazıcı ve Karbon Filament Seti'),
    (N'Yıllık MATLAB & Simulink Akademik Lisansı'),
    (N'Bulut GPU Sunucu Kiralama Hizmeti'),
    (N'Ulusal Kongre Katılım ve Konaklama Bedeli'),
    (N'4 Kanallı 200 MHz Dijital Osiloskop'),
    (N'NVIDIA Jetson AGX Orin 64GB Geliştirici Kiti'),
    (N'6 Eksenli Masaüstü Robotik Kol Manipülatörü'),
    (N'Spektrofotometre ve Optik Ölçüm Kiti'),
    (N'Endüstriyel LoRaWAN Ağ Geçidi ve Düğüm Seti');

    -- 1. Şema: org
    INSERT INTO org.Fakulteler (FakulteAdi, FakulteKodu) VALUES
    (N'Mühendislik, Mimarlık ve Tasarım Fakültesi', N'MMTF'),
    (N'Uygulamalı Bilimler Fakültesi', N'UBF'),
    (N'Sağlık Bilimleri Fakültesi', N'SBF'),
    (N'Develi Hüseyin Şahin Meslek Yüksekokulu', N'DHSMYO'),
    (N'İncesu Ayşe ve Saffet Arslan Sağlık Hizmetleri MYO', N'ISHMYO'),
    (N'Bünyan Meslek Yüksekokulu', N'BMYO'),
    (N'Tomarza Mustafa Akıncıoğlu Meslek Yüksekokulu', N'TMAMYO'),
    (N'Pınarbaşı Meslek Yüksekokulu', N'PMYO'),
    (N'Yahyalı Meslek Yüksekokulu', N'YMYO'),
    (N'Yeşilhisar Meslek Yüksekokulu', N'YHMYO'),
    (N'Lisansüstü Eğitim Enstitüsü', N'LEE'),
    (N'Fen Bilimleri Araştırma Enstitüsü', N'FBAE'),
    (N'Sosyal Bilimler Araştırma Enstitüsü', N'SBAE'),
    (N'Bilişim ve Yapay Zeka Teknolojileri Enstitüsü', N'BYZTE'),
    (N'Enerji ve Çevre Teknolojileri Enstitüsü', N'ECTE'),
    (N'Biyoteknoloji ve Sağlık Araştırmaları Enstitüsü', N'BSAE'),
    (N'Savunma ve Havacılık Teknolojileri Enstitüsü', N'SHTE'),
    (N'Tarım ve Gıda İnovasyon Enstitüsü', N'TGIE'),
    (N'Malzeme ve Nanoteknoloji Enstitüsü', N'MNTE'),
    (N'Teknoloji Transfer ve İnovasyon Merkezi', N'TTIM');

    CREATE TABLE #BolumSablon (FakID INT, BolumAdi NVARCHAR(150));
    INSERT INTO #BolumSablon (FakID, BolumAdi) VALUES
    (1, N'Bilgisayar Mühendisliği'),(1, N'Elektrik-Elektronik Mühendisliği'),(1, N'Yazılım Mühendisliği'),(1, N'Makine Mühendisliği'),(1, N'Endüstri Mühendisliği'),(1, N'Mimarlık'),
    (2, N'Yönetim Bilişim Sistemleri'),(2, N'Uluslararası Ticaret ve Lojistik'),(2, N'Finans ve Bankacılık'),(2, N'Gastronomi ve Mutfak Sanatları'),(2, N'Havacılık Yönetimi'),(2, N'Bilişim Sistemleri ve Teknolojileri'),
    (3, N'Hemşirelik'),(3, N'Fizyoterapi ve Rehabilitasyon'),(3, N'Beslenme ve Diyetetik'),(3, N'Sağlık Yönetimi'),(3, N'Ebelik'),(3, N'Odyoloji'),
    (4, N'Bilgisayar Programcılığı'),(4, N'Gıda Teknolojisi'),(4, N'Organik Tarım'),(4, N'Harita ve Kadastro'),(4, N'Muhasebe ve Vergi Uygulamaları'),(4, N'Lojistik'),
    (5, N'İlk ve Acil Yardım'),(5, N'Tıbbi Görüntüleme Teknikleri'),(5, N'Tıbbi Laboratuvar Teknikleri'),(5, N'Fizyoterapi Programı'),(5, N'Anestezi'),(5, N'Eczane Hizmetleri'),
    (6, N'Sivil Savunma ve İtfaiyecilik'),(6, N'Özel Güvenlik ve Koruma'),(6, N'Ceza İnfaz ve Güvenlik Hizmetleri'),(6, N'Sosyal Hizmetler'),(6, N'Büro Yönetimi'),(6, N'Mülkiyet Koruma'),
    (7, N'İnşaat Teknolojisi'),(7, N'Yapı Denetimi'),(7, N'Elektrik Enerjisi Üretim'),(7, N'Makine Resim ve Konstrüksiyon'),(7, N'İç Mekan Tasarımı'),(7, N'Geoteknik'),
    (8, N'Veterinerlik ve Laborant'),(8, N'Bitki Koruma'),(8, N'Tohumculuk Teknolojisi'),(8, N'Su Ürünleri'),(8, N'Tarımsal İşletmecilik'),(8, N'Bahçe Tarımı'),
    (9, N'Maden Teknolojisi'),(9, N'Kimya Teknolojisi'),(9, N'Metalurji'),(9, N'Endüstriyel Kalıpçılık'),(9, N'Kaynak Teknolojisi'),(9, N'Otomotiv Teknolojisi'),
    (10, N'Turizm ve Otel İşletmeciliği'),(10, N'Kültürel Miras ve Turizm'),(10, N'Uygulamalı İngilizce Çevirmenlik'),(10, N'Halkla İlişkiler ve Tanıtım'),(10, N'Dış Ticaret'),(10, N'Pazarlama'),
    (11, N'Bilgisayar Mühendisliği ABD'),(11, N'Elektrik-Elektronik Mühendisliği ABD'),(11, N'İşletme ABD'),(11, N'Sağlık Bilimleri ABD'),(11, N'Disiplinlerarası Yapay Zeka ABD'),(11, N'Veri Bilimi ABD'),
    (12, N'Uygulamalı Matematik ABD'),(12, N'Hesaplamalı Fizik ABD'),(12, N'Analitik Kimya ABD'),(12, N'Moleküler Biyoloji ABD'),(12, N'İstatistik ve Veri Analitiği ABD'),(12, N'Kuantum Hesaplama ABD'),
    (13, N'Sayısal Ekonomi ABD'),(13, N'Teknoloji Politikaları ABD'),(13, N'Dijital Dönüşüm Yönetimi ABD'),(13, N'İnovasyon Ekonomisi ABD'),(13, N'Bilim Tarihi ABD'),(13, N'Kentsel Politika ABD'),
    (14, N'Derin Öğrenme Sistemleri ABD'),(14, N'Doğal Dil İşleme ABD'),(14, N'Bilgisayarlı Görü ABD'),(14, N'Siber Güvenlik ve Kriptoloji ABD'),(14, N'Bulut ve Uç Bilişim ABD'),(14, N'Otonom Sistemler ABD'),
    (15, N'Yenilenebilir Enerji Sistemleri ABD'),(15, N'Akıllı Şebekeler ABD'),(15, N'Enerji Depolama Teknolojileri ABD'),(15, N'İklim Değişikliği ve Sürdürülebilirlik ABD'),(15, N'Atık Yönetimi ABD'),(15, N'Temiz Üretim ABD'),
    (16, N'Biyoinformatik ABD'),(16, N'Tıbbi Cihaz Tasarımı ABD'),(16, N'Genomik ve Proteomik ABD'),(16, N'Doku Mühendisliği ABD'),(16, N'Farmasötik Biyoteknoloji ABD'),(16, N'Nöroteknoloji ABD'),
    (17, N'İnsansız Hava Sistemleri ABD'),(17, N'Radar ve Elektronik Harp ABD'),(17, N'Aviyonik Sistemler ABD'),(17, N'Uydu Teknolojileri ABD'),(17, N'Kompozit Yapılar ABD'),(17, N'İtki Sistemleri ABD'),
    (18, N'Akıllı Tarım Teknolojileri ABD'),(18, N'Gıda Güvenliği ve Kalite ABD'),(18, N'Biyosistem Mühendisliği ABD'),(18, N'Hassas Hayvancılık ABD'),(18, N'Tarımsal Biyoteknoloji ABD'),(18, N'Su Kaynakları Yönetimi ABD'),
    (19, N'Nanomalzemeler ABD'),(19, N'Yarı İletken Teknolojileri ABD'),(19, N'İnce Film ve Kaplama ABD'),(19, N'Akıllı Polimerler ABD'),(19, N'Eklemeli İmalat ABD'),(19, N'Biyomalzemeler ABD'),
    (20, N'Fikri Mülkiyet ve Patent Birimi'),(20, N'Üniversite-Sanayi İşbirliği Birimi'),(20, N'Proje Geliştirme Ofisi'),(20, N'Girişimcilik ve Kuluçka Merkezi'),(20, N'Uluslararası Fonlar Birimi'),(20, N'Ticarileştirme Ofisi');

    INSERT INTO org.Bolumler (FakulteID, BolumAdi)
    SELECT FakID, BolumAdi FROM #BolumSablon ORDER BY FakID, BolumAdi;

    INSERT INTO org.Unvanlar (UnvanAdi, UnvanKisa) VALUES
    (N'Profesör Doktor', N'Prof. Dr.'),
    (N'Doçent Doktor', N'Doç. Dr.'),
    (N'Doktor Öğretim Üyesi', N'Dr. Öğr. Üyesi'),
    (N'Öğretim Görevlisi Doktor', N'Öğr. Gör. Dr.'),
    (N'Öğretim Görevlisi', N'Öğr. Gör.'),
    (N'Araştırma Görevlisi Doktor', N'Arş. Gör. Dr.'),
    (N'Araştırma Görevlisi', N'Arş. Gör.'),
    (N'Doktora Bursiyeri', N'Dr. Bursiyeri'),
    (N'Yüksek Lisans Bursiyeri', N'YL Bursiyeri'),
    (N'Lisans Araştırma Bursiyeri', N'Lisans Bursiyeri');

    INSERT INTO org.Arastirmacilar (BolumID, UnvanID, Ad, Soyad, ORCID, SicilNo, Email, AktifMi)
    SELECT 
        (ABS(CHECKSUM(NEWID())) % 120) + 1,
        CASE 
            WHEN t.N <= 220 THEN 1
            WHEN t.N <= 480 THEN 2
            WHEN t.N <= 820 THEN 3
            WHEN t.N <= 1050 THEN 6
            WHEN t.N <= 1220 THEN 7
            ELSE 8 + (t.N % 3)
        END,
        a.Ad,
        s.Soyad,
        CONCAT(
            RIGHT(CONCAT('0000', (1000 + (t.N * 7) % 8999)), 4), '-',
            RIGHT(CONCAT('0000', (2000 + (t.N * 13) % 7999)), 4), '-',
            RIGHT(CONCAT('0000', (3000 + (t.N * 19) % 6999)), 4), '-',
            RIGHT(CONCAT('0000', t.N), 4)
        ),
        CONCAT(N'KYU-', RIGHT(CONCAT('00000', t.N), 5)),
        LOWER(
            REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(a.Ad, N'İ', 'i'), N'I', 'i'), N'ı', 'i'), N'Ş', 's'), N'Ğ', 'g'), N'Ü', 'u'), N'Ö', 'o')
            + '.' +
            REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(s.Soyad, N'İ', 'i'), N'I', 'i'), N'ı', 'i'), N'Ş', 's'), N'Ğ', 'g'), N'Ü', 'u'), N'Ö', 'o')
            + CAST(t.N AS VARCHAR(5)) + '@kayseri.edu.tr'
        ),
        CASE WHEN t.N % 40 = 0 THEN 0 ELSE 1 END
    FROM #Tally t
    INNER JOIN #Adlar a ON a.ID = ((t.N - 1) % 50) + 1
    INNER JOIN #Soyadlar s ON s.ID = (((t.N - 1) / 50) * 7 + (t.N - 1)) % 50 + 1
    WHERE t.N <= 1500
    ORDER BY t.N;

    ;WITH KurumSablon AS (
        SELECT * FROM (VALUES
            (1, N'TÜBİTAK ARDEB', N'Kamu'),
            (2, N'TÜBİTAK BİDEB', N'Kamu'),
            (3, N'Kayseri Üniversitesi BAP Koordinatörlüğü', N'BAP'),
            (4, N'KOSGEB Kayseri İl Müdürlüğü', N'Kamu'),
            (5, N'ASELSAN A.Ş. Ar-Ge Merkezi', N'Özel Sektör'),
            (6, N'ASPİLSAN Enerji Sanayi ve Ticaret A.Ş.', N'Özel Sektör'),
            (7, N'Erciyes Teknopark A.Ş.', N'Özel Sektör'),
            (8, N'Orta Anadolu Kalkınma Ajansı (ORAN)', N'Kamu'),
            (9, N'Ufuk Avrupa (Horizon Europe) Konsorsiyumu', N'Uluslararası'),
            (10, N'Türkiye Teknoloji Takımı Vakfı (T3)', N'STK')
        ) k(ID, Ad, Tur)
    )
    INSERT INTO org.DisKurumlar (KurumAdi, KurumTuru, VergiNo)
    SELECT 
        CASE WHEN t.N <= 10 THEN ks.Ad ELSE CONCAT(ks.Ad, N' - ', ((t.N - 1) / 10) + 1, N'. Birim') END,
        ks.Tur,
        CAST(1000000000 + CAST(t.N AS BIGINT) * 10007 AS NVARCHAR(10))
    FROM #Tally t
    INNER JOIN KurumSablon ks ON ks.ID = ((t.N - 1) % 10) + 1
    WHERE t.N <= 80
    ORDER BY t.N;

    ;WITH LabAdlari AS (
        SELECT * FROM (VALUES
            (1, N'Yapay Zeka ve Derin Öğrenme Laboratuvarı'),
            (2, N'Otonom Sistemler ve İHA Uçuş Kontrol Laboratuvarı'),
            (3, N'Gömülü Sistemler ve FPGA Tasarım Laboratuvarı'),
            (4, N'Siber Güvenlik ve Ağ Analizi Laboratuvarı'),
            (5, N'Biyomedikal Sinyal ve Görüntü İşleme Laboratuvarı'),
            (6, N'Yenilenebilir Enerji ve Batarya Test Laboratuvarı'),
            (7, N'Endüstriyel Otomasyon ve Robotik Laboratuvarı'),
            (8, N'Nesnelerin İnterneti (IoT) ve Akıllı Sensör Laboratuvarı'),
            (9, N'Yüksek Başarımlı Hesaplama (HPC) Merkezi'),
            (10, N'Malzeme Karakterizasyon ve Termal Analiz Laboratuvarı')
        ) l(ID, Ad)
    )
    INSERT INTO org.Laboratuvarlar (BolumID, SorumluID, LabAdi, BinaKat)
    SELECT 
        ((t.N - 1) % 120) + 1,
        ((t.N * 7) % 800) + 1,
        CONCAT(la.Ad, N' - ', ((t.N - 1) / 10) + 1),
        CONCAT(CHAR(65 + (t.N % 6)), N' Blok ', (t.N % 4) + 1, N'. Kat No:', 100 + t.N)
    FROM #Tally t
    INNER JOIN LabAdlari la ON la.ID = ((t.N - 1) % 10) + 1
    WHERE t.N <= 100
    ORDER BY t.N;

    -- 2. Şema: prj
    INSERT INTO prj.ProjeTurleri (TurAdi, MaxSureAy, UstButceLimiti) VALUES
    (N'TÜBİTAK 1001 - Bilimsel ve Teknolojik Araştırma Projeleri', 36, 2400000.00),
    (N'TÜBİTAK 1002 - Hızlı Destek Programı', 12, 150000.00),
    (N'TÜBİTAK 3501 - Kariyer Geliştirme Programı', 36, 1500000.00),
    (N'TÜBİTAK 2209-A - Üniversite Öğrencileri Araştırma Projeleri', 12, 25000.00),
    (N'TÜBİTAK 2209-B - Sanayiye Yönelik Lisans Araştırma Projeleri', 12, 35000.00),
    (N'TÜBİTAK 1505 - Üniversite-Sanayi İşbirliği Destek Programı', 24, 3000000.00),
    (N'BAP - Genel Araştırma Projesi (GAP)', 24, 400000.00),
    (N'BAP - Hızlı Destek Projesi (HDP)', 12, 100000.00),
    (N'BAP - Lisansüstü Tez Projesi (YL/DR)', 18, 120000.00),
    (N'BAP - Güdümlü Araştırma Projesi (GÜP)', 36, 1200000.00),
    (N'TÜSEB - A Grubu Acil Ar-Ge Proje Desteği', 18, 600000.00),
    (N'TÜSEB - B Grubu Stratejik Ar-Ge Proje Desteği', 36, 2500000.00),
    (N'KOSGEB - Ar-Ge, Ür-Ge ve İnovasyon Destek Programı', 24, 1800000.00),
    (N'Ufuk Avrupa (Horizon Europe) Uluslararası Konsorsiyum', 48, 8000000.00),
    (N'Sanayi Ortaklı Sözleşmeli Ar-Ge Projesi', 24, 2000000.00);

    INSERT INTO prj.ProjeDurumlari (DurumAdi) VALUES
    (N'Başvuru'), (N'Hakemde'), (N'Yürürlükte'), (N'Askıda'),
    (N'Tamamlandı'), (N'Süresi Doldu'), (N'İptal');

    INSERT INTO prj.Projeler (
        ProjeKodu, Baslik, YurutucuID, KurumID, ProjeTurID, DurumID,
        BaslangicTarihi, BitisTarihi, ToplamButce
    )
    SELECT 
        CONCAT(N'KYU-PRJ-', 2023 + (t.N % 4), N'-', RIGHT(CONCAT('0000', t.N), 4)),
        CONCAT(y.Yontem, N' ', k.Konu, N' ', o.Odak),
        ((t.N * 3 - 1) % 850) + 1,
        ((t.N - 1) % 80) + 1,
        pt.ProjeTurID,
        d.DurumID,
        d.BasTar,
        DATEADD(MONTH, CASE WHEN pt.MaxSureAy >= 18 THEN 18 ELSE pt.MaxSureAy END, d.BasTar),
        CAST(ROUND(pt.UstButceLimiti * (0.40 + ((t.N % 45) * 0.01)), 2) AS DECIMAL(18,2))
    FROM #Tally t
    INNER JOIN #ProjeYontem y ON y.ID = ((t.N - 1) % 20) + 1
    INNER JOIN #ProjeKonu   k ON k.ID = ((((t.N - 1) / 20) + (t.N - 1) * 3) % 20) + 1
    INNER JOIN #ProjeOdak   o ON o.ID = ((((t.N - 1) / 400) + (t.N - 1)) % 5) + 1
    INNER JOIN prj.ProjeTurleri pt ON pt.ProjeTurID = ((t.N - 1) % 15) + 1
    CROSS APPLY (
        SELECT 
            CASE 
                WHEN t.N % 20 = 0 THEN 1
                WHEN t.N % 20 = 1 THEN 2
                WHEN t.N % 20 IN (2, 3) THEN 5
                WHEN t.N % 20 = 4 THEN 6
                WHEN t.N % 20 = 5 THEN 4
                WHEN t.N % 20 = 6 THEN 7
                ELSE 3
            END AS DurumID,
            CASE 
                WHEN t.N % 20 = 0 THEN DATEADD(DAY, 15 + (t.N % 30), CAST('2026-12-10' AS DATE))
                WHEN t.N % 20 = 1 THEN DATEADD(DAY, 5 + (t.N % 20), CAST('2026-12-10' AS DATE))
                WHEN t.N % 20 IN (2, 3, 4) THEN DATEADD(DAY, -(600 + (t.N % 300)), CAST('2026-12-10' AS DATE))
                ELSE DATEADD(DAY, -(30 + (t.N % 360)), CAST('2026-12-10' AS DATE))
            END AS BasTar
    ) d
    WHERE t.N <= 2000
    ORDER BY t.N;

    INSERT INTO prj.ProjeEkibi (
        ProjeID, ArastirmaciID, ProjeRolu, BursiyerMi, AylikBursTutari, KatilimTarihi
    )
    SELECT 
        p.ProjeID,
        CASE ekip.Sira
            WHEN 1 THEN p.YurutucuID
            WHEN 2 THEN (p.YurutucuID % 850) + 1
            ELSE 1221 + ((p.ProjeID - 1) % 275)
        END,
        CASE ekip.Sira WHEN 1 THEN N'Yürütücü' WHEN 2 THEN N'Araştırmacı' ELSE N'Bursiyer' END,
        CASE WHEN ekip.Sira = 3 THEN 1 ELSE 0 END,
        CASE WHEN ekip.Sira = 3 THEN CAST(12000.00 + ((p.ProjeID % 8) * 1500.00) AS DECIMAL(18,2)) ELSE 0.00 END,
        p.BaslangicTarihi
    FROM prj.Projeler p
    CROSS JOIN (VALUES (1),(2),(3)) ekip(Sira)
    ORDER BY p.ProjeID, ekip.Sira;

    INSERT INTO prj.HakemDegerlendirmeleri (ProjeID, HakemID, Puan, Karar, DegerlendirmeTarihi)
    SELECT 
        ((t.N - 1) % 2000) + 1,
        CASE WHEN t.N <= 2000 THEN ((t.N * 11) % 400) + 1 ELSE ((t.N * 13) % 400) + 401 END,
        puan.P,
        CASE WHEN puan.P >= 75.00 THEN N'Kabul' WHEN puan.P >= 55.00 THEN N'Revizyon' ELSE N'Ret' END,
        DATEADD(DAY, -((t.N % 300) + 1), SYSDATETIME())
    FROM #Tally t
    CROSS APPLY (SELECT CAST(45.00 + (t.N % 56) AS DECIMAL(5,2)) AS P) puan
    WHERE t.N <= 3000
    ORDER BY t.N;

    INSERT INTO prj.IsPaketleri (ProjeID, PaketNo, PaketAdi, BaslangicTarihi, BitisTarihi)
    SELECT 
        p.ProjeID,
        wp.PaketNo,
        CASE wp.PaketNo
            WHEN 1 THEN N'İP-1: Literatür Taraması, Gereksinim Analizi ve Sistem Mimarisi'
            WHEN 2 THEN N'İP-2: Algoritma Geliştirme, Prototip Üretimi ve Laboratuvar Testleri'
            ELSE N'İP-3: Saha Doğrulaması, Performans Optimizasyonu ve Yaygınlaştırma'
        END,
        DATEADD(MONTH, (wp.PaketNo - 1) * 4, p.BaslangicTarihi),
        DATEADD(MONTH, wp.PaketNo * 4, p.BaslangicTarihi)
    FROM prj.Projeler p
    CROSS JOIN (VALUES (1),(2),(3)) wp(PaketNo)
    WHERE wp.PaketNo <= 2 OR p.ProjeID <= 1000
    ORDER BY p.ProjeID, wp.PaketNo;

    ;WITH GorevSablon AS (
        SELECT * FROM (VALUES
            (1, N'Ulusal ve uluslararası indeksli yayınların sistematik derlenmesi'),
            (2, N'Sensör ve kamera veri toplama protokollerinin oluşturulması'),
            (3, N'Eğitim ve test veri setlerinin etiketlenmesi ve artırımı'),
            (4, N'Algoritma başarım metriklerinin (F1, mAP, RMSE) kıyaslanması'),
            (5, N'Prototip donanım üzerinde gerçek zamanlı gecikme testleri'),
            (6, N'Saha ölçüm verilerinin istatistiksel doğrulaması'),
            (7, N'Proje gelişme ve sonuç raporlarının düzenlenmesi'),
            (8, N'SCI-Exp indeksli dergi makalesi taslağının hazırlanması')
        ) g(ID, Ad)
    )
    INSERT INTO prj.ProjeGorevleri (IsPaketiID, SorumluID, GorevAdi, Oncelik, TamamlanmaOrani, SonTarih)
    SELECT 
        ip.IsPaketiID,
        pe.ArastirmaciID,
        gs.Ad,
        CAST(((t.N + ((t.N - 1) / 5000)) % 4) + 1 AS TINYINT),
        CASE WHEN t.N % 3 = 0 THEN 100 ELSE (t.N * 15) % 95 END,
        DATEADD(DAY, -(((t.N - 1) / 5000) * 15), ip.BitisTarihi)
    FROM #Tally t
    INNER JOIN prj.IsPaketleri ip ON ip.IsPaketiID = ((t.N - 1) % 5000) + 1
    INNER JOIN prj.ProjeEkibi pe ON pe.ProjeID = ip.ProjeID AND pe.ProjeRolu = CASE WHEN t.N % 2 = 0 THEN N'Yürütücü' ELSE N'Araştırmacı' END
    INNER JOIN GorevSablon gs ON gs.ID = (((t.N - 1) + ((t.N - 1) / 5000) * 3) % 8) + 1
    WHERE t.N <= 8000
    ORDER BY t.N;

    INSERT INTO prj.ProjeRaporlari (ProjeID, RaporTuru, DonemNo, TeslimTarihi, OnayDurumu)
    SELECT 
        ((t.N - 1) % 2000) + 1,
        CASE WHEN t.N <= 2000 THEN N'Gelişme Raporu' ELSE N'Mali Rapor' END,
        ((t.N - 1) / 2000) + 1,
        DATEADD(DAY, -(t.N % 180), CAST('2026-12-01' AS DATE)),
        CASE t.N % 5 WHEN 0 THEN N'İncelemede' WHEN 1 THEN N'Revizyon İstendi' ELSE N'Onaylandı' END
    FROM #Tally t
    WHERE t.N <= 3500
    ORDER BY t.N;

   INSERT INTO prj.ProjeCiktilari (ProjeID, CiktiTuru, Baslik, DOI, IndeksTuru, YayinTarihi)
    SELECT 
        p.ProjeID,
        ct.CiktiTuru,
        LEFT(
            CONCAT(
                p.Baslik,
                CASE ct.CiktiTuru
                    WHEN N'Makale'       THEN N' Üzerine Deneysel Analiz ve Bulgular'
                    WHEN N'Bildiri'      THEN N' İçin Ön Tasarım ve Değerlendirme'
                    WHEN N'Kitap Bölümü' THEN N': Kavramsal Çerçeve ve Uygulamalar'
                    WHEN N'Patent'       THEN N' - Buluş ve Faydalı Model Başvurusu'
                    WHEN N'Yazılım'      THEN N' - Açık Kaynak Yazılım Kütüphanesi'
                    ELSE                      N' - Laboratuvar Prototip Gerçeklemesi'
                END
            ), 300
        ),
        CASE 
            WHEN ct.CiktiTuru IN (N'Makale', N'Bildiri', N'Kitap Bölümü')
                THEN CONCAT(N'10.1109/KYU.2026.', RIGHT(CONCAT('00000', t.N), 5))
            ELSE NULL
        END,
        CASE 
            WHEN ct.CiktiTuru IN (N'Yazılım', N'Prototip', N'Patent') THEN N'Diğer'
            ELSE CASE ((CAST(SUBSTRING(h.H, 5, 4) AS INT) & 2147483647) % 4)
                     WHEN 0 THEN N'SCI-Expanded'
                     WHEN 1 THEN N'Scopus'
                     WHEN 2 THEN N'ESCI'
                     ELSE N'TR Dizin'
                 END
        END,
        DATEADD(DAY, -((CAST(SUBSTRING(h.H, 9, 4) AS INT) & 2147483647) % 360 + 5), CAST('2026-12-01' AS DATE))
    FROM #Tally t
    INNER JOIN prj.Projeler p ON p.ProjeID = ((t.N - 1) % 2000) + 1
    CROSS APPLY (
        SELECT HASHBYTES('SHA2_256', CONCAT('CIKTI_', t.N)) AS H
    ) h
    CROSS APPLY (
        SELECT CASE ((CAST(SUBSTRING(h.H, 1, 4) AS INT) & 2147483647) % 6)
            WHEN 0 THEN N'Makale'
            WHEN 1 THEN N'Bildiri'
            WHEN 2 THEN N'Patent'
            WHEN 3 THEN N'Yazılım'
            WHEN 4 THEN N'Prototip'
            ELSE N'Kitap Bölümü'
        END AS CiktiTuru
    ) ct
    WHERE t.N <= 3000
    ORDER BY t.N;

    INSERT INTO prj.EtikKurulOnaylari (ProjeID, KararNo, OnayTarihi, GecerlilikBitisTarihi)
    SELECT 
        t.N,
        CONCAT(N'ETIK-2025/', RIGHT(CONCAT('0000', t.N), 4)),
        p.BaslangicTarihi,
        p.BitisTarihi
    FROM #Tally t
    INNER JOIN prj.Projeler p ON p.ProjeID = t.N
    WHERE t.N <= 800
    ORDER BY t.N;

    -- 3. Şema: fin
    INSERT INTO fin.ButceKalemleri (KalemKodu, KalemAdi) VALUES
    (N'03.2', N'Tüketime Yönelik Mal ve Malzeme Alımları (Sarf)'),
    (N'03.3', N'Yolluklar ve Saha Çalışması Giderleri'),
    (N'03.5', N'Hizmet Alımları (Analiz, Test, Danışmanlık)'),
    (N'03.7', N'Menkul Mal, Gayrimaddi Hak Alım ve Bakım Giderleri'),
    (N'05.4', N'Bursiyer Ödemeleri (Lisans / YL / Doktora)'),
    (N'06.1', N'Makine-Teçhizat ve Laboratuvar Cihaz Alımları'),
    (N'06.3', N'Bilgisayar, Sunucu ve Bilişim Donanım Alımları'),
    (N'06.5', N'Yazılım Lisans ve Bulut Bilişim Abonelikleri'),
    (N'03.8', N'Yayın, Konferans Katılım ve Patent Başvuru Giderleri'),
    (N'03.9', N'Diğer Proje Yürütme ve Prototip İmalat Giderleri');

    INSERT INTO fin.ProjeButcePlanlari (ProjeID, KalemID, PlanlananTutar, HarcananTutar, BlokeTutar)
    SELECT 
        p.ProjeID,
        k.KalemID,
        CASE k.Sira
            WHEN 1 THEN CAST(ROUND(p.ToplamButce * 0.40, 2) AS DECIMAL(18,2))
            WHEN 2 THEN CAST(ROUND(p.ToplamButce * 0.35, 2) AS DECIMAL(18,2))
            ELSE p.ToplamButce - CAST(ROUND(p.ToplamButce * 0.40, 2) AS DECIMAL(18,2)) - CAST(ROUND(p.ToplamButce * 0.35, 2) AS DECIMAL(18,2))
        END,
        0.00,
        0.00
    FROM prj.Projeler p
    CROSS APPLY (
        SELECT 1 AS Sira, ((p.ProjeID - 1) % 10) + 1 AS KalemID
        UNION ALL
        SELECT 2 AS Sira, ((p.ProjeID + 2) % 10) + 1 AS KalemID
        UNION ALL
        SELECT 3 AS Sira, ((p.ProjeID + 5) % 10) + 1 AS KalemID
    ) k
    ORDER BY p.ProjeID, k.Sira;

    INSERT INTO fin.ButceAktarimlari (ProjeID, KaynakKalemID, HedefKalemID, AktarilanTutar, Aciklama, AktarimTarihi)
    SELECT 
        p.ProjeID,
        ((p.ProjeID - 1) % 10) + 1,
        ((p.ProjeID + 2) % 10) + 1,
        CAST(500.00 + (t.N % 1500) AS DECIMAL(18,2)),
        N'Saha testi donanım ihtiyacı nedeniyle kalemler arası ödenek revizyonu',
        DATEADD(DAY, -(t.N % 120), SYSDATETIME())
    FROM #Tally t
    INNER JOIN prj.Projeler p ON p.ProjeID = t.N
    WHERE t.N <= 1200
    ORDER BY t.N;

    ;WITH FirmaKok AS (
        SELECT * FROM (VALUES
            (1, N'Anadolu Bilişim Sistemleri', N'Ltd. Şti.', N'Kayseri'),
            (2, N'Erciyes Elektronik ve Otomasyon', N'A.Ş.', N'Kayseri'),
            (3, N'Kayseri Lab Cihazları', N'Tic. Ltd. Şti.', N'Kayseri'),
            (4, N'TeknoSensör Mühendislik', N'A.Ş.', N'Ankara'),
            (5, N'İç Anadolu Bilimsel Sarf Malzeme', N'Ltd. Şti.', N'Kayseri'),
            (6, N'Kapadokya Havacılık ve İHA Teknolojileri', N'A.Ş.', N'Kayseri'),
            (7, N'Boğaziçi Bilimsel Ölçüm Cihazları', N'A.Ş.', N'İstanbul'),
            (8, N'ODTÜ Teknokent Yazılım Çözümleri', N'A.Ş.', N'Ankara'),
            (9, N'Aladağ Endüstriyel Robotik ve Mekatronik', N'Ltd. Şti.', N'Kayseri'),
            (10, N'Kızılırmak Enerji ve Batarya Sistemleri', N'A.Ş.', N'Kayseri')
        ) f(ID, Ad, Tur, Sehir)
    )
    INSERT INTO fin.Tedarikciler (FirmaAdi, VergiNo, IBAN, Sehir)
    SELECT 
        CASE WHEN t.N <= 10 THEN CONCAT(fk.Ad, N' ', fk.Tur)
             ELSE CONCAT(fk.Ad, N' ', s.Soyad, N' Grup ', fk.Tur) END,
        CAST(2000000000 + CAST(t.N AS BIGINT) * 10009 AS NVARCHAR(10)),
        CONCAT('TR', RIGHT(CONCAT('00', (t.N % 89) + 10), 2), '000620000000', RIGHT(CONCAT('0000000000', t.N), 10)),
        fk.Sehir
    FROM #Tally t
    INNER JOIN FirmaKok fk ON fk.ID = ((t.N - 1) % 10) + 1
    INNER JOIN #Soyadlar s ON s.ID = ((t.N * 3) % 50) + 1
    WHERE t.N <= 500
    ORDER BY t.N;

    INSERT INTO fin.HarcamaTalepleri (
        ProjeID, KalemID, TalepEdenID, TedarikciID, TalepTutari, Gerekce, TalepDurumu, TalepTarihi
    )
    SELECT 
        bp.ProjeID,
        bp.KalemID,
        p.YurutucuID,
        CASE WHEN t.N % 15 = 0 THEN NULL ELSE ((t.N - 1) % 500) + 1 END,
        CAST(ROUND(bp.PlanlananTutar * 0.12, 2) AS DECIMAL(18,2)),
        CONCAT(mh.Ad, N' temini için proje satın alma talebi'),
        CASE 
            WHEN t.N <= 4500 THEN N'Faturalandı'
            WHEN t.N % 3 = 0 THEN N'Beklemede'
            WHEN t.N % 3 = 1 THEN N'Onaylandı'
            ELSE N'Reddedildi'
        END,
        DATEADD(DAY, -(t.N % 200), SYSDATETIME())
    FROM #Tally t
    INNER JOIN fin.ProjeButcePlanlari bp ON bp.PlanID = t.N
    INNER JOIN prj.Projeler p ON p.ProjeID = bp.ProjeID
    INNER JOIN #MalzemeHavuzu mh ON mh.ID = ((t.N - 1) % 15) + 1
    WHERE t.N <= 5000
    ORDER BY t.N;

    INSERT INTO fin.FaturaKayitlari (
        TalepID, ProjeID, KalemID, TedarikciID, FaturaNo, FaturaTarihi, KDVOrani, NetTutar, ToplamTutar
    )
    SELECT 
        ht.TalepID,
        ht.ProjeID,
        ht.KalemID,
        COALESCE(ht.TedarikciID, ((ht.TalepID - 1) % 500) + 1),
        CONCAT(N'GIB2026', RIGHT(CONCAT('000000000', ht.TalepID), 9)),
        DATEADD(DAY, -(ht.TalepID % 180), CAST('2026-12-05' AS DATE)),
        20.00,
        CAST(ROUND(ht.TalepTutari / 1.20, 2) AS DECIMAL(18,2)),
        ht.TalepTutari
    FROM fin.HarcamaTalepleri ht
    WHERE ht.TalepID <= 4500
    ORDER BY ht.TalepID;

    INSERT INTO fin.FaturaKalemleri (FaturaID, UrunHizmetAdi, Miktar, BirimFiyat)
    SELECT 
        fk.FaturaID,
        mh.Ad,
        1.00,
        CASE 
            WHEN fk.FaturaID <= 1000 AND kal.Sira = 1 THEN CAST(ROUND(fk.NetTutar * 0.50, 2) AS DECIMAL(18,2))
            WHEN fk.FaturaID <= 1000 AND kal.Sira = 2 THEN CAST(ROUND(fk.NetTutar * 0.30, 2) AS DECIMAL(18,2))
            WHEN fk.FaturaID <= 1000 AND kal.Sira = 3 THEN fk.NetTutar - CAST(ROUND(fk.NetTutar * 0.50, 2) AS DECIMAL(18,2)) - CAST(ROUND(fk.NetTutar * 0.30, 2) AS DECIMAL(18,2))
            WHEN fk.FaturaID > 1000  AND kal.Sira = 1 THEN CAST(ROUND(fk.NetTutar * 0.60, 2) AS DECIMAL(18,2))
            ELSE fk.NetTutar - CAST(ROUND(fk.NetTutar * 0.60, 2) AS DECIMAL(18,2))
        END
    FROM fin.FaturaKayitlari fk
    CROSS JOIN (VALUES (1),(2),(3)) kal(Sira)
    INNER JOIN #MalzemeHavuzu mh ON mh.ID = ((fk.FaturaID + kal.Sira - 1) % 15) + 1
    WHERE (fk.FaturaID <= 1000 AND kal.Sira <= 3)
       OR (fk.FaturaID > 1000 AND kal.Sira <= 2)
    ORDER BY fk.FaturaID, kal.Sira;

    UPDATE bp
    SET HarcananTutar = f.ToplamFatura
    FROM fin.ProjeButcePlanlari bp
    INNER JOIN (
        SELECT ProjeID, KalemID, SUM(ToplamTutar) AS ToplamFatura
        FROM fin.FaturaKayitlari
        GROUP BY ProjeID, KalemID
    ) f ON bp.ProjeID = f.ProjeID AND bp.KalemID = f.KalemID;

    UPDATE bp
    SET BlokeTutar = b.ToplamBloke
    FROM fin.ProjeButcePlanlari bp
    INNER JOIN (
        SELECT ProjeID, KalemID, SUM(TalepTutari) AS ToplamBloke
        FROM fin.HarcamaTalepleri
        WHERE TalepDurumu IN (N'Beklemede', N'Onaylandı')
        GROUP BY ProjeID, KalemID
    ) b ON bp.ProjeID = b.ProjeID AND bp.KalemID = b.KalemID;

    INSERT INTO fin.OdemeEmirleri (FaturaID, DekontNo, OdenenTutar, OdemeTarihi)
    SELECT 
        fk.FaturaID,
        CONCAT(N'DEK-2026-', RIGHT(CONCAT('000000', fk.FaturaID), 6)),
        fk.ToplamTutar,
        DATEADD(DAY, 3, CAST(fk.FaturaTarihi AS DATETIME2(3)))
    FROM fin.FaturaKayitlari fk
    WHERE fk.FaturaID <= 4200
    ORDER BY fk.FaturaID;

    INSERT INTO fin.AvansTalepleri (ProjeID, KalemID, ArastirmaciID, AvansTutari, Durum, TalepTarihi)
    SELECT 
        bp.ProjeID,
        bp.KalemID,
        p.YurutucuID,
        CAST(1500.00 + (t.N % 3500) AS DECIMAL(18,2)),
        N'Mahsup Edildi',
        DATEADD(DAY, -(t.N % 150), SYSDATETIME())
    FROM #Tally t
    INNER JOIN fin.ProjeButcePlanlari bp ON bp.PlanID = ((t.N * 3 - 1) % 6000) + 1
    INNER JOIN prj.Projeler p ON p.ProjeID = bp.ProjeID
    WHERE t.N <= 1500
    ORDER BY t.N;

    INSERT INTO fin.AvansMahsuplasmasi (AvansID, BelgelenenTutar, IadeEdilenTutar, MahsupTarihi)
    SELECT 
        a.AvansID,
        CAST(ROUND(a.AvansTutari * 0.85, 2) AS DECIMAL(18,2)),
        a.AvansTutari - CAST(ROUND(a.AvansTutari * 0.85, 2) AS DECIMAL(18,2)),
        DATEADD(DAY, 15, a.TalepTarihi)
    FROM fin.AvansTalepleri a
    ORDER BY a.AvansID;

    INSERT INTO fin.BursOdemeleri (ProjeEkipID, DonemYil, DonemAy, OdemeTutari, OdemeTarihi)
    SELECT 
        pe.ProjeEkipID,
        2026,
        ay.M,
        18000.00,
        DATEFROMPARTS(2026, ay.M, 15)
    FROM (SELECT TOP (15) ProjeEkipID FROM prj.ProjeEkibi WHERE BursiyerMi = 1 ORDER BY ProjeEkipID) pe
    CROSS JOIN (VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10)) ay(M);

    INSERT INTO fin.BursOdemeleri (ProjeEkipID, DonemYil, DonemAy, OdemeTutari, OdemeTarihi)
    SELECT 
        pe.ProjeEkipID,
        2025,
        CAST(((t.N - 1) / 1000) + 1 AS TINYINT),
        pe.AylikBursTutari,
        DATEFROMPARTS(2025, ((t.N - 1) / 1000) + 1, 15)
    FROM #Tally t
    INNER JOIN (
        SELECT ProjeEkipID, AylikBursTutari, ROW_NUMBER() OVER (ORDER BY ProjeEkipID) AS RN
        FROM prj.ProjeEkibi WHERE BursiyerMi = 1
    ) pe ON pe.RN = ((t.N - 1) % 1000) + 1
    WHERE t.N <= 7850
    ORDER BY t.N;

    -- 4. Şema: inv
    INSERT INTO inv.DemirbasKategorileri (KategoriAdi, AmortismanYili) VALUES
    (N'GPU ve Yüksek Başarımlı İş İstasyonları', 4),
    (N'İnsansız Hava Araçları (İHA) ve Otopilot Sistemleri', 3),
    (N'LIDAR ve Optik Mesafe Sensörleri', 4),
    (N'Termal ve Hiperspektral Kameralar', 5),
    (N'RTK GPS ve Uydu Konumlandırma Donanımları', 5),
    (N'Sunucu ve Ağ Altyapı Ekipmanları', 5),
    (N'3D Yazıcı ve Hızlı Prototipleme Cihazları', 4),
    (N'Osiloskop ve Elektronik Test Cihazları', 6),
    (N'Gömülü Yapay Zeka Geliştirme Kitleri (Jetson/FPGA)', 3),
    (N'Endüstriyel Robotik Kol ve Aktüatörler', 5),
    (N'Spektrofotometre ve Analitik Ölçüm Cihazları', 7),
    (N'IoT ve Kablosuz Haberleşme Ağ Geçitleri', 4),
    (N'Batarya Test ve Güç Kaynağı Üniteleri', 5),
    (N'Biyomedikal Sinyal Toplama Cihazları', 5),
    (N'Sanal ve Artırılmış Gerçeklik (VR/AR) Başlıkları', 3),
    (N'Akustik ve Titreşim Analiz Sensörleri', 4),
    (N'Mikroskop ve Görüntüleme Sistemleri', 7),
    (N'İklimlendirme ve Çevresel Test Kabinleri', 8),
    (N'Hassas Terazi ve Laboratuvar Ekipmanları', 6),
    (N'CNC Mini Freze ve Mekanik İşleme Tezgahları', 8),
    (N'Güvenlik Duvarı ve Siber Güvenlik Donanımları', 4),
    (N'Veri Depolama (NAS/SAN) Üniteleri', 5),
    (N'Güneş Simülatörü ve Fotovoltaik Test Setleri', 6),
    (N'Otonom Kara Aracı Şasi ve Motor Kitleri', 4),
    (N'Akademik Yazılım ve Simülasyon Lisansları', 3);

    INSERT INTO inv.Demirbaslar (KategoriID, FaturaKalemID, LabID, DemirbasAdi, SeriNo, AlimBedeli, AlimTarihi)
    SELECT 
        ((t.N - 1) % 25) + 1,
        fk.FaturaKalemID,
        ((t.N - 1) % 100) + 1,
        fk.UrunHizmetAdi,
        CONCAT(N'KYU-DMR-2026-', RIGHT(CONCAT('00000', t.N), 5)),
        fk.SatirToplami,
        DATEADD(DAY, -(t.N % 180), CAST('2026-12-01' AS DATE))
    FROM #Tally t
    INNER JOIN fin.FaturaKalemleri fk ON fk.FaturaKalemID = t.N
    WHERE t.N <= 2500
    ORDER BY t.N;

    INSERT INTO inv.DemirbasZimmetleri (DemirbasID, ArastirmaciID, ZimmetTarihi, IadeTarihi, Durum)
    SELECT 
        ((t.N - 1) % 2500) + 1,
        ((t.N * 5) % 1200) + 1,
        DATEADD(DAY, -(t.N % 150), CAST('2026-12-01' AS DATE)),
        CASE WHEN t.N > 2500 THEN DATEADD(DAY, -(t.N % 30), CAST('2026-12-01' AS DATE)) ELSE NULL END,
        CASE WHEN t.N > 2500 THEN N'İade Edildi' ELSE N'Zimmetli' END
    FROM #Tally t
    WHERE t.N <= 3000
    ORDER BY t.N;

    -- 5. Şema: app_sys
    INSERT INTO app_sys.SistemParametreleri (ParametreKodu, ParametreDegeri, Aciklama) VALUES
    (N'YILLIK_BURS_TAVANI', N'180000.00', N'Proje bursiyerlerine ödenebilecek maksimum yıllık toplam burs tutarı (TL)'),
    (N'VARSAYILAN_KDV', N'20.00', N'Satın alma ve fatura işlemlerinde geçerli standart KDV oranı (%)'),
    (N'KALEM_AKTARIM_ORANI_MAKS', N'25.00', N'Tek seferde kaynak kalemden aktarılabilecek azami bütçe oranı (%)'),
    (N'DOGRUDAN_TEMIN_LIMITI', N'240000.00', N'22/d doğrudan temin usulü üst parasal sınırı (TL)'),
    (N'AVANS_KAPATMA_SURESI_GUN', N'30', N'Mutemet avanslarının mahsup edilmesi gereken azami gün sayısı'),
    (N'HAKEM_DEGERLENDIRME_GUN', N'21', N'Atanan hakemin proje değerlendirme raporunu tamamlama süresi'),
    (N'PROJE_EK_SURE_MAKS_AY', N'12', N'Yürürlükteki projelere verilebilecek maksimum ek süre (Ay)'),
    (N'ETIK_KURUL_ZORUNLU_KONTROL', N'1', N'Klinik ve anket içeren projelerde etik kurul onayı zorunluluğu'),
    (N'KURUM_ADI', N'Kayseri Üniversitesi Bilimsel Araştırma Projeleri Koordinatörlüğü', N'Resmi yazışma ve rapor üst bilgisi'),
    (N'KURUM_VERGI_NO', N'5410689241', N'Kayseri Üniversitesi resmi vergi kimlik numarası'),
    (N'MALI_YIL', N'2026', N'Aktif bütçe ve muhasebe mali yılı'),
    (N'E_FATURA_ENTEGRASYON_AKTIF', N'1', N'GİB e-Fatura doğrulama servisi durumu'),
    (N'OTOMATIK_YEDEK_SAATI', N'02:00', N'Günlük tam veritabanı yedekleme zamanı'),
    (N'OTURUM_ZAMAN_ASIMI_DK', N'45', N'Web portalı kullanıcı oturumu zaman aşımı süresi (Dakika)'),
    (N'SISTEM_VERSIYONU', N'v4.2.0-PROD', N'APBY_DB uygulama ve veritabanı sürüm numarası');

    INSERT INTO app_sys.ButceAuditLog (PlanID, ProjeID, IslemTuru, EskiHarcanan, YeniHarcanan, Kullanici, IslemTarihi)
    SELECT 
        bp.PlanID,
        bp.ProjeID,
        N'ILK_PLAN_YUKLEME',
        0.00,
        bp.HarcananTutar,
        CONCAT(N'uzman', (bp.PlanID % 12) + 1, N'@kayseri.edu.tr'),
        DATEADD(MINUTE, -(((bp.PlanID % 3) * 2000) + bp.ProjeID) * 5, SYSDATETIME())
    FROM fin.ProjeButcePlanlari bp
    ORDER BY bp.PlanID;

    INSERT INTO app_sys.HataLoglari (ProsedurAdi, HataNumarasi, HataMesaji, HataSatiri, OlusmaTarihi)
    SELECT 
        CASE t.N % 3 WHEN 0 THEN N'fin.usp_ButceKalemTransferi' WHEN 1 THEN N'fin.usp_HarcamaOnaylaVeOde' ELSE N'fin.usp_AylikBursTahakkukOlustur' END,
        50001 + (t.N % 12),
        N'İş kuralı doğrulama uyarısı veya bakiye yetersizliği.',
        45 + (t.N % 30),
        DATEADD(HOUR, -t.N * 2, SYSDATETIME())
    FROM #Tally t WHERE t.N <= 500 ORDER BY t.N;

    INSERT INTO app_sys.JobCalismaLoglari (JobAdi, Durum, Mesaj, CalismaTarihi)
    SELECT 
        CASE WHEN t.N % 2 = 0 THEN N'APBY_Gece_Tam_Yedek' ELSE N'APBY_Gunluk_Proje_Durum_Bakimi' END,
        CASE WHEN t.N % 25 = 0 THEN N'Uyarı' ELSE N'Başarılı' END,
        CASE WHEN t.N % 2 = 0 THEN N'Tam yedek başarıyla alındı.' ELSE N'Süresi dolan projeler tarandı.' END,
        DATEADD(DAY, -t.N, SYSDATETIME())
    FROM #Tally t WHERE t.N <= 500 ORDER BY t.N;

    COMMIT TRANSACTION;

    -- 6. Yükleme Süresi ve Tutarlılık Kontrolü
    SELECT DATEDIFF(MILLISECOND, @BaslangicZamani, SYSDATETIME()) AS [YuklemeSuresi_Milisaniye];

    SELECT 
        s.name AS [SemaAdi],
        COUNT(DISTINCT t.object_id) AS [TabloSayisi],
        SUM(p.rows) AS [KayitSayisi]
    FROM sys.tables t
    INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
    INNER JOIN sys.partitions p ON t.object_id = p.object_id AND p.index_id IN (0, 1)
    GROUP BY ROLLUP(s.name);

    SELECT 
        (SELECT COUNT(*) FROM (SELECT Baslik FROM prj.Projeler GROUP BY Baslik HAVING COUNT(*) > 1) x) AS [TekrarlayanProjeBasligi],
        (SELECT COUNT(*) FROM fin.FaturaKayitlari f WHERE NOT EXISTS (
            SELECT 1 FROM fin.ProjeButcePlanlari p WHERE p.ProjeID = f.ProjeID AND p.KalemID = f.KalemID
        )) AS [PlansizFaturaSayisi],
        (SELECT COUNT(*) FROM fin.HarcamaTalepleri t WHERE t.TalepDurumu = N'Beklemede' AND EXISTS (
            SELECT 1 FROM fin.FaturaKayitlari f WHERE f.TalepID = t.TalepID
        )) AS [BeklemedeKalanFaturaliTalep],
        (SELECT COUNT(*) FROM fin.FaturaKayitlari fk WHERE fk.NetTutar <> (
            SELECT SUM(SatirToplami) FROM fin.FaturaKalemleri fkal WHERE fkal.FaturaID = fk.FaturaID
        )) AS [FaturaKalemTutarsizligi];

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO