/* ============================================================================
   DOSYA ADI : 01_Schema_ve_Tablolar.sql
   VERİTABANI: APBY_DB
   ============================================================================ */

USE master;
GO

IF DB_ID(N'APBY_DB') IS NOT NULL
BEGIN
    ALTER DATABASE [APBY_DB] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [APBY_DB];
END
GO

CREATE DATABASE [APBY_DB];
GO

USE [APBY_DB];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- 1. Şemalar
CREATE SCHEMA [org];
GO
CREATE SCHEMA [prj];
GO
CREATE SCHEMA [fin];
GO
CREATE SCHEMA [inv];
GO
CREATE SCHEMA [app_sys];
GO

-- 2. Şema: org (Kurumsal ve Akademik Yapı)

-- 2.1. org.Fakulteler
CREATE TABLE org.Fakulteler (
    FakulteID   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Fakulteler PRIMARY KEY,
    FakulteAdi  NVARCHAR(150)     NOT NULL CONSTRAINT UQ_Fakulteler_Ad UNIQUE,
    FakulteKodu NVARCHAR(20)      NOT NULL CONSTRAINT UQ_Fakulteler_Kod UNIQUE
);
GO

-- 2.2. org.Bolumler
CREATE TABLE org.Bolumler (
    BolumID   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Bolumler PRIMARY KEY,
    FakulteID INT               NOT NULL CONSTRAINT FK_Bolumler_Fakulte FOREIGN KEY REFERENCES org.Fakulteler(FakulteID),
    BolumAdi  NVARCHAR(150)     NOT NULL,
    CONSTRAINT UQ_Bolumler_Fakulte_Ad UNIQUE (FakulteID, BolumAdi)
);
GO

-- 2.3. org.Unvanlar
CREATE TABLE org.Unvanlar (
    UnvanID   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Unvanlar PRIMARY KEY,
    UnvanAdi  NVARCHAR(80)      NOT NULL CONSTRAINT UQ_Unvanlar_Ad UNIQUE,
    UnvanKisa NVARCHAR(30)      NOT NULL
);
GO

-- 2.4. org.Arastirmacilar
CREATE TABLE org.Arastirmacilar (
    ArastirmaciID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Arastirmacilar PRIMARY KEY,
    BolumID       INT               NOT NULL CONSTRAINT FK_Arastirmacilar_Bolum FOREIGN KEY REFERENCES org.Bolumler(BolumID),
    UnvanID       INT               NOT NULL CONSTRAINT FK_Arastirmacilar_Unvan FOREIGN KEY REFERENCES org.Unvanlar(UnvanID),
    Ad            NVARCHAR(60)      NOT NULL,
    Soyad         NVARCHAR(60)      NOT NULL,
    ORCID         VARCHAR(19)       NOT NULL CONSTRAINT UQ_Arastirmacilar_ORCID UNIQUE
                                             CONSTRAINT CK_Arastirmacilar_ORCID CHECK (ORCID LIKE '[0-9][0-9][0-9][0-9]-[0-9][0-9][0-9][0-9]-[0-9][0-9][0-9][0-9]-[0-9][0-9][0-9][0-9X]'),
    SicilNo       NVARCHAR(20)      NOT NULL CONSTRAINT UQ_Arastirmacilar_Sicil UNIQUE,
    Email         NVARCHAR(120)     NOT NULL CONSTRAINT UQ_Arastirmacilar_Email UNIQUE
                                             CONSTRAINT CK_Arastirmacilar_Email CHECK (Email LIKE '%_@__%.__%'),
    AktifMi       BIT               NOT NULL CONSTRAINT DF_Arastirmacilar_Aktif DEFAULT (1)
);
GO

-- 2.5. org.DisKurumlar
CREATE TABLE org.DisKurumlar (
    KurumID   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DisKurumlar PRIMARY KEY,
    KurumAdi  NVARCHAR(180)     NOT NULL CONSTRAINT UQ_DisKurumlar_Ad UNIQUE,
    KurumTuru NVARCHAR(40)      NOT NULL CONSTRAINT CK_DisKurumlar_Tur CHECK (KurumTuru IN (N'Kamu', N'BAP', N'Özel Sektör', N'Uluslararası', N'STK')),
    VergiNo   NVARCHAR(11)      NOT NULL CONSTRAINT UQ_DisKurumlar_VergiNo UNIQUE
                                         CONSTRAINT CK_DisKurumlar_VergiNo CHECK (LEN(VergiNo) IN (10, 11) AND VergiNo NOT LIKE N'%[^0-9]%')
);
GO

