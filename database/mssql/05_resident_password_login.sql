/*
  Оршин суугчийн и-мэйл + нууц үгийн нэвтрэлтийн багана.
  Одоо байгаа өгөгдлийн санд нэг удаа ажиллуулна.
*/
USE SohManagementDB;
GO
SET NOCOUNT ON;
GO

IF COL_LENGTH('dbo.residents', 'password_hash') IS NULL
BEGIN
    ALTER TABLE dbo.residents ADD password_hash VARCHAR(100) NULL;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID('dbo.residents')
      AND name = 'UX_residents_email_active'
)
BEGIN
    CREATE UNIQUE INDEX UX_residents_email_active ON dbo.residents(email)
        WHERE email IS NOT NULL AND deleted_at IS NULL;
END
GO

-- Туршилтын оршин суугчийн нэвтрэх эрхийг зөвхөн хөгжүүлэлтийн өгөгдөлд тохируулна.
UPDATE dbo.residents
SET password_hash = '$2a$10$C5yvSgIPMkDoSyLe2iqtXepw0U8kaxAXlZyLVgFhmm7VPEhjVe7bG'
WHERE email = 'bold@gmail.com'
  AND password_hash IS NULL
  AND deleted_at IS NULL;
GO
