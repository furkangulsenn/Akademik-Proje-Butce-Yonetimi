/* ============================================================================
   DOSYA ADI : 03_Index_ve_Viewler.sql
   VERİTABANI: APBY_DB
   ============================================================================ */

USE [APBY_DB];
GO

SET NOCOUNT ON;
GO

-- 1. Performans İndeksleri

-- 1.1. Covering Index (Fatura Kalemleri)
DROP INDEX IF EXISTS [IX_FaturaKalemleri_FaturaID_Covering] ON [fin].[FaturaKalemleri];
CREATE NONCLUSTERED INDEX [IX_FaturaKalemleri_FaturaID_Covering]
ON [fin].[FaturaKalemleri] ([FaturaID] ASC)
INCLUDE ([UrunHizmetAdi], [Miktar], [BirimFiyat], [SatirToplami]);
GO

-- 1.2. Composite Index (Proje Görevleri)
DROP INDEX IF EXISTS [IX_ProjeGorevleri_Composite] ON [prj].[ProjeGorevleri];
CREATE NONCLUSTERED INDEX [IX_ProjeGorevleri_Composite]
ON [prj].[ProjeGorevleri] ([SorumluID] ASC, [Oncelik] ASC, [SonTarih] ASC);
GO

-- 1.3. Filtered Index (Yürürlükteki Projeler)
DROP INDEX IF EXISTS [IX_Projeler_Aktif_Filtered] ON [prj].[Projeler];
CREATE NONCLUSTERED INDEX [IX_Projeler_Aktif_Filtered]
ON [prj].[Projeler] ([YurutucuID] ASC, [BitisTarihi] ASC)
WHERE ([DurumID] = 3);
GO

-- 2. Görünümler (Views)

-- 2.1. Proje Bütçe Özeti View
CREATE OR ALTER VIEW [prj].[vProjeButceOzeti]
AS
SELECT
    p.[ProjeID],
    p.[ProjeKodu],
    p.[Baslik],
    CONCAT(a.[Ad], N' ', a.[Soyad])                 AS [YurutucuAdSoyad],
    p.[ToplamButce],
    ISNULL(SUM(pbp.[PlanlananTutar]), 0)             AS [ToplamPlanlananTutar],
    ISNULL(SUM(pbp.[HarcananTutar]), 0)              AS [ToplamHarcananTutar],
    ISNULL(SUM(pbp.[BlokeTutar]), 0)                 AS [ToplamBlokeTutar],
    ISNULL(SUM(pbp.[KalanTutar]), 0)                 AS [ToplamKalanNetButce]
FROM [prj].[Projeler] AS p
INNER JOIN [org].[Arastirmacilar] AS a
    ON p.[YurutucuID] = a.[ArastirmaciID]
LEFT JOIN [fin].[ProjeButcePlanlari] AS pbp
    ON p.[ProjeID] = pbp.[ProjeID]
GROUP BY
    p.[ProjeID],
    p.[ProjeKodu],
    p.[Baslik],
    a.[Ad],
    a.[Soyad],
    p.[ToplamButce];
GO

-- 2.2. Onay Bekleyen Harcamalar View (WITH CHECK OPTION)
CREATE OR ALTER VIEW [fin].[vOnayBekleyenHarcamalar]
AS
SELECT
    [TalepID],
    [ProjeID],
    [KalemID],
    [TalepEdenID],
    [TedarikciID],
    [TalepTutari],
    [Gerekce],
    [TalepDurumu],
    [TalepTarihi]
FROM [fin].[HarcamaTalepleri]
WHERE [TalepDurumu] = N'Beklemede'
WITH CHECK OPTION;
GO

-- 2.3. Fakülte Proje İstatistikleri (Indexed View)
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
GO

DROP VIEW IF EXISTS [prj].[vFakulteProjeIstatistikleri];
GO

CREATE VIEW [prj].[vFakulteProjeIstatistikleri]
WITH SCHEMABINDING
AS