-- 2.6. org.Laboratuvarlar
CREATE TABLE org.Laboratuvarlar (
    LabID     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Laboratuvarlar PRIMARY KEY,
    BolumID   INT               NOT NULL CONSTRAINT FK_Laboratuvarlar_Bolum FOREIGN KEY REFERENCES org.Bolumler(BolumID),
    SorumluID INT               NOT NULL CONSTRAINT FK_Laboratuvarlar_Sorumlu FOREIGN KEY REFERENCES org.Arastirmacilar(ArastirmaciID),
    LabAdi    NVARCHAR(150)     NOT NULL,
    BinaKat   NVARCHAR(60)      NOT NULL
);
GO

-- 3. Şema: prj (Proje Yaşam Döngüsü ve Akademik Süreçler)

-- 3.1. prj.ProjeTurleri
CREATE TABLE prj.ProjeTurleri (
    ProjeTurID     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ProjeTurleri PRIMARY KEY,
    TurAdi         NVARCHAR(150)     NOT NULL CONSTRAINT UQ_ProjeTurleri_Ad UNIQUE,
    MaxSureAy      INT               NOT NULL CONSTRAINT CK_ProjeTurleri_Sure CHECK (MaxSureAy BETWEEN 1 AND 120),
    UstButceLimiti DECIMAL(18,2)     NOT NULL CONSTRAINT CK_ProjeTurleri_Limit CHECK (UstButceLimiti > 0)
);
GO

-- 3.2. prj.ProjeDurumlari
CREATE TABLE prj.ProjeDurumlari (
    DurumID  INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ProjeDurumlari PRIMARY KEY,
    DurumAdi NVARCHAR(40)      NOT NULL CONSTRAINT UQ_ProjeDurumlari_Ad UNIQUE
);
GO

-- 3.3. prj.Projeler
CREATE TABLE prj.Projeler (
    ProjeID         INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Projeler PRIMARY KEY,
    ProjeKodu       NVARCHAR(30)      NOT NULL CONSTRAINT UQ_Projeler_Kod UNIQUE,
    Baslik          NVARCHAR(350)     NOT NULL,
    YurutucuID      INT               NOT NULL CONSTRAINT FK_Projeler_Yurutucu FOREIGN KEY REFERENCES org.Arastirmacilar(ArastirmaciID),
    KurumID         INT               NOT NULL CONSTRAINT FK_Projeler_Kurum FOREIGN KEY REFERENCES org.DisKurumlar(KurumID),
    ProjeTurID      INT               NOT NULL CONSTRAINT FK_Projeler_Tur FOREIGN KEY REFERENCES prj.ProjeTurleri(ProjeTurID),
    DurumID         INT               NOT NULL CONSTRAINT FK_Projeler_Durum FOREIGN KEY REFERENCES prj.ProjeDurumlari(DurumID),
    BaslangicTarihi DATE              NOT NULL,
    BitisTarihi     DATE              NOT NULL,
    ToplamButce     DECIMAL(18,2)     NOT NULL CONSTRAINT CK_Projeler_Butce CHECK (ToplamButce > 0),
    CONSTRAINT CK_Projeler_Tarih CHECK (BitisTarihi >= BaslangicTarihi)
);
GO

-- 3.4. prj.ProjeEkibi
CREATE TABLE prj.ProjeEkibi (
    ProjeEkipID     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ProjeEkibi PRIMARY KEY,
    ProjeID         INT               NOT NULL CONSTRAINT FK_ProjeEkibi_Proje FOREIGN KEY REFERENCES prj.Projeler(ProjeID),
    ArastirmaciID   INT               NOT NULL CONSTRAINT FK_ProjeEkibi_Arastirmaci FOREIGN KEY REFERENCES org.Arastirmacilar(ArastirmaciID),
    ProjeRolu       NVARCHAR(40)      NOT NULL CONSTRAINT CK_ProjeEkibi_Rol CHECK (ProjeRolu IN (N'Yürütücü', N'Araştırmacı', N'Danışman', N'Bursiyer')),
    BursiyerMi      BIT               NOT NULL CONSTRAINT DF_ProjeEkibi_Bursiyer DEFAULT (0),
    AylikBursTutari DECIMAL(18,2)     NOT NULL CONSTRAINT DF_ProjeEkibi_BursTutar DEFAULT (0.00),
    KatilimTarihi   DATE              NOT NULL,
    CONSTRAINT UQ_ProjeEkibi_Proje_Arastirmaci UNIQUE (ProjeID, ArastirmaciID),
    CONSTRAINT CK_ProjeEkibi_BursKurali CHECK (
        (BursiyerMi = 0 AND AylikBursTutari = 0.00) OR
        (BursiyerMi = 1 AND AylikBursTutari > 0.00)
    )
);
GO

