/* ============================================================================
   DOSYA ADI : 04_Fonksiyon_SP_Cursor_Trigger.sql
   VERİTABANI: APBY_DB
   ============================================================================ */

USE [APBY_DB];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- 1. Scalar UDF: Proje Kalan Bütçe Hesaplama
CREATE OR ALTER FUNCTION fin.fn_ProjeKalanButce
(
    @ProjeID INT
)
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @KalanButce DECIMAL(18,2);

    SELECT @KalanButce = COALESCE(SUM(KalanTutar), 0.00)
    FROM fin.ProjeButcePlanlari
    WHERE ProjeID = @ProjeID;

    RETURN @KalanButce;
END;
GO

-- 2. Inline TVF: Araştırmacı Projeleri
CREATE OR ALTER FUNCTION prj.fn_ArastirmaciProjeleri
(
    @ArastirmaciID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        p.ProjeID,
        p.ProjeKodu,
        p.Baslik AS [ProjeBasligi],
        pe.ProjeRolu,
        pd.DurumAdi AS [ProjeDurumu],
        p.ToplamButce,
        pe.BursiyerMi,
        pe.AylikBursTutari
    FROM prj.ProjeEkibi AS pe
    INNER JOIN prj.Projeler AS p ON pe.ProjeID = p.ProjeID
    INNER JOIN prj.ProjeDurumlari AS pd ON p.DurumID = pd.DurumID
    WHERE pe.ArastirmaciID = @ArastirmaciID
);
GO

-- 3. Trigger: Fatura Ekleme/Güncelleme Sonrası Bütçe ve Audit Log Güncelleme
CREATE OR ALTER TRIGGER fin.trg_FaturaEklendiButceGuncelle
ON fin.FaturaKayitlari
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
        RETURN;

    DECLARE @IslemTuru NVARCHAR(40) = CASE 
        WHEN EXISTS (SELECT 1 FROM deleted) THEN N'FATURA_GUNCELLEME' 
        ELSE N'FATURA_EKLEME' 
    END;

    DECLARE @AuditTemp TABLE (
        PlanID       INT           NOT NULL,
        ProjeID      INT           NOT NULL,
        IslemTuru    NVARCHAR(40)  NOT NULL,
        EskiHarcanan DECIMAL(18,2) NOT NULL,
        YeniHarcanan DECIMAL(18,2) NOT NULL,
        Kullanici    NVARCHAR(120) NOT NULL,
        IslemTarihi  DATETIME2(3)  NOT NULL
    );

    ;WITH FaturaDegisim AS
    (
        SELECT 
            ProjeID,
            KalemID,
            SUM(NetFark) AS FarkTutar
        FROM
        (
            SELECT ProjeID, KalemID, ToplamTutar AS NetFark FROM inserted
            UNION ALL
            SELECT ProjeID, KalemID, -ToplamTutar AS NetFark FROM deleted
        ) AS Birlesik
        GROUP BY ProjeID, KalemID
        HAVING SUM(NetFark) <> 0
    )
    UPDATE pbp
    SET pbp.HarcananTutar = pbp.HarcananTutar + fd.FarkTutar
    OUTPUT 
        inserted.PlanID,
        inserted.ProjeID,
        @IslemTuru,
        deleted.HarcananTutar,
        inserted.HarcananTutar,
        SUSER_SNAME(),
        SYSDATETIME()
    INTO @AuditTemp (PlanID, ProjeID, IslemTuru, EskiHarcanan, YeniHarcanan, Kullanici, IslemTarihi)
    FROM fin.ProjeButcePlanlari AS pbp
    INNER JOIN FaturaDegisim AS fd
        ON pbp.ProjeID = fd.ProjeID
       AND pbp.KalemID = fd.KalemID;

    INSERT INTO app_sys.ButceAuditLog
        (PlanID, ProjeID, IslemTuru, EskiHarcanan, YeniHarcanan, Kullanici, IslemTarihi)
    SELECT 
        PlanID, ProjeID, IslemTuru, EskiHarcanan, YeniHarcanan, Kullanici, IslemTarihi
    FROM @AuditTemp;
