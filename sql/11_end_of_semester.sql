-- Task 11 

-- 11.1

UPDATE academic.Courses
SET PassingScore = 65
WHERE DepartmentId = (SELECT Id FROM academic.Departments WHERE Code = 'DSAI');

SELECT Id, DepartmentId, Code, Title, PassingScore
FROM academic.Courses
WHERE DepartmentId = (SELECT Id FROM academic.Departments WHERE Code = 'DSAI');
GO


-- 11.2

UPDATE delivery.Enrollments
SET FinalGrade = CASE
    WHEN FinalScore >= 90 THEN 'A'
    WHEN FinalScore >= 80 THEN 'B'
    WHEN FinalScore >= 70 THEN 'C'
    WHEN FinalScore >= 60 THEN 'D'
    ELSE 'F'
END
WHERE EnrollmentStatusId = 2
  AND FinalScore IS NOT NULL;

SELECT Id, SectionId, StudentId, FinalScore, FinalGrade
FROM delivery.Enrollments
WHERE EnrollmentStatusId = 2
  AND FinalScore IS NOT NULL;
GO



-- 11.3

SELECT COUNT(*) AS UsersStillAssignedToTA
FROM [identity].UserRoles
WHERE RoleId = (SELECT Id FROM [identity].Roles WHERE Code = 'TA');

DELETE FROM [identity].Roles
WHERE Code = 'TA';

SELECT Id, Code, Name FROM [identity].Roles;
GO


-- 11.4

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'PaymentStaging' AND schema_id = SCHEMA_ID('finance'))
BEGIN
    CREATE TABLE finance.PaymentStaging (
        Id                BIGINT         IDENTITY(1,1) NOT NULL PRIMARY KEY,
        InvoiceId         BIGINT         NOT NULL,
        PaymentMethodId   TINYINT        NOT NULL,
        Amount            DECIMAL(10,2)  NOT NULL,
        CurrencyCode      CHAR(3)        NOT NULL,
        ExternalReference NVARCHAR(200)  NULL,
        PaidAtUtc         DATETIME2      NULL,
        CreatedByUserId   BIGINT         NULL,
        CreatedAtUtc      DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME(),
        Kind              TINYINT        NOT NULL,
        Status            TINYINT        NOT NULL
    );
END
GO

-- Load 3 payments. Invoices are found by number, not by hard-coded Id.
INSERT INTO finance.PaymentStaging
    (InvoiceId, PaymentMethodId, Amount, CurrencyCode, ExternalReference, PaidAtUtc, CreatedByUserId, Kind, Status)
VALUES
    ((SELECT Id FROM finance.Invoices WHERE InvoiceNumber = 'LAB-INV-2026-000001'), 1, 1000, 'EGP', N'STG-001', SYSUTCDATETIME(), NULL, 1, 1),
    ((SELECT Id FROM finance.Invoices WHERE InvoiceNumber = 'LAB-INV-2026-000002'), 2, 2500, 'EGP', N'STG-002', SYSUTCDATETIME(), NULL, 1, 1),
    ((SELECT Id FROM finance.Invoices WHERE InvoiceNumber = 'LAB-INV-2026-000004'), 3, 500, 'EGP', N'STG-003', SYSUTCDATETIME(), NULL, 1, 1);

SELECT COUNT(*) AS StagedPayments FROM finance.PaymentStaging;
GO


TRUNCATE TABLE finance.PaymentStaging;

SELECT COUNT(*) AS StagedPaymentsAfterTruncate FROM finance.PaymentStaging;
GO

-- Expected: 3 rows after the load, 0 rows after the TRUNCATE.

-- 11.5

DROP TABLE IF EXISTS finance.PaymentStaging;
GO

-- Verify it is gone:
SELECT COUNT(*) AS PaymentStagingStillExists
FROM sys.tables
WHERE name = 'PaymentStaging' AND schema_id = SCHEMA_ID('finance');
GO