-- 3.5. prj.HakemDegerlendirmeleri
CREATE TABLE prj.HakemDegerlendirmeleri (
    DegerlendirmeID     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_HakemDegerlendirmeleri PRIMARY KEY,
    ProjeID             INT               NOT NULL CONSTRAINT FK_Hakem_Proje FOREIGN KEY REFERENCES prj.Projeler(ProjeID),
    HakemID             INT               NOT NULL CONSTRAINT FK_Hakem_Arastirmaci FOREIGN KEY REFERENCES org.Arastirmacilar(ArastirmaciID),
    Puan                DECIMAL(5,2)      NOT NULL CONSTRAINT CK_Hakem_Puan CHECK (Puan BETWEEN 0.00 AND 100.00),
    Karar               NVARCHAR(30)      NOT NULL CONSTRAINT CK_Hakem_Karar CHECK (Karar IN (N'Kabul', N'Revizyon', N'Ret')),
    DegerlendirmeTarihi DATETIME2(3)      NOT NULL CONSTRAINT DF_Hakem_Tarih DEFAULT (SYSDATETIME()),
    CONSTRAINT UQ_Hakem_Proje_Hakem UNIQUE (ProjeID, HakemID)
);
GO

-- 3.6. prj.IsPaketleri
CREATE TABLE prj.IsPaketleri (
    IsPaketiID      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_IsPaketleri PRIMARY KEY,
    ProjeID         INT               NOT NULL CONSTRAINT FK_IsPaketleri_Proje FOREIGN KEY REFERENCES prj.Projeler(ProjeID),
    PaketNo         INT               NOT NULL CONSTRAINT CK_IsPaketleri_No CHECK (PaketNo > 0),
    PaketAdi        NVARCHAR(180)     NOT NULL,
    BaslangicTarihi DATE              NOT NULL,
    BitisTarihi     DATE              NOT NULL,
    CONSTRAINT UQ_IsPaketleri_Proje_No UNIQUE (ProjeID, PaketNo),
    CONSTRAINT CK_IsPaketleri_Tarih CHECK (BitisTarihi >= BaslangicTarihi)
);
GO

-- 3.7. prj.ProjeGorevleri
CREATE TABLE prj.ProjeGorevleri (
    GorevID         INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ProjeGorevleri PRIMARY KEY,
    IsPaketiID      INT               NOT NULL CONSTRAINT FK_ProjeGorevleri_IsPaketi FOREIGN KEY REFERENCES prj.IsPaketleri(IsPaketiID),
    SorumluID       INT               NOT NULL CONSTRAINT FK_ProjeGorevleri_Sorumlu FOREIGN KEY REFERENCES org.Arastirmacilar(ArastirmaciID),
    GorevAdi        NVARCHAR(220)     NOT NULL,
    Oncelik         TINYINT           NOT NULL CONSTRAINT CK_ProjeGorevleri_Oncelik CHECK (Oncelik BETWEEN 1 AND 4),
    TamamlanmaOrani INT               NOT NULL CONSTRAINT DF_ProjeGorevleri_Oran DEFAULT (0)
                                               CONSTRAINT CK_ProjeGorevleri_Oran CHECK (TamamlanmaOrani BETWEEN 0 AND 100),
    SonTarih        DATE              NOT NULL
);
GO