SELECT
    f.[FakulteID],
    f.[FakulteAdi],
    COUNT_BIG(*)                            AS [ProjeSayisi],
    SUM(ISNULL(p.[ToplamButce], 0))         AS [ToplamFakulteButcesi]
FROM [prj].[Projeler] AS p
INNER JOIN [org].[Arastirmacilar] AS a
    ON p.[YurutucuID] = a.[ArastirmaciID]
INNER JOIN [org].[Bolumler] AS b
    ON a.[BolumID] = b.[BolumID]
INNER JOIN [org].[Fakulteler] AS f
    ON b.[FakulteID] = f.[FakulteID]
GROUP BY
    f.[FakulteID],
    f.[FakulteAdi];
GO

CREATE UNIQUE CLUSTERED INDEX [IX_vFakulteProjeIstatistikleri_FakulteID]
ON [prj].[vFakulteProjeIstatistikleri] ([FakulteID] ASC);
GO

-- 3. SQL Server 2022 / 2025 Analiz Sorguları

-- 3.1. DATETRUNC ve DATE_BUCKET ile Dönemsel Ödeme Analizi
DECLARE @ReferansBaslangic DATETIME2(3) = '2025-01-01 00:00:00.000';

SELECT
    DATETRUNC(MONTH, oe.[OdemeTarihi])                         AS [OdemeAyi],
    DATE_BUCKET(DAY, 30, oe.[OdemeTarihi], @ReferansBaslangic) AS [OtuzGunlukPeriyotBaslangici],
    COUNT(oe.[OdemeID])                                        AS [OdemeAdedi],
    SUM(oe.[OdenenTutar])                                      AS [ToplamOdenenTutar]
FROM [fin].[OdemeEmirleri] AS oe
GROUP BY
    DATETRUNC(MONTH, oe.[OdemeTarihi]),
    DATE_BUCKET(DAY, 30, oe.[OdemeTarihi], @ReferansBaslangic)
ORDER BY
    [OdemeAyi] DESC,
    [OtuzGunlukPeriyotBaslangici] DESC;
GO

-- 3.2. GREATEST ve LEAST ile Bütçe Kullanım Analizi
SELECT TOP (20)
    p.[ProjeKodu],
    p.[Baslik],
    ISNULL(SUM(pbp.[HarcananTutar]), 0) AS [Harcanan],
    ISNULL(SUM(pbp.[BlokeTutar]), 0)    AS [Bloke],
    ISNULL(SUM(pbp.[KalanTutar]), 0)    AS [Kalan],
    GREATEST(
        ISNULL(SUM(pbp.[HarcananTutar]), 0),
        ISNULL(SUM(pbp.[BlokeTutar]), 0),
        ISNULL(SUM(pbp.[KalanTutar]), 0)
    )                                   AS [EnYuksekButceBileseni],
    LEAST(
        ISNULL(SUM(pbp.[HarcananTutar]), 0),
        ISNULL(SUM(pbp.[BlokeTutar]), 0),
        ISNULL(SUM(pbp.[KalanTutar]), 0)
    )                                   AS [EnDusukButceBileseni]
FROM [prj].[Projeler] AS p
LEFT JOIN [fin].[ProjeButcePlanlari] AS pbp
    ON p.[ProjeID] = pbp.[ProjeID]
GROUP BY
    p.[ProjeKodu],
    p.[Baslik]
ORDER BY p.[ProjeKodu] ASC;
GO

-- 3.3. IS NOT DISTINCT FROM ile Tedarikçi Karşılaştırması
SELECT TOP (25)
    ht.[TalepID],
    ht.[ProjeID],
    ht.[KalemID],
    ht.[TedarikciID] AS [TalepTedarikciID],
    fk.[TedarikciID] AS [FaturaTedarikciID],
    ht.[TalepTutari],
    fk.[ToplamTutar] AS [FaturaTutari],
    CASE
        WHEN ht.[TedarikciID] IS NOT DISTINCT FROM fk.[TedarikciID] THEN N'Tedarikçi Eşit'
        ELSE N'Talepte Tedarikçi NULL (Faturada Atandı)'
    END AS [TedarikciKontrol]