END;
GO

-- 4. Stored Procedure: Bütçe Kalem Transferi
CREATE OR ALTER PROCEDURE fin.usp_ButceKalemTransferi
    @ProjeID       INT,
    @KaynakKalemID INT,
    @HedefKalemID  INT,
    @Tutar         DECIMAL(18,2),
    @Aciklama      NVARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @KaynakPlanID    INT;
    DECLARE @HedefPlanID     INT;
    DECLARE @KaynakPlanlanan DECIMAL(18,2);
    DECLARE @KaynakKalan     DECIMAL(18,2);
    DECLARE @MaksOran        DECIMAL(5,2);

    BEGIN TRY
        IF @KaynakKalemID = @HedefKalemID
            THROW 50002, N'Kaynak ve hedef bütçe kalemi aynı olamaz!', 1;

        IF @Tutar IS NULL OR @Tutar <= 0
            THROW 50003, N'Aktarım tutarı sıfırdan büyük olmalıdır!', 1;

        SELECT @MaksOran = COALESCE(TRY_CAST(ParametreDegeri AS DECIMAL(5,2)), 25.00)
        FROM app_sys.SistemParametreleri
        WHERE ParametreKodu = N'KALEM_AKTARIM_ORANI_MAKS';

        BEGIN TRANSACTION;

        SELECT 
            @KaynakPlanID    = MAX(CASE WHEN KalemID = @KaynakKalemID THEN PlanID END),
            @KaynakPlanlanan = MAX(CASE WHEN KalemID = @KaynakKalemID THEN PlanlananTutar END),
            @KaynakKalan     = MAX(CASE WHEN KalemID = @KaynakKalemID THEN KalanTutar END),
            @HedefPlanID     = MAX(CASE WHEN KalemID = @HedefKalemID  THEN PlanID END)
        FROM fin.ProjeButcePlanlari WITH (UPDLOCK, HOLDLOCK)
        WHERE ProjeID = @ProjeID
          AND KalemID IN (@KaynakKalemID, @HedefKalemID);

        IF @KaynakPlanID IS NULL
            THROW 50004, N'Kaynak bütçe kalemi bu proje için tanımlı değil!', 1;

        IF @HedefPlanID IS NULL
            THROW 50005, N'Hedef bütçe kalemi bu proje için tanımlı değil!', 1;

        IF @KaynakKalan < @Tutar
            THROW 50001, N'Yetersiz kaynak ödenek! Aktarım tutarı kalan bütçeyi aşıyor.', 1;

        IF @Tutar > CAST(ROUND(@KaynakPlanlanan * (@MaksOran / 100.0), 2) AS DECIMAL(18,2))
            THROW 50006, N'Aktarım tutarı sistemdeki azami kalem aktarım oranını aşıyor!', 1;

        UPDATE fin.ProjeButcePlanlari
        SET PlanlananTutar = PlanlananTutar - @Tutar
        WHERE PlanID = @KaynakPlanID;

        UPDATE fin.ProjeButcePlanlari
        SET PlanlananTutar = PlanlananTutar + @Tutar
        WHERE PlanID = @HedefPlanID;

        INSERT INTO fin.ButceAktarimlari
            (ProjeID, KaynakKalemID, HedefKalemID, AktarilanTutar, Aciklama, AktarimTarihi)
        VALUES
            (@ProjeID, @KaynakKalemID, @HedefKalemID, @Tutar, @Aciklama, SYSDATETIME());

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        INSERT INTO app_sys.HataLoglari
            (ProsedurAdi, HataNumarasi, HataMesaji, HataSatiri, OlusmaTarihi)
        VALUES
            (COALESCE(ERROR_PROCEDURE(), N'fin.usp_ButceKalemTransferi'), ERROR_NUMBER(), ERROR_MESSAGE(), ERROR_LINE(), SYSDATETIME());

        THROW;
    END CATCH