-- 3.8. prj.ProjeRaporlari
CREATE TABLE prj.ProjeRaporlari (
    RaporID       INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ProjeRaporlari PRIMARY KEY,
    ProjeID       INT               NOT NULL CONSTRAINT FK_ProjeRaporlari_Proje FOREIGN KEY REFERENCES prj.Projeler(ProjeID),
    RaporTuru     NVARCHAR(40)      NOT NULL CONSTRAINT CK_ProjeRaporlari_Tur CHECK (RaporTuru IN (N'Gelişme Raporu', N'Mali Rapor', N'Sonuç Raporu')),
    DonemNo       INT               NOT NULL CONSTRAINT CK_ProjeRaporlari_Donem CHECK (DonemNo > 0),
    TeslimTarihi  DATE              NOT NULL,
    OnayDurumu    NVARCHAR(30)      NOT NULL CONSTRAINT CK_ProjeRaporlari_Durum CHECK (OnayDurumu IN (N'İncelemede', N'Onaylandı', N'Revizyon İstendi')),
    CONSTRAINT UQ_ProjeRaporlari_Proje_Tur_Donem UNIQUE (ProjeID, RaporTuru, DonemNo)
);
GO

-- 3.9. prj.ProjeCiktilari
CREATE TABLE prj.ProjeCiktilari (
    CiktiID     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ProjeCiktilari PRIMARY KEY,
    ProjeID     INT               NOT NULL CONSTRAINT FK_ProjeCiktilari_Proje FOREIGN KEY REFERENCES prj.Projeler(ProjeID),
    CiktiTuru   NVARCHAR(40)      NOT NULL CONSTRAINT CK_ProjeCiktilari_Tur CHECK (CiktiTuru IN (N'Makale', N'Bildiri', N'Patent', N'Kitap Bölümü', N'Yazılım', N'Prototip')),
    Baslik      NVARCHAR(300)     NOT NULL,
    DOI         NVARCHAR(100)     NULL,
    IndeksTuru  NVARCHAR(40)      NOT NULL CONSTRAINT CK_ProjeCiktilari_Indeks CHECK (IndeksTuru IN (N'SCI-Expanded', N'ESCI', N'Scopus', N'TR Dizin', N'Diğer')),
    YayinTarihi DATE              NOT NULL
);
GO

-- 3.10. prj.EtikKurulOnaylari
CREATE TABLE prj.EtikKurulOnaylari (
    OnayID                INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_EtikKurulOnaylari PRIMARY KEY,
    ProjeID               INT               NOT NULL CONSTRAINT FK_EtikKurul_Proje FOREIGN KEY REFERENCES prj.Projeler(ProjeID),
    KararNo               NVARCHAR(40)      NOT NULL CONSTRAINT UQ_EtikKurul_KararNo UNIQUE,
    OnayTarihi            DATE              NOT NULL,
    GecerlilikBitisTarihi DATE              NOT NULL,
    CONSTRAINT CK_EtikKurul_Tarih CHECK (GecerlilikBitisTarihi >= OnayTarihi)
);
GO

-- 4. Şema: fin (Bütçe, Satın Alma ve Muhasebe Yönetimi)

-- 4.1. fin.ButceKalemleri
CREATE TABLE fin.ButceKalemleri (
    KalemID   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ButceKalemleri PRIMARY KEY,
    KalemKodu NVARCHAR(20)      NOT NULL CONSTRAINT UQ_ButceKalemleri_Kod UNIQUE,
    KalemAdi  NVARCHAR(150)     NOT NULL
);
GO

-- 4.2. fin.ProjeButcePlanlari
CREATE TABLE fin.ProjeButcePlanlari (
    PlanID         INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ProjeButcePlanlari PRIMARY KEY,
    ProjeID        INT               NOT NULL CONSTRAINT FK_ProjeButcePlanlari_Proje FOREIGN KEY REFERENCES prj.Projeler(ProjeID),
    KalemID        INT               NOT NULL CONSTRAINT FK_ProjeButcePlanlari_Kalem FOREIGN KEY REFERENCES fin.ButceKalemleri(KalemID),
    PlanlananTutar DECIMAL(18,2)     NOT NULL CONSTRAINT CK_ProjeButcePlanlari_Plan CHECK (PlanlananTutar >= 0),
    HarcananTutar  DECIMAL(18,2)     NOT NULL CONSTRAINT DF_ProjeButcePlanlari_Harcanan DEFAULT (0.00)
                                              CONSTRAINT CK_ProjeButcePlanlari_Harcanan CHECK (HarcananTutar >= 0),
    BlokeTutar     DECIMAL(18,2)     NOT NULL CONSTRAINT DF_ProjeButcePlanlari_Bloke DEFAULT (0.00)
                                              CONSTRAINT CK_ProjeButcePlanlari_Bloke CHECK (BlokeTutar >= 0),
    KalanTutar     AS (PlanlananTutar - HarcananTutar - BlokeTutar) PERSISTED,
    CONSTRAINT UQ_ProjeButcePlanlari_Proje_Kalem UNIQUE (ProjeID, KalemID),
    CONSTRAINT CK_ProjeButcePlanlari_Kalan CHECK (PlanlananTutar - HarcananTutar - BlokeTutar >= 0)
);
GO

