-- Task 13 




IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'website')
    EXEC('CREATE SCHEMA website');
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'CourseCatalog' AND schema_id = SCHEMA_ID('website'))
BEGIN
    CREATE TABLE website.CourseCatalog (
        CourseId    INT           NOT NULL PRIMARY KEY,
        Code        VARCHAR(30)   NOT NULL,
        Title       NVARCHAR(200) NOT NULL,
        CreditHours DECIMAL(10,2) NOT NULL,
        IsVisible   BIT           NOT NULL
    );
END
GO


MERGE website.CourseCatalog AS target
USING academic.Courses AS source
    ON target.CourseId = source.Id
WHEN MATCHED AND (target.Code <> source.Code
               OR target.Title <> source.Title
               OR target.CreditHours <> source.CreditHours
               OR target.IsVisible <> source.IsActive)
    THEN UPDATE SET target.Code = source.Code,
                    target.Title = source.Title,
                    target.CreditHours = source.CreditHours,
                    target.IsVisible = source.IsActive
WHEN NOT MATCHED BY TARGET AND source.IsActive = 1
    THEN INSERT (CourseId, Code, Title, CreditHours, IsVisible)
         VALUES (source.Id, source.Code, source.Title, source.CreditHours, 1)
WHEN NOT MATCHED BY SOURCE
    THEN UPDATE SET target.IsVisible = 0
OUTPUT $action AS Action,
       INSERTED.CourseId AS CourseId,
       DELETED.Code AS OldCode, INSERTED.Code AS NewCode,
       DELETED.Title AS OldTitle, INSERTED.Title AS NewTitle,
       DELETED.IsVisible AS OldIsVisible, INSERTED.IsVisible AS NewIsVisible;
GO

-- Run 1: first sync. Expect only INSERTs.
SELECT CourseId, Code, Title, CreditHours, IsVisible
FROM website.CourseCatalog
ORDER BY Code;
GO

-- TEST: rename one course, deactivate another — in the REAL Courses table.
UPDATE academic.Courses
SET Title = N'Introduction to Programming (Updated)'
WHERE Code = 'CS-101';

UPDATE academic.Courses
SET IsActive = 0
WHERE Code = 'CS-201';
GO

-- Run 2: the same MERGE again. Expect exactly 2 UPDATEs —
-- one for the renamed course, one for the deactivated course.
MERGE website.CourseCatalog AS target
USING academic.Courses AS source
    ON target.CourseId = source.Id
WHEN MATCHED AND (target.Code <> source.Code
               OR target.Title <> source.Title
               OR target.CreditHours <> source.CreditHours
               OR target.IsVisible <> source.IsActive)
    THEN UPDATE SET target.Code = source.Code,
                    target.Title = source.Title,
                    target.CreditHours = source.CreditHours,
                    target.IsVisible = source.IsActive
WHEN NOT MATCHED BY TARGET AND source.IsActive = 1
    THEN INSERT (CourseId, Code, Title, CreditHours, IsVisible)
         VALUES (source.Id, source.Code, source.Title, source.CreditHours, 1)
WHEN NOT MATCHED BY SOURCE
    THEN UPDATE SET target.IsVisible = 0
OUTPUT $action AS Action,
       INSERTED.CourseId AS CourseId,
       DELETED.Code AS OldCode, INSERTED.Code AS NewCode,
       DELETED.Title AS OldTitle, INSERTED.Title AS NewTitle,
       DELETED.IsVisible AS OldIsVisible, INSERTED.IsVisible AS NewIsVisible;
GO

SELECT CourseId, Code, Title, CreditHours, IsVisible
FROM website.CourseCatalog
ORDER BY Code;
GO

-- Run 3: the same MERGE a third time. Expect NOTHING — no OUTPUT rows
-- at all. The catalog is already in line, so the sync is a no-op.
-- (If run 3 shows changes, the sync is not stable — that is a bug.)
MERGE website.CourseCatalog AS target
USING academic.Courses AS source
    ON target.CourseId = source.Id
WHEN MATCHED AND (target.Code <> source.Code
               OR target.Title <> source.Title
               OR target.CreditHours <> source.CreditHours
               OR target.IsVisible <> source.IsActive)
    THEN UPDATE SET target.Code = source.Code,
                    target.Title = source.Title,
                    target.CreditHours = source.CreditHours,
                    target.IsVisible = source.IsActive
WHEN NOT MATCHED BY TARGET AND source.IsActive = 1
    THEN INSERT (CourseId, Code, Title, CreditHours, IsVisible)
         VALUES (source.Id, source.Code, source.Title, source.CreditHours, 1)
WHEN NOT MATCHED BY SOURCE
    THEN UPDATE SET target.IsVisible = 0
OUTPUT $action AS Action,
       INSERTED.CourseId AS CourseId,
       DELETED.Code AS OldCode, INSERTED.Code AS NewCode,
       DELETED.Title AS OldTitle, INSERTED.Title AS NewTitle,
       DELETED.IsVisible AS OldIsVisible, INSERTED.IsVisible AS NewIsVisible;
GO

SELECT CourseId, Code, Title, CreditHours, IsVisible
FROM website.CourseCatalog
ORDER BY Code;
GO