END;
GO

-- 5. Stored Procedure: Harcama Onaylama ve Faturalandırma
CREATE OR ALTER PROCEDURE fin.usp_HarcamaOnaylaVeOde
    @TalepID  INT,
    @FaturaNo NVARCHAR(50),
    @Tutar    DECIMAL(18,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @ProjeID     INT;
    DECLARE @KalemID     INT;
    DECLARE @TedarikciID INT;
    DECLARE @TalepTutari DECIMAL(18,2);
    DECLARE @TalepDurumu NVARCHAR(30);
    DECLARE @KDVOrani    DECIMAL(5,2);
    DECLARE @NetTutar    DECIMAL(18,2);

    BEGIN TRY
        IF @Tutar IS NULL OR @Tutar <= 0
            THROW 50010, N'Fatura tutarı sıfırdan büyük olmalıdır!', 1;

        SELECT @KDVOrani = COALESCE(TRY_CAST(ParametreDegeri AS DECIMAL(5,2)), 20.00)
        FROM app_sys.SistemParametreleri
        WHERE ParametreKodu = N'VARSAYILAN_KDV';

        BEGIN TRANSACTION;

        SELECT 
            @ProjeID     = ProjeID,
            @KalemID     = KalemID,
            @TedarikciID = TedarikciID,
            @TalepTutari = TalepTutari,
            @TalepDurumu = TalepDurumu
        FROM fin.HarcamaTalepleri WITH (UPDLOCK, HOLDLOCK)
        WHERE TalepID = @TalepID;

        IF @ProjeID IS NULL
            THROW 50011, N'Belirtilen harcama talebi bulunamadı!', 1;

        IF @TalepDurumu <> N'Beklemede'
            THROW 50012, N'Yalnızca Beklemede durumundaki harcama talepleri işlenebilir!', 1;

        IF EXISTS (SELECT 1 FROM fin.FaturaKayitlari WHERE TalepID = @TalepID)
            THROW 50014, N'Bu harcama talebine zaten fatura kesilmiş!', 1;

        IF @TedarikciID IS NULL
            THROW 50015, N'Tedarikçi atanmamış harcama talebi faturalandırılamaz!', 1;

        IF @Tutar <> @TalepTutari
            THROW 50013, N'Fatura tutarı onaylanan talep tutarıyla uyuşmuyor!', 1;

        SET @NetTutar = CAST(ROUND(@Tutar / (1.0 + (@KDVOrani / 100.0)), 2) AS DECIMAL(18,2));

        INSERT INTO fin.FaturaKayitlari
            (TalepID, ProjeID, KalemID, TedarikciID, FaturaNo, FaturaTarihi, KDVOrani, NetTutar, ToplamTutar)
        VALUES
            (@TalepID, @ProjeID, @KalemID, @TedarikciID, @FaturaNo, CAST(GETDATE() AS DATE), @KDVOrani, @NetTutar, @Tutar);

        UPDATE fin.HarcamaTalepleri
        SET TalepDurumu = N'Faturalandı'
        WHERE TalepID = @TalepID;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        INSERT INTO app_sys.HataLoglari
            (ProsedurAdi, HataNumarasi, HataMesaji, HataSatiri, OlusmaTarihi)
        VALUES
            (COALESCE(ERROR_PROCEDURE(), N'fin.usp_HarcamaOnaylaVeOde'), ERROR_NUMBER(), ERROR_MESSAGE(), ERROR_LINE(), SYSDATETIME());

        THROW;
    END CATCH
END;
GO

-- 6. Stored Procedure (Cursor): Aylık Burs Tahakkuk Oluşturma
CREATE OR ALTER PROCEDURE fin.usp_AylikBursTahakkukOlustur
    @DonemYil INT,
    @DonemAy  TINYINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @YillikBursTavani       DECIMAL(18,2);
    DECLARE @ProjeEkipID            INT;
    DECLARE @AylikBursTutari        DECIMAL(18,2);
    DECLARE @YillikToplamOdenen     DECIMAL(18,2);
    DECLARE @OlusturulanAdet        INT = 0;
    DECLARE @TavanAsimiAtlananAdet  INT = 0;
    DECLARE @MevcutAtlananAdet      INT = 0;

    BEGIN TRY
        IF @DonemAy NOT BETWEEN 1 AND 12
            THROW 50020, N'Dönem ayı 1 ile 12 arasında olmalıdır!', 1;

        SELECT @YillikBursTavani = COALESCE(TRY_CAST(ParametreDegeri AS DECIMAL(18,2)), 180000.00)
        FROM app_sys.SistemParametreleri
        WHERE ParametreKodu = N'YILLIK_BURS_TAVANI';

        BEGIN TRANSACTION;

        DECLARE cur_Bursiyer CURSOR LOCAL FAST_FORWARD FOR
        SELECT pe.ProjeEkipID, pe.AylikBursTutari
        FROM prj.ProjeEkibi AS pe
        INNER JOIN prj.Projeler AS p ON pe.ProjeID = p.ProjeID
        WHERE p.DurumID = 3
          AND pe.BursiyerMi = 1
          AND pe.AylikBursTutari > 0
        ORDER BY pe.ProjeEkipID ASC;

        OPEN cur_Bursiyer;
        FETCH NEXT FROM cur_Bursiyer INTO @ProjeEkipID, @AylikBursTutari;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF EXISTS (
                SELECT 1
                FROM fin.BursOdemeleri
                WHERE ProjeEkipID = @ProjeEkipID
                  AND DonemYil = @DonemYil
                  AND DonemAy = @DonemAy
            )
            BEGIN
                SET @MevcutAtlananAdet += 1;
            END
            ELSE
            BEGIN
                SELECT @YillikToplamOdenen = COALESCE(SUM(OdemeTutari), 0.00)
                FROM fin.BursOdemeleri
                WHERE ProjeEkipID = @ProjeEkipID
                  AND DonemYil = @DonemYil;

                IF (@YillikToplamOdenen + @AylikBursTutari) <= @YillikBursTavani
                BEGIN
                    INSERT INTO fin.BursOdemeleri
                        (ProjeEkipID, DonemYil, DonemAy, OdemeTutari, OdemeTarihi)
                    VALUES
                        (@ProjeEkipID, @DonemYil, @DonemAy, @AylikBursTutari, SYSDATETIME());

                    SET @OlusturulanAdet += 1;
                END
                ELSE
                BEGIN
                    SET @TavanAsimiAtlananAdet += 1;
                END
            END

            FETCH NEXT FROM cur_Bursiyer INTO @ProjeEkipID, @AylikBursTutari;
        END

        CLOSE cur_Bursiyer;
        DEALLOCATE cur_Bursiyer;

        COMMIT TRANSACTION;

        SELECT 
            @DonemYil              AS [DonemYil],
            @DonemAy               AS [DonemAy],
            @YillikBursTavani      AS [YillikBursTavani],
            @OlusturulanAdet       AS [TahakkukOlusturulan],
            @TavanAsimiAtlananAdet AS [TavanAsimiAtlanan],
            @MevcutAtlananAdet     AS [MevcutOlduguIcinAtlanan];
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'cur_Bursiyer') >= 0
            CLOSE cur_Bursiyer;
        IF CURSOR_STATUS('local', 'cur_Bursiyer') >= -1
            DEALLOCATE cur_Bursiyer;

        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        INSERT INTO app_sys.HataLoglari
            (ProsedurAdi, HataNumarasi, HataMesaji, HataSatiri, OlusmaTarihi)
        VALUES
            (COALESCE(ERROR_PROCEDURE(), N'fin.usp_AylikBursTahakkukOlustur'), ERROR_NUMBER(), ERROR_MESSAGE(), ERROR_LINE(), SYSDATETIME());

        THROW;
    END CATCH
END;
GO