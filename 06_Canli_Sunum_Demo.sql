/* ============================================================================
   DOSYA ADI : 06_Canli_Sunum_Demo.sql
   VERİTABANI: APBY_DB
   ============================================================================ */

USE [APBY_DB];
GO

SET NOCOUNT ON;
GO

-- 1. Scalar UDF ve Inline TVF
SELECT 
    N'DEMO 1A - Scalar UDF (Proje Kalan Bütçe)' AS [Senaryo],
    p.ProjeID,
    p.ProjeKodu,
    p.ToplamButce,
    fin.fn_ProjeKalanButce(p.ProjeID) AS [HesaplananKalanButce]
FROM prj.Projeler AS p
WHERE p.ProjeID IN (1, 2, 3);

SELECT 
    N'DEMO 1B - Inline TVF (Araştırmacının Projeleri)' AS [Senaryo],
    *
FROM prj.fn_ArastirmaciProjeleri(1);
GO

-- 2. ACID Bütçe Kalem Transferi (Başarılı ve Hatalı/Rollback Testi)
SELECT 
    N'DEMO 2A - Transfer ÖNCESİ (Proje 1)' AS [Asama],
    PlanID, ProjeID, KalemID, PlanlananTutar, HarcananTutar, KalanTutar
FROM fin.ProjeButcePlanlari
WHERE ProjeID = 1 AND KalemID IN (1, 4);

-- 2.1. Başarılı Transfer
EXEC fin.usp_ButceKalemTransferi
    @ProjeID       = 1,
    @KaynakKalemID = 1,
    @HedefKalemID  = 4,
    @Tutar         = 5000.00,
    @Aciklama      = N'Kalem 1 -> Kalem 4 ödenek aktarımı';

SELECT 
    N'DEMO 2B - Başarılı Transfer SONRASI (Proje 1)' AS [Asama],
    PlanID, ProjeID, KalemID, PlanlananTutar, HarcananTutar, KalanTutar
FROM fin.ProjeButcePlanlari
WHERE ProjeID = 1 AND KalemID IN (1, 4);

-- 2.2. Yetersiz Ödenek Rollback Testi
BEGIN TRY
    EXEC fin.usp_ButceKalemTransferi
        @ProjeID       = 1,
        @KaynakKalemID = 1,
        @HedefKalemID  = 4,
        @Tutar         = 99999999.00,
        @Aciklama      = N'Bakiye aşımı ROLLBACK testi';
END TRY
BEGIN CATCH
    SELECT 
        N'DEMO 2C - Yetersiz Ödenek Engellendi (ROLLBACK Çalıştı)' AS [Asama],
        ERROR_NUMBER()  AS [HataNo],
        ERROR_MESSAGE() AS [HataMesaji];
END CATCH;

SELECT TOP (1)
    N'DEMO 2D - app_sys.HataLoglari Son Kayıt' AS [Asama],
    HataID, ProsedurAdi, HataNumarasi, HataMesaji, OlusmaTarihi
FROM app_sys.HataLoglari
ORDER BY HataID DESC;
GO

-- 3. Savepoint (SAVE TRANSACTION) Testi
DECLARE @SavepointPlanID INT;
SELECT TOP (1) @SavepointPlanID = PlanID
FROM fin.ProjeButcePlanlari
WHERE KalanTutar >= 50000.00
ORDER BY PlanID ASC;

BEGIN TRANSACTION;

    UPDATE fin.ProjeButcePlanlari
    SET BlokeTutar = BlokeTutar + 1000.00
    WHERE PlanID = @SavepointPlanID;

    SAVE TRANSACTION SP_BlokeOnayi;

    UPDATE fin.ProjeButcePlanlari
    SET BlokeTutar = BlokeTutar + 25000.00
    WHERE PlanID = @SavepointPlanID;

    ROLLBACK TRANSACTION SP_BlokeOnayi;

    SELECT 
        N'DEMO 3 - SAVEPOINT Sonrası (Sadece 1. Adım Korundu: +1.000 TL)' AS [Asama],
        PlanID, ProjeID, KalemID, PlanlananTutar, BlokeTutar, KalanTutar
    FROM fin.ProjeButcePlanlari
    WHERE PlanID = @SavepointPlanID;

