/*
  Migration: оршин суугчийн мэдэгдлийн тохиргоо
  - Мөр байхгүй бол бүх мэдэгдэл асаалттай гэж үзнэ (анхдагч).
  - Тохиргоо нь утсан дээр гарах мэдэгдэлд (системийн мэдэгдэл / push) үйлчилнэ.
    Апп доторх мэдэгдлийн жагсаалтад бүх мэдэгдэл хадгалагдсаар байна.
  Дахин ажиллуулахад аюулгүй.

  Ажиллуулах:  sqlcmd -S .\SQLEXPRESS -E -I -f 65001 -b -i database\mssql\07_notification_settings.sql
*/
USE SohManagementDB;
GO
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID('dbo.resident_notification_settings') IS NULL
    CREATE TABLE dbo.resident_notification_settings (
        resident_id    INT          NOT NULL PRIMARY KEY
                       REFERENCES dbo.residents(id) ON DELETE CASCADE,
        push_enabled   BIT          NOT NULL DEFAULT 1,  -- бүх мэдэгдэл
        announcements  BIT          NOT NULL DEFAULT 1,  -- announcement_published
        meetings       BIT          NOT NULL DEFAULT 1,  -- meeting_scheduled
        polls          BIT          NOT NULL DEFAULT 1,  -- poll_published
        complaints     BIT          NOT NULL DEFAULT 1,  -- complaint_status, complaint_reply
        updated_at     DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME()
    );
GO

SELECT 'resident_notification_settings' AS tbl, COUNT(*) AS cnt FROM dbo.resident_notification_settings;
GO
