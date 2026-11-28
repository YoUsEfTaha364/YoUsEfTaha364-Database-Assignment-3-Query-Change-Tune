CREATE TABLE #Invoices (
    StudentId     BIGINT        NOT NULL,
    StudentNumber VARCHAR(30)   NULL,
    InvoiceNumber VARCHAR(30)   NOT NULL,
    TotalAmount   DECIMAL(10,2) NOT NULL,
    PaidAmount    DECIMAL(10,2) NOT NULL,
    Remaining     DECIMAL(10,2) NOT NULL,
    DaysLate      INT           NOT NULL,
    DueAtUtc      DATETIME2     NOT NULL
);
GO


INSERT INTO #Invoices (StudentId, StudentNumber, InvoiceNumber, TotalAmount, PaidAmount, Remaining, DaysLate, DueAtUtc)
SELECT
    i.StudentId,
    (SELECT sp.StudentNumber FROM [identity].StudentProfiles sp WHERE sp.Id = i.StudentId) AS StudentNumber,
    i.InvoiceNumber,
    i.TotalAmount,
    i.PaidAmount,
    i.TotalAmount - i.PaidAmount AS Remaining,
    DATEDIFF(DAY, i.DueAtUtc, SYSUTCDATETIME()) AS DaysLate,
    i.DueAtUtc
FROM finance.Invoices i
WHERE i.DueAtUtc < SYSUTCDATETIME()
  AND i.PaidAmount < i.TotalAmount;
GO


SELECT
    StudentId,
    StudentNumber,
    InvoiceNumber,
    TotalAmount,
    PaidAmount,
    Remaining,
    DaysLate,
    CASE
        WHEN DaysLate > 60 OR Remaining > 10000 THEN 'Urgent'
        WHEN DaysLate > 30 THEN 'Medium'
        ELSE 'Low'
    END AS Priority
FROM #Invoices
ORDER BY
    CASE
        WHEN DaysLate > 60 OR Remaining > 10000 THEN 1
        WHEN DaysLate > 30 THEN 2
        ELSE 3
    END,
    Remaining DESC;
GO