
-- 5.1

select 
 Code As CourseCode,
 Title As CourseTitle,
 CreditHours
from academic.Courses
order by CreditHours Desc,Title ASC

-- 5.2

SELECT TOP 5 *
FROM [identity].StudentProfiles
ORDER BY NEWID();

-- 5.3

SELECT *
FROM [identity].Users
WHERE Email <> TRIM(
    CHAR(9) + CHAR(10) + CHAR(13) + CHAR(32) FROM Email
);

-- 5.4

SELECT *
FROM [identity].Users
WHERE Email <> LOWER(Email);

-- 5.5
SELECT *
FROM [identity].Users
WHERE
    Email NOT LIKE '%@%'
    OR Email NOT LIKE '_%@%'
    OR Email NOT LIKE '%@%.%';

    -- 5.6

SELECT DISTINCT
    SUBSTRING(
        Email,
        CHARINDEX('@', Email) + 1,
        CHARINDEX('.', Email, CHARINDEX('@', Email) + 1)
            - CHARINDEX('@', Email) - 1
    ) AS EmailProvider
FROM [identity].Users
WHERE Email LIKE '%@%.%'
ORDER BY EmailProvider;

--5.7
SELECT *
FROM [identity].Users
ORDER BY
    CASE
        WHEN LastLoginAtUtc IS NULL THEN 1
        ELSE 0
    END,
    LastLoginAtUtc DESC;

    -- 5.8

    select * from finance.Payments

    where CreatedAtUtc >= '2026-10-1' and CreatedAtUtc < '2026-11-1'

    -- 5.9


    SELECT
    *,
    CreatedAtUtc AT TIME ZONE 'UTC'
                 AT TIME ZONE 'Egypt Standard Time' AS CairoTime
FROM finance.Payments
WHERE
    CAST(
        CreatedAtUtc AT TIME ZONE 'UTC'
                     AT TIME ZONE 'Egypt Standard Time'
        AS TIME
    ) >= '00:00:00'
    AND
    CAST(
        CreatedAtUtc AT TIME ZONE 'UTC'
                     AT TIME ZONE 'Egypt Standard Time'
        AS TIME
    ) < '05:00:00';

    -- 5.10

    select 
    DATENAME(WEEKDAY, SessionDate) AS SessionDay
    
    from attendance.AttendanceSessions

    where DATENAME(WEEKDAY, SessionDate) = 'Friday'

    -- 5.11

    -- 5.11
SELECT
    Id, FirstName, LastName, PhoneNumber,
    CASE
        WHEN PhoneNumber LIKE '010%' THEN 'Vodafone'
        WHEN PhoneNumber LIKE '011%' THEN 'Etisalat'
        WHEN PhoneNumber LIKE '012%' THEN 'Orange'
        WHEN PhoneNumber LIKE '015%' THEN 'WE'
    END AS Carrier
FROM [identity].Users
WHERE LEN(PhoneNumber) = 11
  AND (
      PhoneNumber LIKE '010%'
      OR PhoneNumber LIKE '011%'
      OR PhoneNumber LIKE '012%'
      OR PhoneNumber LIKE '015%'
  )
ORDER BY PhoneNumber;








-- 5.12
SELECT
    Id, FirstName, LastName,
    LEFT(PhoneNumber, 3)
        + REPLICATE('*', LEN(PhoneNumber) - 5)
        + RIGHT(PhoneNumber, 2) AS MaskedPhoneNumber
FROM [identity].Users
WHERE PhoneNumber IS NOT NULL
ORDER BY LastName, FirstName;


-- 5.13
SELECT
    Id,
    InvoiceNumber,
    CAST(
        RIGHT(InvoiceNumber, CHARINDEX('-', REVERSE(InvoiceNumber)) - 1)
        AS INT
    ) AS RunningNumber
FROM finance.Invoices
ORDER BY RunningNumber;

-- 5.14
SELECT
    Id,
    Title,
    CASE
        WHEN EstimatedMinutes IS NULL THEN 'Not set'
        ELSE CAST(EstimatedMinutes / 60 AS VARCHAR(10)) + ' h '
           + CAST(EstimatedMinutes % 60 AS VARCHAR(10)) + ' min'
    END AS LessonLength
