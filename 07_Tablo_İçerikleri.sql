USE [APBY_DB];
GO

-- 1. Şema: org (6 Tablo)
SELECT N'org.Fakulteler' AS [Tablo], * FROM org.Fakulteler;
SELECT N'org.Bolumler' AS [Tablo], * FROM org.Bolumler;
SELECT N'org.Unvanlar' AS [Tablo], * FROM org.Unvanlar;
SELECT N'org.Arastirmacilar' AS [Tablo], * FROM org.Arastirmacilar;
SELECT N'org.DisKurumlar' AS [Tablo], * FROM org.DisKurumlar;
SELECT N'org.Laboratuvarlar' AS [Tablo], * FROM org.Laboratuvarlar;

-- 2. Şema: prj (10 Tablo)
SELECT N'prj.ProjeTurleri' AS [Tablo], * FROM prj.ProjeTurleri;
SELECT N'prj.ProjeDurumlari' AS [Tablo], * FROM prj.ProjeDurumlari;
SELECT N'prj.Projeler' AS [Tablo], * FROM prj.Projeler;
SELECT N'prj.ProjeEkibi' AS [Tablo], * FROM prj.ProjeEkibi;
SELECT N'prj.HakemDegerlendirmeleri' AS [Tablo], * FROM prj.HakemDegerlendirmeleri;
SELECT N'prj.IsPaketleri' AS [Tablo], * FROM prj.IsPaketleri;
SELECT N'prj.ProjeGorevleri' AS [Tablo], * FROM prj.ProjeGorevleri;
SELECT N'prj.ProjeRaporlari' AS [Tablo], * FROM prj.ProjeRaporlari;
SELECT N'prj.ProjeCiktilari' AS [Tablo], * FROM prj.ProjeCiktilari;
SELECT N'prj.EtikKurulOnaylari' AS [Tablo], * FROM prj.EtikKurulOnaylari;

-- 3. Şema: fin (11 Tablo)
SELECT N'fin.ButceKalemleri' AS [Tablo], * FROM fin.ButceKalemleri;
SELECT N'fin.ProjeButcePlanlari' AS [Tablo], * FROM fin.ProjeButcePlanlari;
SELECT N'fin.ButceAktarimlari' AS [Tablo], * FROM fin.ButceAktarimlari;
SELECT N'fin.Tedarikciler' AS [Tablo], * FROM fin.Tedarikciler;
SELECT N'fin.HarcamaTalepleri' AS [Tablo], * FROM fin.HarcamaTalepleri;
SELECT N'fin.FaturaKayitlari' AS [Tablo], * FROM fin.FaturaKayitlari;
SELECT N'fin.FaturaKalemleri' AS [Tablo], * FROM fin.FaturaKalemleri;
SELECT N'fin.OdemeEmirleri' AS [Tablo], * FROM fin.OdemeEmirleri;
SELECT N'fin.AvansTalepleri' AS [Tablo], * FROM fin.AvansTalepleri;
SELECT N'fin.AvansMahsuplasmasi' AS [Tablo], * FROM fin.AvansMahsuplasmasi;
SELECT N'fin.BursOdemeleri' AS [Tablo], * FROM fin.BursOdemeleri;

-- 4. Şema: inv (3 Tablo)
SELECT N'inv.DemirbasKategorileri' AS [Tablo], * FROM inv.DemirbasKategorileri;
SELECT N'inv.Demirbaslar' AS [Tablo], * FROM inv.Demirbaslar;
SELECT N'inv.DemirbasZimmetleri' AS [Tablo], * FROM inv.DemirbasZimmetleri;

-- 5. Şema: app_sys (4 Tablo)
SELECT N'app_sys.SistemParametreleri' AS [Tablo], * FROM app_sys.SistemParametreleri;
SELECT N'app_sys.ButceAuditLog' AS [Tablo], * FROM app_sys.ButceAuditLog;
SELECT N'app_sys.HataLoglari' AS [Tablo], * FROM app_sys.HataLoglari;
SELECT N'app_sys.JobCalismaLoglari' AS [Tablo], * FROM app_sys.JobCalismaLoglari;
GO

USE [master];
GO