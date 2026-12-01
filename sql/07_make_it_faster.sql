CREATE INDEX IX_Users_Email ON [identity].Users (Email) INCLUDE (FirstName, LastName);
CREATE INDEX IX_Users_LastName ON [identity].Users (LastName) INCLUDE (FirstName, Email);
CREATE INDEX IX_Users_CreatedAtUtc ON [identity].Users (CreatedAtUtc) INCLUDE (Email);
CREATE INDEX IX_Payments_PaidAtUtc ON finance.Payments (PaidAtUtc) INCLUDE (InvoiceId, Amount);
CREATE INDEX IX_Invoices_Number ON finance.Invoices (InvoiceNumber)


--task 7.1
set statistics io on;
set statistics time on;
SELECT Id, Email
FROM [identity].Users
WHERE CreatedAtUtc >= '2026-03-01'
  AND CreatedAtUtc <  '2026-04-01';
set statistics io off;
set statistics time off;


--task 7.2
set statistics io on;
set statistics time on;
SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE PaidAtUtc >= DATEADD(DAY, -30, SYSUTCDATETIME());
 
set statistics io off;
set statistics time off;


--task 7.3

set statistics io on;
set statistics time on;
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LastName like N'Abd%';

set statistics io off;
set statistics time off;

--task 7.4

set statistics io on;
set statistics time on;

SELECT *
FROM operations.AuditLogs
WHERE Id = 50000;

set statistics io off;
set statistics time off;

--task 7.5


set statistics io on;
set statistics time on;


SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber
 = 'LAB-INV-2026-000001';

 set statistics io off;
set statistics time off;

--task 7.6


--before

-- set statistics io on;
--set statistics time on;

--DECLARE @Email NVARCHAR(320) = N'...';
--SELECT Id, FirstName, LastName
--FROM [identity].Users
--WHERE UPPER(Email) = UPPER(@Email);

-- set statistics io off;
--set statistics time off;

 set statistics io on;
set statistics time on;

DECLARE @Email NVARCHAR(320) = N'...';
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE Email = @Email;

 set statistics io off;
set statistics time off;

-- checked colation found case insisitive

SELECT DATABASEPROPERTYEX(DB_NAME(), 'Collation') AS DatabaseCollation;
--task 7.7
 set statistics io on;
set statistics time on;

--DECLARE @LastName NVARCHAR(100) = N'Hassan';

--SELECT Id, FirstName, Email
--FROM [identity].Users
--WHERE (@LastName IS NULL OR LastName = @LastName)
--OPTION (RECOMPILE);


--task 7.8
 set statistics io off;
set statistics time off;

 set statistics io on;
set statistics time on;

DECLARE @LastName NVARCHAR(100) = N'Hassan';

SELECT Id, FirstName, Email
FROM [identity].Users
WHERE LastName = ISNULL(@LastName, LastName);

 set statistics io off;
set statistics time off;