-- 4.3. fin.ButceAktarimlari
CREATE TABLE fin.ButceAktarimlari (
    AktarimID      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ButceAktarimlari PRIMARY KEY,
    ProjeID        INT               NOT NULL CONSTRAINT FK_ButceAktarimlari_Proje FOREIGN KEY REFERENCES prj.Projeler(ProjeID),
    KaynakKalemID  INT               NOT NULL CONSTRAINT FK_ButceAktarimlari_Kaynak FOREIGN KEY REFERENCES fin.ButceKalemleri(KalemID),
    HedefKalemID   INT               NOT NULL CONSTRAINT FK_ButceAktarimlari_Hedef FOREIGN KEY REFERENCES fin.ButceKalemleri(KalemID),
    AktarilanTutar DECIMAL(18,2)     NOT NULL CONSTRAINT CK_ButceAktarimlari_Tutar CHECK (AktarilanTutar > 0),
    Aciklama       NVARCHAR(300)     NOT NULL,
    AktarimTarihi  DATETIME2(3)      NOT NULL CONSTRAINT DF_ButceAktarimlari_Tarih DEFAULT (SYSDATETIME()),
    CONSTRAINT CK_ButceAktarimlari_FarkliKalem CHECK (KaynakKalemID <> HedefKalemID)
);
GO

-- 4.4. fin.Tedarikciler
CREATE TABLE fin.Tedarikciler (
    TedarikciID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Tedarikciler PRIMARY KEY,
    FirmaAdi    NVARCHAR(180)     NOT NULL,
    VergiNo     NVARCHAR(11)      NOT NULL CONSTRAINT UQ_Tedarikciler_VergiNo UNIQUE
                                           CONSTRAINT CK_Tedarikciler_VergiNo CHECK (LEN(VergiNo) IN (10, 11) AND VergiNo NOT LIKE N'%[^0-9]%'),
    IBAN        CHAR(26)          NOT NULL CONSTRAINT UQ_Tedarikciler_IBAN UNIQUE
                                           CONSTRAINT CK_Tedarikciler_IBAN CHECK (LEN(IBAN) = 26 AND IBAN LIKE 'TR[0-9][0-9]%'),
    Sehir       NVARCHAR(60)      NOT NULL
);
GO

-- 4.5. fin.HarcamaTalepleri
CREATE TABLE fin.HarcamaTalepleri (
    TalepID     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_HarcamaTalepleri PRIMARY KEY,
    ProjeID     INT               NOT NULL,
    KalemID     INT               NOT NULL,
    TalepEdenID INT               NOT NULL CONSTRAINT FK_HarcamaTalepleri_TalepEden FOREIGN KEY REFERENCES org.Arastirmacilar(ArastirmaciID),
    TedarikciID INT               NULL     CONSTRAINT FK_HarcamaTalepleri_Tedarikci FOREIGN KEY REFERENCES fin.Tedarikciler(TedarikciID),
    TalepTutari DECIMAL(18,2)     NOT NULL CONSTRAINT CK_HarcamaTalepleri_Tutar CHECK (TalepTutari > 0),
    Gerekce     NVARCHAR(350)     NOT NULL,
    TalepDurumu NVARCHAR(30)      NOT NULL CONSTRAINT DF_HarcamaTalepleri_Durum DEFAULT (N'Beklemede')
                                           CONSTRAINT CK_HarcamaTalepleri_Durum CHECK (TalepDurumu IN (N'Beklemede', N'Onaylandı', N'Reddedildi', N'Faturalandı', N'İptal')),
    TalepTarihi DATETIME2(3)      NOT NULL CONSTRAINT DF_HarcamaTalepleri_Tarih DEFAULT (SYSDATETIME()),
    CONSTRAINT FK_HarcamaTalepleri_ProjeButcePlan FOREIGN KEY (ProjeID, KalemID) REFERENCES fin.ProjeButcePlanlari(ProjeID, KalemID)
);
GO

