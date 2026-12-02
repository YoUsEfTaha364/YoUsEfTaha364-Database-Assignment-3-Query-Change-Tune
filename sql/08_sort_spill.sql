
-- before
set statistics io on;
set statistics time on;

SELECT TOP (15)
 i.InvoiceNumber,
 sp.StudentNumber,
 i.TotalAmount - i.PaidAmount AS Remaining,
CASE WHEN i.DueAtUtc < DATEADD(DAY, -60, SYSUTCDATETIME()) THEN 'Urgent' ELSE 'Normal' END 
AS Urgency
FROM finance.Invoices AS i
INNER JOIN [identity].StudentProfiles AS sp ON sp.Id = i.StudentId
WHERE i.PaidAmount < i.TotalAmount
AND i.DueAtUtc < SYSUTCDATETIME()
ORDER BY Remaining DESC;

set statistics io off;
set statistics time off;

-- add the column

ALTER TABLE finance.Invoices
ADD RemainingAmount AS (TotalAmount - PaidAmount) PERSISTED;

-- after

set statistics io on;
set statistics time on;

SELECT TOP (15)
 i.InvoiceNumber,
 sp.StudentNumber,
 i.TotalAmount - i.PaidAmount AS Remaining,
CASE WHEN i.DueAtUtc < DATEADD(DAY, -60, SYSUTCDATETIME()) THEN 'Urgent' ELSE 'Normal' END 
AS Urgency
FROM finance.Invoices AS i
INNER JOIN [identity].StudentProfiles AS sp ON sp.Id = i.StudentId
WHERE i.RemainingAmount > 0
AND i.DueAtUtc < SYSUTCDATETIME()
ORDER BY RemainingAmount DESC;

set statistics io off;
set statistics time off;

-- drop

ALTER TABLE finance.Invoices
drop column RemainingAmount 