/*
  Migration: санал асуулгыг олон асуулттай судалгаа болгох
  - polls: allow_anonymous, one_response багана
  - poll_questions: асуулт (single | multiple | short | long)
  - poll_options.question_id: сонголт аль асуултынх вэ
  - poll_responses + poll_answers: оршин суугчийн хариулт (poll_votes-ийн оронд)
  Одоо байгаа санал асуулга бүрийг "гарчигтайгаа ижил нэг асуулт"-тай болгож,
  poll_votes-ийн саналуудыг хариулт болгон шилжүүлнэ. Дахин ажиллуулахад аюулгүй.

  Ажиллуулах:  sqlcmd -S .\SQLEXPRESS -E -I -f 65001 -b -i database\mssql\06_polls_multi_question.sql
  (Шинээр суулгах бол 02_schema.sql аль хэдийн энэ бүтэцтэй тул шаардлагагүй.)
*/
USE SohManagementDB;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;
GO

/* 1. polls: нэргүй санал, нэг удаа хариулах тохиргоо */
IF COL_LENGTH('dbo.polls', 'allow_anonymous') IS NULL
    ALTER TABLE dbo.polls ADD
        allow_anonymous BIT NOT NULL CONSTRAINT DF_polls_allow_anonymous DEFAULT 0,
        one_response    BIT NOT NULL CONSTRAINT DF_polls_one_response DEFAULT 1;
GO

/* 2. Асуултууд */
IF OBJECT_ID('dbo.poll_questions') IS NULL
    CREATE TABLE dbo.poll_questions (
        id        INT IDENTITY(1,1) PRIMARY KEY,
        poll_id   INT           NOT NULL REFERENCES dbo.polls(id) ON DELETE CASCADE,
        position  SMALLINT      NOT NULL,
        title     NVARCHAR(500) NOT NULL,
        type      VARCHAR(10)   NOT NULL CHECK (type IN ('single', 'multiple', 'short', 'long')),
        required  BIT           NOT NULL DEFAULT 1,
        CONSTRAINT UQ_poll_question_position UNIQUE (poll_id, position)
    );
GO

IF COL_LENGTH('dbo.poll_options', 'question_id') IS NULL
    ALTER TABLE dbo.poll_options ADD question_id INT NULL;
GO

/* 3. Хуучин санал асуулга бүрт гарчигтай нь ижил нэг асуулт үүсгэж, сонголтуудыг холбоно */
BEGIN TRAN;

INSERT INTO dbo.poll_questions (poll_id, position, title, type, required)
SELECT p.id, 1, p.title, 'single', 1
FROM dbo.polls p
WHERE NOT EXISTS (SELECT 1 FROM dbo.poll_questions q WHERE q.poll_id = p.id)
  AND EXISTS (SELECT 1 FROM dbo.poll_options o WHERE o.poll_id = p.id AND o.question_id IS NULL);

UPDATE o SET question_id = q.id
FROM dbo.poll_options o
JOIN dbo.poll_questions q ON q.poll_id = o.poll_id AND q.position = 1
WHERE o.question_id IS NULL;

COMMIT;
GO

/* 4. question_id заавал, байрлал асуулт дотроо давтагдахгүй */
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.poll_options')
           AND name = 'question_id' AND is_nullable = 1)
BEGIN
    ALTER TABLE dbo.poll_options ALTER COLUMN question_id INT NOT NULL;
END
GO

IF EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = 'UQ_poll_option_position'
           AND parent_object_id = OBJECT_ID('dbo.poll_options'))
   AND NOT EXISTS (SELECT 1 FROM sys.index_columns ic
                   JOIN sys.indexes i ON i.object_id = ic.object_id AND i.index_id = ic.index_id
                   WHERE i.name = 'UQ_poll_option_position' AND COL_NAME(ic.object_id, ic.column_id) = 'question_id')
BEGIN
    ALTER TABLE dbo.poll_options DROP CONSTRAINT UQ_poll_option_position;
    ALTER TABLE dbo.poll_options ADD CONSTRAINT UQ_poll_option_position UNIQUE (question_id, position);
END
GO

IF OBJECT_ID('dbo.FK_poll_options_question') IS NULL
    -- polls-оос poll_options руу аль хэдийн cascade байгаа тул энд NO ACTION (олон cascade зам үүсгэхгүй)
    ALTER TABLE dbo.poll_options ADD CONSTRAINT FK_poll_options_question
        FOREIGN KEY (question_id) REFERENCES dbo.poll_questions(id);
GO

/* 5. Хариулт */
IF OBJECT_ID('dbo.poll_responses') IS NULL
BEGIN
    CREATE TABLE dbo.poll_responses (
        id           BIGINT IDENTITY(1,1) PRIMARY KEY,
        poll_id      INT          NOT NULL REFERENCES dbo.polls(id) ON DELETE CASCADE,
        resident_id  INT          NOT NULL REFERENCES dbo.residents(id),
        created_at   DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME()
    );
    CREATE INDEX IX_poll_responses_poll_resident ON dbo.poll_responses(poll_id, resident_id);
END
GO

IF OBJECT_ID('dbo.poll_answers') IS NULL
BEGIN
    CREATE TABLE dbo.poll_answers (
        id           BIGINT IDENTITY(1,1) PRIMARY KEY,
        response_id  BIGINT         NOT NULL REFERENCES dbo.poll_responses(id) ON DELETE CASCADE,
        question_id  INT            NOT NULL REFERENCES dbo.poll_questions(id),
        option_id    INT            NULL REFERENCES dbo.poll_options(id),
        text_value   NVARCHAR(2000) NULL,
        CONSTRAINT CK_poll_answer_value CHECK (option_id IS NOT NULL OR text_value IS NOT NULL)
    );
    CREATE INDEX IX_poll_answers_question ON dbo.poll_answers(question_id) INCLUDE (option_id);
    CREATE INDEX IX_poll_answers_option ON dbo.poll_answers(option_id);
END
GO

/* 6. poll_votes-ийн саналыг хариулт болгон шилжүүлээд хуучин хүснэгтийг устгана */
IF OBJECT_ID('dbo.poll_votes') IS NOT NULL
BEGIN
    BEGIN TRAN;

    INSERT INTO dbo.poll_responses (poll_id, resident_id, created_at)
    SELECT v.poll_id, v.resident_id, v.created_at
    FROM dbo.poll_votes v
    WHERE NOT EXISTS (SELECT 1 FROM dbo.poll_responses r
                      WHERE r.poll_id = v.poll_id AND r.resident_id = v.resident_id);

    INSERT INTO dbo.poll_answers (response_id, question_id, option_id)
    SELECT r.id, o.question_id, v.option_id
    FROM dbo.poll_votes v
    JOIN dbo.poll_responses r ON r.poll_id = v.poll_id AND r.resident_id = v.resident_id
    JOIN dbo.poll_options o ON o.id = v.option_id
    WHERE NOT EXISTS (SELECT 1 FROM dbo.poll_answers a WHERE a.response_id = r.id);

    DROP TABLE dbo.poll_votes;

    COMMIT;
END
GO

SELECT 'polls' AS tbl, COUNT(*) AS cnt FROM dbo.polls
UNION ALL SELECT 'poll_questions', COUNT(*) FROM dbo.poll_questions
UNION ALL SELECT 'poll_options', COUNT(*) FROM dbo.poll_options
UNION ALL SELECT 'poll_responses', COUNT(*) FROM dbo.poll_responses
UNION ALL SELECT 'poll_answers', COUNT(*) FROM dbo.poll_answers;
GO