-- 4.6. fin.FaturaKayitlari
CREATE TABLE fin.FaturaKayitlari (
    FaturaID     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_FaturaKayitlari PRIMARY KEY,
    TalepID      INT               NOT NULL CONSTRAINT FK_FaturaKayitlari_Talep FOREIGN KEY REFERENCES fin.HarcamaTalepleri(TalepID),
    ProjeID      INT               NOT NULL,
    KalemID      INT               NOT NULL,
    TedarikciID  INT               NOT NULL CONSTRAINT FK_FaturaKayitlari_Tedarikci FOREIGN KEY REFERENCES fin.Tedarikciler(TedarikciID),
    FaturaNo     NVARCHAR(50)      NOT NULL,
    FaturaTarihi DATE              NOT NULL,
    KDVOrani     DECIMAL(5,2)      NOT NULL CONSTRAINT CK_FaturaKayitlari_KDV CHECK (KDVOrani BETWEEN 0.00 AND 100.00),
    NetTutar     DECIMAL(18,2)     NOT NULL CONSTRAINT CK_FaturaKayitlari_Net CHECK (NetTutar > 0),
    ToplamTutar  DECIMAL(18,2)     NOT NULL,
    CONSTRAINT UQ_FaturaKayitlari_Tedarikci_FaturaNo UNIQUE (TedarikciID, FaturaNo),
    CONSTRAINT CK_FaturaKayitlari_Toplam CHECK (ToplamTutar >= NetTutar),
    CONSTRAINT FK_FaturaKayitlari_ProjeButcePlan FOREIGN KEY (ProjeID, KalemID) REFERENCES fin.ProjeButcePlanlari(ProjeID, KalemID)
);
GO

-- 4.7. fin.FaturaKalemleri
CREATE TABLE fin.FaturaKalemleri (
    FaturaKalemID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_FaturaKalemleri PRIMARY KEY,
    FaturaID      INT               NOT NULL CONSTRAINT FK_FaturaKalemleri_Fatura FOREIGN KEY REFERENCES fin.FaturaKayitlari(FaturaID),
    UrunHizmetAdi NVARCHAR(200)     NOT NULL,
    Miktar        DECIMAL(18,2)     NOT NULL CONSTRAINT CK_FaturaKalemleri_Miktar CHECK (Miktar > 0),
    BirimFiyat    DECIMAL(18,2)     NOT NULL CONSTRAINT CK_FaturaKalemleri_Fiyat CHECK (BirimFiyat >= 0),
    SatirToplami  AS (CAST(Miktar * BirimFiyat AS DECIMAL(18,2))) PERSISTED
);
GO

-- 4.8. fin.OdemeEmirleri
CREATE TABLE fin.OdemeEmirleri (
    OdemeID     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OdemeEmirleri PRIMARY KEY,
    FaturaID    INT               NOT NULL CONSTRAINT FK_OdemeEmirleri_Fatura FOREIGN KEY REFERENCES fin.FaturaKayitlari(FaturaID),
    DekontNo    NVARCHAR(50)      NOT NULL CONSTRAINT UQ_OdemeEmirleri_Dekont UNIQUE,
    OdenenTutar DECIMAL(18,2)     NOT NULL CONSTRAINT CK_OdemeEmirleri_Tutar CHECK (OdenenTutar > 0),
    OdemeTarihi DATETIME2(3)      NOT NULL CONSTRAINT DF_OdemeEmirleri_Tarih DEFAULT (SYSDATETIME())
);
GO

-- 4.9. fin.AvansTalepleri
CREATE TABLE fin.AvansTalepleri (
    AvansID       INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_AvansTalepleri PRIMARY KEY,
    ProjeID       INT               NOT NULL,
    KalemID       INT               NOT NULL,
    ArastirmaciID INT               NOT NULL CONSTRAINT FK_AvansTalepleri_Arastirmaci FOREIGN KEY REFERENCES org.Arastirmacilar(ArastirmaciID),
    AvansTutari   DECIMAL(18,2)     NOT NULL CONSTRAINT CK_AvansTalepleri_Tutar CHECK (AvansTutari > 0),
    Durum         NVARCHAR(30)      NOT NULL CONSTRAINT CK_AvansTalepleri_Durum CHECK (Durum IN (N'Beklemede', N'Ödendi', N'Mahsup Edildi', N'İptal')),
    TalepTarihi   DATETIME2(3)      NOT NULL CONSTRAINT DF_AvansTalepleri_Tarih DEFAULT (SYSDATETIME()),
    CONSTRAINT FK_AvansTalepleri_ProjeButcePlan FOREIGN KEY (ProjeID, KalemID) REFERENCES fin.ProjeButcePlanlari(ProjeID, KalemID)
);
GO