FROM content.Lessons
ORDER BY Id;

-- 5.15

SELECT Id, Title, Body, PublishedAtUtc
FROM communication.Announcements
WHERE Title LIKE '%[%]%'
   OR Body LIKE '%[%]%';
GO

-- 5.16

SELECT TOP (5) WITH TIES
    Id, InvoiceNumber, TotalAmount, PaidAmount
FROM finance.Invoices
ORDER BY TotalAmount DESC;
GO

-- 5.17

SELECT TOP (10) PERCENT
    Id, InvoiceId, Amount, PaidAtUtc
FROM finance.Payments
ORDER BY Amount DESC;
GO

-- 5.18

SELECT Id, CourseId, TermId, SectionCode, Capacity, Location
FROM delivery.Sections
WHERE Location <> N'Hall A'
   OR Location IS NULL
ORDER BY Id;
GO


--5.19

SELECT
    InvoiceNumber,
    TotalAmount,
    PaidAmount,
    TotalAmount - PaidAmount AS Remaining,
    CASE
        WHEN PaidAmount = 0 THEN 'Not paid'
        ELSE 'Partially paid'
    END AS PaymentState,
    CASE
        WHEN DueAtUtc < SYSUTCDATETIME() THEN 'Yes'
        ELSE 'No'
    END AS IsOverdue,
    CAST(PaidAmount * 100.0 / NULLIF(TotalAmount, 0) AS DECIMAL(5, 1)) AS PercentagePaid
FROM finance.Invoices
WHERE PaidAmount < TotalAmount
ORDER BY Remaining DESC;
GO

-- 5.20

SELECT Id, Email, FirstName, LastName, CreatedAtUtc
FROM [identity].Users
ORDER BY CreatedAtUtc DESC
OFFSET 40 ROWS FETCH NEXT 20 ROWS ONLY;
GO



-- 5.21


DECLARE @LastSeenId BIGINT = 2; -- the last Id the screen already showed

SELECT TOP (50)
    Id, OccurredAtUtc, ActorUserId, ActionCode, EntitySchema, EntityName, EntityKey
FROM operations.AuditLogs
WHERE Id > @LastSeenId
ORDER BY Id;
GO

-- 5.22

SELECT TOP (10)
    Id, InvoiceId, Amount, PaidAtUtc
FROM finance.Payments
ORDER BY PaidAtUtc DESC, Id DESC;
GO


-- 5.23

SELECT TOP (10)
    UPPER(TRIM(Title)) AS Title,
    MAX(LEN(TRIM(Title))) AS TitleLength,
    CASE
        WHEN MAX(EstimatedMinutes) IS NULL THEN 'Not set'
        WHEN MAX(EstimatedMinutes) <= 15 THEN 'Quick'
        WHEN MAX(EstimatedMinutes) <= 45 THEN 'Standard'
        ELSE 'Long'
    END AS LengthCategory
FROM content.Lessons
WHERE IsPublished = 1
  AND LEN(TRIM(Title)) > 40
GROUP BY UPPER(TRIM(Title))
ORDER BY TitleLength DESC;
GO

--5.24

SELECT TOP (12)
    FORMAT(DueAtUtc, 'yyyy-MM') AS DueMonth,
    CurrencyCode,
    CASE
        WHEN PaidAmount = 0 THEN 'Not paid'
        ELSE 'Partially paid'
    END AS PaymentState,
    COUNT(*) AS InvoiceCount,
    SUM(TotalAmount - PaidAmount) AS TotalRemaining
FROM finance.Invoices
WHERE DueAtUtc < SYSUTCDATETIME()
  AND PaidAmount < TotalAmount
GROUP BY
    FORMAT(DueAtUtc, 'yyyy-MM'),
    CurrencyCode,
    CASE
        WHEN PaidAmount = 0 THEN 'Not paid'
        ELSE 'Partially paid'
    END
ORDER BY DueMonth DESC, CurrencyCode, PaymentState;
GO



