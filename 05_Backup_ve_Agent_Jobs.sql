/* ============================================================================
   DOSYA ADI : 05_Backup_ve_Agent_Jobs.sql
   VERİTABANI: APBY_DB
   ============================================================================ */

USE [APBY_DB];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- 1. Recovery Model Ayarı
ALTER DATABASE [APBY_DB] SET RECOVERY FULL;
GO

-- 2. Full, Differential ve Transaction Log Backup
DECLARE @BackupKlasoru NVARCHAR(400) = CAST(SERVERPROPERTY('InstanceDefaultBackupPath') AS NVARCHAR(400));
IF RIGHT(@BackupKlasoru, 1) <> N'\' SET @BackupKlasoru += N'\';

DECLARE @ZamanDamgasi NVARCHAR(20) =
    CONVERT(NVARCHAR(8), GETDATE(), 112) + N'_' +
    REPLACE(CONVERT(NVARCHAR(8), GETDATE(), 108), N':', N'');

DECLARE @FullDosya NVARCHAR(500) = @BackupKlasoru + N'APBY_DB_Full_' + @ZamanDamgasi + N'.bak';
DECLARE @DiffDosya NVARCHAR(500) = @BackupKlasoru + N'APBY_DB_Diff_' + @ZamanDamgasi + N'.bak';
DECLARE @LogDosya  NVARCHAR(500) = @BackupKlasoru + N'APBY_DB_Log_'  + @ZamanDamgasi + N'.trn';

-- 2.1. Full Backup
BACKUP DATABASE [APBY_DB]
TO DISK = @FullDosya
WITH INIT, COMPRESSION, CHECKSUM, STATS = 25,
     NAME = N'APBY_DB - Tam Yedek (Full Backup)';

-- 2.2. Differential Backup
BACKUP DATABASE [APBY_DB]
TO DISK = @DiffDosya
WITH DIFFERENTIAL, INIT, COMPRESSION, CHECKSUM,
     NAME = N'APBY_DB - Fark Yedeği (Differential Backup)';

-- 2.3. Transaction Log Backup
BACKUP LOG [APBY_DB]
TO DISK = @LogDosya
WITH INIT, COMPRESSION, CHECKSUM,
     NAME = N'APBY_DB - İşlem Günlüğü Yedeği (Log Backup)';

-- 2.4. Backup Doğrulama ve Metaveri Kontrolü
RESTORE VERIFYONLY   FROM DISK = @FullDosya WITH CHECKSUM;
RESTORE HEADERONLY   FROM DISK = @FullDosya;
RESTORE FILELISTONLY FROM DISK = @FullDosya;

-- 2.5. Veritabanı Bütünlük Kontrolü
DBCC CHECKDB (N'APBY_DB') WITH NO_INFOMSGS;
GO

-- 3. Otomasyon Prosedürleri

-- 3.1. Gece Tam Yedekleme Prosedürü
CREATE OR ALTER PROCEDURE app_sys.usp_GeceTamYedekAl
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @BackupKlasoru NVARCHAR(400) = CAST(SERVERPROPERTY('InstanceDefaultBackupPath') AS NVARCHAR(400));
    IF RIGHT(@BackupKlasoru, 1) <> N'\' SET @BackupKlasoru += N'\';

    DECLARE @DosyaYolu NVARCHAR(500) =
        @BackupKlasoru + N'APBY_DB_AutoFull_' +
        CONVERT(NVARCHAR(8), GETDATE(), 112) + N'_' +
        REPLACE(CONVERT(NVARCHAR(8), GETDATE(), 108), N':', N'') + N'.bak';

    BEGIN TRY
        BACKUP DATABASE [APBY_DB]
        TO DISK = @DosyaYolu
        WITH INIT, COMPRESSION, CHECKSUM,
             NAME = N'APBY_DB - Otomatik Gece Tam Yedeği';

        RESTORE VERIFYONLY FROM DISK = @DosyaYolu WITH CHECKSUM;

        INSERT INTO app_sys.JobCalismaLoglari (JobAdi, Durum, Mesaj, CalismaTarihi)
        VALUES (
            N'APBY_Gece_Tam_Yedek',
            N'Başarılı',
            N'Tam yedek alındı ve CHECKSUM ile doğrulandı: ' + @DosyaYolu,
            SYSDATETIME()
        );
    END TRY
    BEGIN CATCH
        INSERT INTO app_sys.JobCalismaLoglari (JobAdi, Durum, Mesaj, CalismaTarihi)
        VALUES (N'APBY_Gece_Tam_Yedek', N'Hata', ERROR_MESSAGE(), SYSDATETIME());

        INSERT INTO app_sys.HataLoglari (ProsedurAdi, HataNumarasi, HataMesaji, HataSatiri, OlusmaTarihi)
        VALUES (N'app_sys.usp_GeceTamYedekAl', ERROR_NUMBER(), ERROR_MESSAGE(), ERROR_LINE(), SYSDATETIME());

        THROW;
    END CATCH