-- 4.10. fin.AvansMahsuplasmasi
CREATE TABLE fin.AvansMahsuplasmasi (
    MahsupID        INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_AvansMahsuplasmasi PRIMARY KEY,
    AvansID         INT               NOT NULL CONSTRAINT UQ_AvansMahsuplasmasi_Avans UNIQUE
                                               CONSTRAINT FK_AvansMahsuplasmasi_Avans FOREIGN KEY REFERENCES fin.AvansTalepleri(AvansID),
    BelgelenenTutar DECIMAL(18,2)     NOT NULL CONSTRAINT CK_AvansMahsuplasmasi_Belge CHECK (BelgelenenTutar >= 0),
    IadeEdilenTutar DECIMAL(18,2)     NOT NULL CONSTRAINT CK_AvansMahsuplasmasi_Iade CHECK (IadeEdilenTutar >= 0),
    MahsupTarihi    DATETIME2(3)      NOT NULL CONSTRAINT DF_AvansMahsuplasmasi_Tarih DEFAULT (SYSDATETIME()),
    CONSTRAINT CK_AvansMahsuplasmasi_Toplam CHECK (BelgelenenTutar + IadeEdilenTutar > 0)
);
GO

-- 4.11. fin.BursOdemeleri
CREATE TABLE fin.BursOdemeleri (
    BursOdemeID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_BursOdemeleri PRIMARY KEY,
    ProjeEkipID INT               NOT NULL CONSTRAINT FK_BursOdemeleri_Ekip FOREIGN KEY REFERENCES prj.ProjeEkibi(ProjeEkipID),
    DonemYil    INT               NOT NULL CONSTRAINT CK_BursOdemeleri_Yil CHECK (DonemYil BETWEEN 2020 AND 2100),
    DonemAy     TINYINT           NOT NULL CONSTRAINT CK_BursOdemeleri_Ay CHECK (DonemAy BETWEEN 1 AND 12),
    OdemeTutari DECIMAL(18,2)     NOT NULL CONSTRAINT CK_BursOdemeleri_Tutar CHECK (OdemeTutari > 0),
    OdemeTarihi DATETIME2(3)      NOT NULL CONSTRAINT DF_BursOdemeleri_Tarih DEFAULT (SYSDATETIME()),
    CONSTRAINT UQ_BursOdemeleri_Ekip_Donem UNIQUE (ProjeEkipID, DonemYil, DonemAy)
);
GO

-- 5. Şema: inv (Demirbaş ve Envanter Takibi)

-- 5.1. inv.DemirbasKategorileri
CREATE TABLE inv.DemirbasKategorileri (
    KategoriID     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DemirbasKategorileri PRIMARY KEY,
    KategoriAdi    NVARCHAR(120)     NOT NULL CONSTRAINT UQ_DemirbasKategorileri_Ad UNIQUE,
    AmortismanYili INT               NOT NULL CONSTRAINT CK_DemirbasKategorileri_Yil CHECK (AmortismanYili BETWEEN 1 AND 50)
);
GO

-- 5.2. inv.Demirbaslar
CREATE TABLE inv.Demirbaslar (
    DemirbasID    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Demirbaslar PRIMARY KEY,
    KategoriID    INT               NOT NULL CONSTRAINT FK_Demirbaslar_Kategori FOREIGN KEY REFERENCES inv.DemirbasKategorileri(KategoriID),
    FaturaKalemID INT               NOT NULL CONSTRAINT FK_Demirbaslar_FaturaKalem FOREIGN KEY REFERENCES fin.FaturaKalemleri(FaturaKalemID),
    LabID         INT               NOT NULL CONSTRAINT FK_Demirbaslar_Lab FOREIGN KEY REFERENCES org.Laboratuvarlar(LabID),
    DemirbasAdi   NVARCHAR(200)     NOT NULL,
    SeriNo        NVARCHAR(60)      NOT NULL CONSTRAINT UQ_Demirbaslar_SeriNo UNIQUE,
    AlimBedeli    DECIMAL(18,2)     NOT NULL CONSTRAINT CK_Demirbaslar_Bedel CHECK (AlimBedeli > 0),
    AlimTarihi    DATE              NOT NULL
);
GO

