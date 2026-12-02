-- Task 12


-- 12.1

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'CoursePassMarkHistory' AND schema_id = SCHEMA_ID('academic'))
BEGIN
    CREATE TABLE academic.CoursePassMarkHistory (
        Id              BIGINT        IDENTITY(1,1) NOT NULL PRIMARY KEY,
        CourseId        INT           NOT NULL REFERENCES academic.Courses (Id),
        CourseCode      VARCHAR(30)   NOT NULL,
        OldPassingScore DECIMAL(10,2) NOT NULL,
        NewPassingScore DECIMAL(10,2) NOT NULL,
        ChangedAtUtc    DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME(),
        ChangedByUserId BIGINT        NULL
    );
END
GO


UPDATE academic.Courses
SET PassingScore = 55
OUTPUT DELETED.Id, DELETED.Code, DELETED.PassingScore, INSERTED.PassingScore
    INTO academic.CoursePassMarkHistory (CourseId, CourseCode, OldPassingScore, NewPassingScore)
WHERE DepartmentId = (SELECT Id FROM academic.Departments WHERE Code = 'CS');

-- Show the history that was just recorded, and the courses as they are now.
SELECT Id, CourseId, CourseCode, OldPassingScore, NewPassingScore, ChangedAtUtc, ChangedByUserId
FROM academic.CoursePassMarkHistory
ORDER BY Id;

SELECT Id, Code, Title, PassingScore
FROM academic.Courses
WHERE DepartmentId = (SELECT Id FROM academic.Departments WHERE Code = 'CS');
GO



-- 12.2

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'AnnouncementArchive' AND schema_id = SCHEMA_ID('communication'))
BEGIN
    CREATE TABLE communication.AnnouncementArchive (
        Id              BIGINT         NOT NULL PRIMARY KEY,
        SectionId       BIGINT         NULL,
        Title           NVARCHAR(200)  NOT NULL,
        Body            NVARCHAR(MAX)  NOT NULL,
        PublishedAtUtc  DATETIME2      NULL,
        ExpiresAtUtc    DATETIME2      NULL,
        CreatedByUserId BIGINT         NULL,
        CreatedAtUtc    DATETIME2      NOT NULL,
        UpdatedAtUtc    DATETIME2      NOT NULL,
        Status          TINYINT        NOT NULL,
        ArchivedAtUtc   DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME()
    );
END
GO


DELETE FROM communication.Announcements
OUTPUT DELETED.Id, DELETED.SectionId, DELETED.Title, DELETED.Body,
       DELETED.PublishedAtUtc, DELETED.ExpiresAtUtc, DELETED.CreatedByUserId,
       DELETED.CreatedAtUtc, DELETED.UpdatedAtUtc, DELETED.Status
    INTO communication.AnnouncementArchive
        (Id, SectionId, Title, Body, PublishedAtUtc, ExpiresAtUtc,
         CreatedByUserId, CreatedAtUtc, UpdatedAtUtc, Status)
WHERE ExpiresAtUtc < DATEADD(MONTH, -6, SYSUTCDATETIME());

-- Show what was archived and what is left.
SELECT Id, Title, ExpiresAtUtc, ArchivedAtUtc
FROM communication.AnnouncementArchive
ORDER BY Id;

SELECT Id, Title, ExpiresAtUtc
FROM communication.Announcements
ORDER BY Id;
GO