ROLLBACK TRANSACTION;
GO

-- 4. Harcama Onay, Fatura, Trigger ve Audit Log
DECLARE @DemoTalepID  INT;
DECLARE @DemoProjeID  INT;
DECLARE @DemoKalemID  INT;
DECLARE @DemoTutar    DECIMAL(18,2);
DECLARE @DemoFaturaNo NVARCHAR(50) = CONCAT(N'DEMO-GIB-', FORMAT(SYSDATETIME(), 'HHmmssfff'));

SELECT TOP (1)
    @DemoTalepID = ht.TalepID,
    @DemoProjeID = ht.ProjeID,
    @DemoKalemID = ht.KalemID,
    @DemoTutar   = ht.TalepTutari
FROM fin.HarcamaTalepleri AS ht
INNER JOIN fin.ProjeButcePlanlari AS bp
    ON bp.ProjeID = ht.ProjeID AND bp.KalemID = ht.KalemID
WHERE ht.TalepDurumu = N'Beklemede'
  AND ht.TedarikciID IS NOT NULL
  AND bp.KalanTutar >= ht.TalepTutari
  AND NOT EXISTS (SELECT 1 FROM fin.FaturaKayitlari f WHERE f.TalepID = ht.TalepID)
ORDER BY ht.TalepID ASC;

SELECT 
    N'DEMO 4A - Fatura Kesilmeden ÖNCE Bütçe Planı' AS [Asama],
    PlanID, ProjeID, KalemID, PlanlananTutar, HarcananTutar, KalanTutar
FROM fin.ProjeButcePlanlari
WHERE ProjeID = @DemoProjeID AND KalemID = @DemoKalemID;

EXEC fin.usp_HarcamaOnaylaVeOde
    @TalepID  = @DemoTalepID,
    @FaturaNo = @DemoFaturaNo,
    @Tutar    = @DemoTutar;

SELECT 
    N'DEMO 4B - Trigger Sonrası Güncel Bütçe Planı' AS [Asama],
    PlanID, ProjeID, KalemID, PlanlananTutar, HarcananTutar, KalanTutar
FROM fin.ProjeButcePlanlari
WHERE ProjeID = @DemoProjeID AND KalemID = @DemoKalemID;

SELECT TOP (1)
    N'DEMO 4C - Trigger Tarafından Yazılan Audit Log' AS [Asama],
    PlanID, ProjeID, IslemTuru, EskiHarcanan, YeniHarcanan, Kullanici, IslemTarihi
FROM app_sys.ButceAuditLog
ORDER BY IslemTarihi DESC;
GO

-- 5. View WITH CHECK OPTION Testi
DECLARE @CheckTalepID INT;
SELECT TOP (1) @CheckTalepID = TalepID FROM fin.vOnayBekleyenHarcamalar ORDER BY TalepID ASC;

BEGIN TRY
    UPDATE fin.vOnayBekleyenHarcamalar
    SET TalepDurumu = N'Onaylandı'
    WHERE TalepID = @CheckTalepID;
END TRY
BEGIN CATCH
    SELECT 
        N'DEMO 5 - WITH CHECK OPTION Kural Dışı Güncellemeyi Engelledi' AS [Asama],
        ERROR_NUMBER()  AS [HataNo],
        ERROR_MESSAGE() AS [HataMesaji];
END CATCH;
GO

-- 6. Aylık Burs Tahakkuk Cursor Testi
EXEC fin.usp_AylikBursTahakkukOlustur
    @DonemYil = 2026,
    @DonemAy  = 11;
GO

-- 7. Otomasyon Prosedürü ve Job Log Kontrolü
EXEC app_sys.usp_GunlukProjeDurumBakimi;

SELECT TOP (5)
    N'DEMO 7 - Son Job Çalışma Logları' AS [Asama],
    JobLogID, JobAdi, Durum, Mesaj, CalismaTarihi
FROM app_sys.JobCalismaLoglari
ORDER BY JobLogID DESC;
GO