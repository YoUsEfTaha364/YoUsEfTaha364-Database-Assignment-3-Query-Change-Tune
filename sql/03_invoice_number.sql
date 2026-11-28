CREATE SEQUENCE InvoiceSeqNumber
    AS INT
    START WITH 1
    INCREMENT BY 1;


    INSERT INTO finance.Invoices (
    InvoiceNumber,
    StudentID,
    TermId,
    CurrencyCode,
    TotalAmount,
    PaidAmount,
    CreatedAtUtc,
    Status
)
VALUES (
    'LAB-INV-' + CAST(YEAR(GETDATE()) AS VARCHAR(4)) + '-' + RIGHT('000000' + CAST(NEXT VALUE FOR InvoiceSeqNumber AS VARCHAR(6)), 6),
    1,
    1,
    'EGP',
    4500.00,                            
    0.00,                             
    SYSDATETIME(),
    1
);


BEGIN TRANSACTION;
    -- Developer takes the next number inside a transaction (e.g., returns 2)
    SELECT NEXT VALUE FOR InvoiceSeqNumber AS NumberTakenInTransaction;
ROLLBACK TRANSACTION;

-- Fetch the next number after the rollback (will return 3, skipping 2)
SELECT NEXT VALUE FOR InvoiceSeqNumber AS NextNumberAfterRollback;