FROM [fin].[HarcamaTalepleri] AS ht
INNER JOIN [fin].[FaturaKayitlari] AS fk
    ON ht.[TalepID] = fk.[TalepID]
WHERE ht.[TedarikciID] IS DISTINCT FROM fk.[TedarikciID]
   OR ht.[TalepID] <= 15
ORDER BY ht.[TalepID] ASC;
GO

-- 4. Performans ve View Doğrulama Sorguları
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

-- 4.1. Covering Index Okuma Testi
PRINT N'=== SORGU A2: COVERING INDEX OKUMA ===';
SELECT
    N'A2 - İNDEKSLİ (Covering Index)' AS [TestModu],
    fk.[FaturaNo],
    fk.[FaturaTarihi],
    fkal.[UrunHizmetAdi],
    fkal.[Miktar],
    fkal.[BirimFiyat],
    fkal.[SatirToplami],
    oe.[OdemeTarihi],
    oe.[OdenenTutar]
FROM [fin].[FaturaKayitlari] AS fk
INNER JOIN [fin].[FaturaKalemleri] AS fkal
    ON fk.[FaturaID] = fkal.[FaturaID]
INNER JOIN [fin].[OdemeEmirleri] AS oe
    ON fk.[FaturaID] = oe.[FaturaID]
WHERE oe.[OdemeTarihi] >= '2026-11-15';
GO

-- 4.2. Filtered ve Composite Index Okuma Testi
PRINT N'=== SORGU B2: FILTERED + COMPOSITE COVERING INDEX OKUMA ===';
SELECT
    N'B2 - İNDEKSLİ (Filtered + Composite Index)' AS [TestModu],
    p.[ProjeKodu],
    p.[Baslik],
    p.[BitisTarihi],
    pg.[GorevAdi],
    pg.[Oncelik],
    pg.[SonTarih],
    pg.[TamamlanmaOrani]
FROM [prj].[Projeler] AS p
INNER JOIN [prj].[IsPaketleri] AS ip
    ON p.[ProjeID] = ip.[ProjeID]
INNER JOIN [prj].[ProjeGorevleri] AS pg
    ON ip.[IsPaketiID] = pg.[IsPaketiID]
WHERE p.[DurumID] = 3
  AND pg.[SorumluID] = p.[YurutucuID]
  AND pg.[Oncelik] >= 3
ORDER BY
    pg.[Oncelik] DESC,
    pg.[SonTarih] ASC;
GO

-- 4.3. Indexed View Okuma Testi (WITH NOEXPAND)
PRINT N'=== SORGU C: INDEXED VIEW (WITH NOEXPAND) ===';
SELECT
    [FakulteID],
    [FakulteAdi],
    [ProjeSayisi],
    [ToplamFakulteButcesi]
FROM [prj].[vFakulteProjeIstatistikleri] WITH (NOEXPAND)
ORDER BY [ToplamFakulteButcesi] DESC;
GO

-- 4.4. Audit Log ve Bütçe Özeti Kontrolü
PRINT N'=== SORGU D: AUDIT LOG VE BÜTÇE ÖZETİ KONTROLÜ ===';
SELECT TOP (20)
    v.[ProjeKodu],
    v.[Baslik],
    bk.[KalemKodu],
    bk.[KalemAdi] AS [ButceKalemi],
    bal.[PlanID],
    bal.[YeniHarcanan] AS [KalemHarcanan],
    bal.[IslemTuru],
    bal.[IslemTarihi]
FROM [prj].[vProjeButceOzeti] AS v
INNER JOIN [app_sys].[ButceAuditLog] AS bal
    ON v.[ProjeID] = bal.[ProjeID]
INNER JOIN [fin].[ProjeButcePlanlari] AS pbp
    ON bal.[PlanID] = pbp.[PlanID]
INNER JOIN [fin].[ButceKalemleri] AS bk
    ON pbp.[KalemID] = bk.[KalemID]
ORDER BY bal.[IslemTarihi] DESC;
GO

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO

USE [master];
GO