END;
GO

-- 3.2. Günlük Proje Durum Bakımı Prosedürü
CREATE OR ALTER PROCEDURE app_sys.usp_GunlukProjeDurumBakimi
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @GuncellenenAdet INT = 0;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE prj.Projeler
        SET DurumID = 6
        WHERE DurumID = 3
          AND BitisTarihi < CAST(GETDATE() AS DATE);

        SET @GuncellenenAdet = @@ROWCOUNT;

        INSERT INTO app_sys.JobCalismaLoglari (JobAdi, Durum, Mesaj, CalismaTarihi)
        VALUES (
            N'APBY_Gunluk_Proje_Durum_Bakimi',
            N'Başarılı',
            CONCAT(N'Süresi dolduğu için durumu güncellenen proje sayısı: ', @GuncellenenAdet),
            SYSDATETIME()
        );

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        INSERT INTO app_sys.JobCalismaLoglari (JobAdi, Durum, Mesaj, CalismaTarihi)
        VALUES (N'APBY_Gunluk_Proje_Durum_Bakimi', N'Hata', ERROR_MESSAGE(), SYSDATETIME());

        INSERT INTO app_sys.HataLoglari (ProsedurAdi, HataNumarasi, HataMesaji, HataSatiri, OlusmaTarihi)
        VALUES (N'app_sys.usp_GunlukProjeDurumBakimi', ERROR_NUMBER(), ERROR_MESSAGE(), ERROR_LINE(), SYSDATETIME());

        THROW;
    END CATCH
END;
GO

-- 4. SQL Server Agent Job Kurulumu
USE [msdb];
GO

-- 4.1. Job 1: Gece Tam Yedek (Her gece 02:00)
IF EXISTS (SELECT 1 FROM msdb.dbo.sysjobs WHERE name = N'APBY_Gece_Tam_Yedek')
    EXEC msdb.dbo.sp_delete_job @job_name = N'APBY_Gece_Tam_Yedek', @delete_unused_schedule = 1;
GO

EXEC msdb.dbo.sp_add_job
    @job_name    = N'APBY_Gece_Tam_Yedek',
    @enabled     = 1,
    @description = N'APBY_DB veritabanının her gece 02:00 saatinde sıkıştırılmış tam yedeğini alır ve doğrular.';

EXEC msdb.dbo.sp_add_jobstep
    @job_name      = N'APBY_Gece_Tam_Yedek',
    @step_name     = N'Adim_1_Tam_Yedek_Al',
    @subsystem     = N'TSQL',
    @database_name = N'APBY_DB',
    @command       = N'EXEC app_sys.usp_GeceTamYedekAl;';

EXEC msdb.dbo.sp_add_jobschedule
    @job_name          = N'APBY_Gece_Tam_Yedek',
    @name              = N'Her_Gece_02_00',
    @freq_type         = 4,
    @freq_interval     = 1,
    @active_start_time = 020000;

EXEC msdb.dbo.sp_add_jobserver
    @job_name = N'APBY_Gece_Tam_Yedek';
GO

-- 4.2. Job 2: Günlük Proje Durum Bakımı (Her gece 03:00)
IF EXISTS (SELECT 1 FROM msdb.dbo.sysjobs WHERE name = N'APBY_Gunluk_Proje_Durum_Bakimi')
    EXEC msdb.dbo.sp_delete_job @job_name = N'APBY_Gunluk_Proje_Durum_Bakimi', @delete_unused_schedule = 1;
GO

EXEC msdb.dbo.sp_add_job
    @job_name    = N'APBY_Gunluk_Proje_Durum_Bakimi',
    @enabled     = 1,
    @description = N'Bitiş tarihi geçmiş yürürlükteki projeleri Süresi Doldu durumuna geçirir ve loglar.';

EXEC msdb.dbo.sp_add_jobstep
    @job_name      = N'APBY_Gunluk_Proje_Durum_Bakimi',
    @step_name     = N'Adim_1_Proje_Durum_Guncelle',
    @subsystem     = N'TSQL',
    @database_name = N'APBY_DB',
    @command       = N'EXEC app_sys.usp_GunlukProjeDurumBakimi;';

EXEC msdb.dbo.sp_add_jobschedule
    @job_name          = N'APBY_Gunluk_Proje_Durum_Bakimi',
    @name              = N'Her_Gece_03_00',
    @freq_type         = 4,
    @freq_interval     = 1,
    @active_start_time = 030000;

EXEC msdb.dbo.sp_add_jobserver
    @job_name = N'APBY_Gunluk_Proje_Durum_Bakimi';
GO

-- 4.3. Job Listesi Kontrolü
SELECT 
    j.name AS [JobAdi],
    j.enabled AS [AktifMi],
    j.description AS [Aciklama],
    j.date_created AS [OlusturulmaTarihi]
FROM msdb.dbo.sysjobs AS j
WHERE j.name LIKE N'APBY_%'
ORDER BY j.name;
GO