-- 5.3. inv.DemirbasZimmetleri
CREATE TABLE inv.DemirbasZimmetleri (
    ZimmetID      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DemirbasZimmetleri PRIMARY KEY,
    DemirbasID    INT               NOT NULL CONSTRAINT FK_DemirbasZimmetleri_Demirbas FOREIGN KEY REFERENCES inv.Demirbaslar(DemirbasID),
    ArastirmaciID INT               NOT NULL CONSTRAINT FK_DemirbasZimmetleri_Arastirmaci FOREIGN KEY REFERENCES org.Arastirmacilar(ArastirmaciID),
    ZimmetTarihi  DATE              NOT NULL,
    IadeTarihi    DATE              NULL,
    Durum         NVARCHAR(30)      NOT NULL CONSTRAINT CK_DemirbasZimmetleri_Durum CHECK (Durum IN (N'Zimmetli', N'İade Edildi', N'Bakımda', N'Hurda')),
    CONSTRAINT CK_DemirbasZimmetleri_Tarih CHECK (IadeTarihi IS NULL OR IadeTarihi >= ZimmetTarihi)
);
GO

-- 6. Şema: app_sys (Sistem Parametreleri ve Loglama)

-- 6.1. app_sys.SistemParametreleri
CREATE TABLE app_sys.SistemParametreleri (
    ParametreID     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_SistemParametreleri PRIMARY KEY,
    ParametreKodu   NVARCHAR(60)      NOT NULL CONSTRAINT UQ_SistemParametreleri_Kod UNIQUE,
    ParametreDegeri NVARCHAR(200)     NOT NULL,
    Aciklama        NVARCHAR(300)     NULL
);
GO

-- 6.2. app_sys.ButceAuditLog
CREATE TABLE app_sys.ButceAuditLog (
    LogID        INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ButceAuditLog PRIMARY KEY,
    PlanID       INT               NOT NULL CONSTRAINT FK_ButceAuditLog_Plan FOREIGN KEY REFERENCES fin.ProjeButcePlanlari(PlanID),
    ProjeID      INT               NOT NULL CONSTRAINT FK_ButceAuditLog_Proje FOREIGN KEY REFERENCES prj.Projeler(ProjeID),
    IslemTuru    NVARCHAR(40)      NOT NULL,
    EskiHarcanan DECIMAL(18,2)     NOT NULL,
    YeniHarcanan DECIMAL(18,2)     NOT NULL,
    Kullanici    NVARCHAR(120)     NOT NULL CONSTRAINT DF_ButceAuditLog_Kullanici DEFAULT (SUSER_SNAME()),
    IslemTarihi  DATETIME2(3)      NOT NULL CONSTRAINT DF_ButceAuditLog_Tarih DEFAULT (SYSDATETIME())
);
GO

-- 6.3. app_sys.HataLoglari
CREATE TABLE app_sys.HataLoglari (
    HataID       INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_HataLoglari PRIMARY KEY,
    ProsedurAdi  NVARCHAR(150)     NOT NULL,
    HataNumarasi INT               NOT NULL,
    HataMesaji   NVARCHAR(MAX)     NOT NULL,
    HataSatiri   INT               NOT NULL,
    OlusmaTarihi DATETIME2(3)      NOT NULL CONSTRAINT DF_HataLoglari_Tarih DEFAULT (SYSDATETIME())
);
GO

-- 6.4. app_sys.JobCalismaLoglari
CREATE TABLE app_sys.JobCalismaLoglari (
    JobLogID      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_JobCalismaLoglari PRIMARY KEY,
    JobAdi        NVARCHAR(150)     NOT NULL,
    Durum         NVARCHAR(30)      NOT NULL CONSTRAINT CK_JobCalismaLoglari_Durum CHECK (Durum IN (N'Başarılı', N'Hatalı', N'Uyarı', N'Çalışıyor')),
    Mesaj         NVARCHAR(MAX)     NULL,
    CalismaTarihi DATETIME2(3)      NOT NULL CONSTRAINT DF_JobCalismaLoglari_Tarih DEFAULT (SYSDATETIME())
);
GO

-- 7. Şema ve Tablo Sayısı Kontrolü
SELECT 
    s.name AS [SemaAdi],
    COUNT(t.object_id) AS [TabloSayisi]
FROM sys.tables t
INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
GROUP BY ROLLUP(s.name);
GO