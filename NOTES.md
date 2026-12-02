# Assignment 3 — NOTES.md

LmsTrainingLab — Query, Change & Tune. Worked on the stand-in database built
from the ERD (`LmsTrainingLab_STANDIN.sql`), because the official database
file was not in the PDF, ERD, or repo. No JOIN anywhere in the answers.
In Task 5, also no subqueries.

## Task 1 — The Finance Meeting

**File:** `sql/01_finance_meeting.sql`

The Finance Manager gets a working list for this session only, in a temp
table `#Invoices`. The real `finance.Invoices` table is not changed.

- 1.1 — For each overdue, not-fully-paid invoice: who owes (StudentId +
  StudentNumber, fetched with a subquery, not a JOIN), TotalAmount,
  PaidAmount, Remaining (Total − Paid), and DaysLate (today − DueAtUtc).
- 1.2 — Priority: Urgent when more than 60 days late OR Remaining > 10,000;
  Medium when more than 30 days late; otherwise Low. Urgent is checked
  first because one invoice can meet more than one rule.
- 1.3 — Ordered Urgent first, then Medium, then Low, largest Remaining
  at the top of each group.

Expected on the stand-in: 3 rows — Urgent LAB-INV-2026-000002 (15,000 owed),
Medium LAB-INV-2026-000001 (7,000 owed), Low LAB-INV-2026-000004
(6,000 owed). LAB-INV-2026-000003 is fully paid and LAB-INV-2026-000005
has a total of 0, so neither is in the list.

## Task 2 — A New Department

File: sql/02_new_department.sql
2.1 — Department Data Science & Artificial Intelligence, code DSAI.
2.2 — Course Introduction to Data Analysis, code DSAI-101, 3 credit
  hours, pass mark 60.
2.3 — Summer 2027 term: classes 15 Jun–31 Aug 2027, registration
  1 May–10 Jun 2027. TermCode 2027-3, following the seeded pattern
  (Fall 2026 = 2026-1, Spring 2027 = 2027-2).
2.4 — Announcement to all students (SectionId NULL) that Summer 2027
  registration opens on 1 May, published 1 May 2027, expiring 10 Jun 2027.
2.5 — Role Teaching Assistant, code TA, following the seeded short-code
  pattern (ADMIN / STUDENT / INSTRUCTOR).
Every insert is guarded by IF NOT EXISTS on its code, so a second run
skips the insert instead of duplicating it. Expected Ids on the stand-in:
Department 4, Course 5, Term 3, Role 4. Task 4 copies sections into Term 3,
and Task 11 updates the DSAI courses and removes the TA role, so keep the
codes exactly as above.

## Task 3 — Invoice Numbers

File: sql/03_invoice_numbers.sql
Fill in your actual run results before submitting:

- Student used in 3.2: ___
- Invoice created in 3.2: ___ (amount 4,500 EGP, PaidAmount 0)
- Number taken then lost in 3.3: ___
- Sequence current_value after the rollback in 3.3: ___
- Invoices carrying the lost number (COUNT): ___ (expected 0)

## 3.1 — Why a SEQUENCE

Finance wants every new invoice to get a readable number like
LAB-INV-2026-000001, and the number must keep increasing even when
invoices are created from different applications. It must not depend on
any single table.
That rules out the two obvious alternatives:
IDENTITY belongs to one table. Only inserts into finance.Invoices
  could use it, and the number would be tied to that table's rows.
MAX(InvoiceNumber) + 1 races. Two applications reading the same MAX
  at the same time would both try to insert the same next number, and one
  of them would fail — or worse, both would succeed with a duplicate.
A SEQUENCE lives on its own, outside any table. Any application can call
NEXT VALUE FOR finance.InvoiceNumberSeq and SQL Server hands out each
number exactly once, atomically, so the numbers keep increasing no matter
where the invoice is created from. The readable part is only formatting:
'LAB-INV-2026-' + FORMAT(next value, '000000') — the sequence itself
supplies just the running number.
The sequence starts at 6 because the seeded invoices already use
000001 to 000005.

## 3.2 — The new invoice

One invoice for an existing student (STU-2026-001 in the file), 4,500 EGP,
due in 30 days (DATEADD(DAY, 30, SYSUTCDATETIME())), nothing paid yet
(PaidAmount 0), currency EGP, TermId 1, Status 1 like the seeded invoices.
It takes the next sequence value, so on a first run it becomes
LAB-INV-2026-000006.

## 3.3 — What a rollback does to a sequence number

A developer takes a number inside a transaction and then cancels it
(ROLLBACK TRANSACTION). The number is lost: the rollback undoes the
invoice, but it does not give the sequence number back.
That is by design, not a bug. Sequences are not transactional, so that
two transactions never block each other waiting for a number, and a number
is never handed out twice. The price is gaps: a cancelled transaction
leaves a hole in the numbering, and the next invoice gets the number after
the lost one.
On a first run: 3.3 takes 000007, rolls back, so 000007 never appears
in finance.Invoices (COUNT = 0) and the sequence current_value is
already 7. The next real invoice will get 000008. Gaps are normal and
must never be "fixed" by reusing a lost number — reusing it would break
the guarantee that each number is handed out exactly once.
Note: re-running the whole file creates a later number in 3.2, not
000006, because the sequence never goes backwards. That is the same gap
behaviour, not an error.

## Task 4 — Next Summer's Timetable

File: sql/04_next_summer_timetable.sql
Summer 2027 offers exactly the same sections as the most recent term, so
they are copied in a single INSERT INTO ... SELECT, not typed one by one.
Source term: Spring 2027 (TermId 2) — the most recent term before
  Summer 2027. This matters: Summer 2027 itself now has the latest
  StartDate (15 Jun 2027), so a plain TOP 1 ORDER BY StartDate DESC
  would pick Summer itself, which has no sections yet, and copy nothing.
  The query therefore excludes the Summer term (Id <> @SummerTermId)
  before taking the latest StartDate.
Target term: Summer 2027 (TermId 3, TermCode 2027-3), created in
  Task 2, found by its code rather than a hard-coded Id.
Copied as-is: CourseId, SectionCode, Capacity, Location, DeliveryMode,
  Status. Not copied: Id (IDENTITY) and RowVersion (auto-generated).
  CreatedAtUtc is set to now, because these are new sections.
The Fall 2026 section (CS-101-A, TermId 1) is not copied — only the
  most recent term's sections are.
A NOT EXISTS guard (same CourseId + SectionCode already in Summer
  2027) makes a second run insert 0 rows instead of duplicating sections.
Expected on the stand-in: 3 new rows in Summer 2027, Ids 5–7 —
CS-101-A (30, Hall A), CS-201-A (25, Hall B), MATH-101-A (40, no location).
The final SELECT in the file shows them.

## Task06

# expected

SELECT
  |
TOP (15)
  |
SORT (Remaining DESC)
  |
COMPUTE SCALAR
  |
NESTED LOOPS (INNER JOIN)
  |                 |
Invoices seek      StudentProfiles Seek

# differ from execution

 appaered index scan because it was search according to 2 columns

# explanation

1. **SELECT:** Returns the final result set to the user.
2. **Compute Scalar:** Calculates expressions such as Remaining and Urgency.
3. **Top:** Limits the output to the first 15 rows.
4. **Gather Streams:** Collects rows from multiple parallel threads into a single stream.
5. **Nested Loops:** Performs the INNER JOIN by finding matching rows in the second table for each row from the first table.
6. **Sort:** Sorts the rows by Remaining in descending order.
7. **Clustered Index Scan:** Reads and examines rows from the Invoices table using its clustered index.
8. **Clustered Index Seek:** Locates matching rows in StudentProfiles using its clustered index and the Id value.

## task07

# 7.1

 before it used index scan and read more trhan 4000
 it uses built in functions that implemented on all colums

 after logical pages read became 77

 i used interval and deleted functions

# 7.2

 before
  logical reads 1871,

  after

  logical reads 72, physical reads 0,

  because using built in functions

# 7.3

 before
 logical more than 5000

 after
 logical 200

 because using left function i used like

# 7.4

 before
 logical was 11000

 after
  logical became 4

  the reason it was used id in incorrect form

# 7.5

  before
  logical more than 3

  after
  logical 0

  because column uses varchar
  and search by Nvarchar

# 7.6

before
logical more than 4000
after
logical

it is case insinsitivr
no need for upper function

# 7.7

before
more than 5000

after
189

# 7.8

DECLARE @LastName NVARCHAR(100) = N'Hassan';

SELECT Id, FirstName, Email
FROM [identity].Users
WHERE LastName = ISNULL(@LastName, LastName);

and

DECLARE @LastName NVARCHAR(100) = N'Hassan';

SELECT Id, FirstName, Email
FROM identity.Users
WHERE LastName = ISNULL(@LastName, LastName)
OPTION (RECOMPILE);

# task8

 i used the example of task 6
 it contained a sort that uses spill to disc

- spill to disc mean : a memory created for specific number of rows
   when it needs more than it created memory and use HD make it slow

 because it compute remaining and used in order by
 this made the problem because it uses a computed value

 i solved by add RemainingAmount column

# task9

  with no index ->hash match used

  read rows
  compute hash -> stored in hash table

- stream aggregate is the ncheaper way it sort and if a value repaeated it ignored

### DISTINCT on an Already Unique Column

I executed:

```sql
SELECT DISTINCT Id
FROM finance.Invoices;
```

The `Id` column is the Primary Key, so every value is guaranteed to be unique.

SQL Server recognizes that duplicate values cannot exist in this column. Therefore, it does not need a Hash Match (Aggregate) or Stream Aggregate operator to remove duplicates.

The execution plan can simply read the values from the clustered index and return them. The DISTINCT operation is effectively optimized away.

## task10

The choice between numeric IDs and GUIDs depends on the system's requirements, especially storage, performance, and distributed data generation.

# Numeric IDs (INT / BIGINT)

**Advantages:**

- Smaller storage requirements (INT = 4 bytes, BIGINT = 8 bytes).
- Smaller indexes, which can improve index performance and reduce storage costs.
- Sequential values generated using IDENTITY can reduce page splits in clustered indexes.
- Easier to read, debug, and work with.

**Disadvantages:**

- IDs are not guaranteed to be globally unique across independent databases.
- Generating IDs independently in distributed systems is more difficult.
- Sequential IDs can expose information about record counts and creation order.

# GUIDs (UNIQUEIDENTIFIER)

**Advantages:**

- Practically globally unique.
- Can be generated independently by different services or databases.
- Can be generated before inserting a record into the database.
- Useful in distributed systems and when merging data from multiple sources.

**Disadvantages:**

- Requires 16 bytes of storage.
- Produces larger indexes and increases storage requirements.
- Random GUIDs generated with NEWID() can cause page splits and index fragmentation when used as clustered keys.
- Harder to read and debug.

# When Should We Use Each?

- **INT:** For small or medium-sized tables where the expected number of records fits within its range.
- **BIGINT:** For large tables that may require more numeric IDs than INT can support.
- **GUID:** For distributed systems, microservices, or applications that need to generate unique IDs independently before communicating with the database.

## Task 11


# 11.1 — DSAI pass mark to 65
One UPDATE, courses found by department code 'DSAI' rather than a

hard-coded Id, so it works on the official database too. Expected on
the stand-in: DSAI-101, 60 → 65.

# 11.2 — Letter grades
UPDATE delivery.Enrollments SET FinalGrade = CASE ... — 90+ A, 80+ B,

70+ C, 60+ D, below that F. "Finished" means EnrollmentStatusId 2

(Completed) with a FinalScore; enrollments still in progress or with
no score are left alone (FinalGrade stays NULL). Expected on the

stand-in: score 85 → B, score 55 → F.

# 11.3 — Remove the TA role
DELETE FROM [identity].Roles WHERE Code = 'TA'. A check runs first:

if any user is still assigned the role, the DELETE fails on the

foreign key, and those UserRoles rows must be removed first. Expected

on the stand-in: 0 users assigned, TA (Id 4) gone, 3 roles remain.
This undoes exactly what Task 2.5 created.

# 11.4 — Payment staging table
finance.PaymentStaging mirrors finance.Payments without the

IDENTITY key and without RowVersion — a landing area, not the real

table — and with no foreign keys, so a bad file does not fail the

load on a missing invoice. 3 payments are loaded (invoices found by
number, methods Cash/Card/Bank Transfer), then the table is emptied
with TRUNCATE TABLE, not DELETE: DELETE removes rows one by one

and logs every row, while TRUNCATE deallocates the pages, logs almost
nothing, and resets the IDENTITY counter. TRUNCATE is only allowed
because no foreign key points at the staging table. Expected: 3 rows

after the load, 0 after the TRUNCATE.




## Task 12 

# 12.1 — Pass-mark history in the same statement

The history table academic.CoursePassMarkHistory is built first:
course, old mark, new mark, when (ChangedAtUtc, defaulting to

SYSUTCDATETIME()), and by whom (ChangedByUserId — NULL in a
script, which has no logged-in user; in the application the caller's
UserId is passed). Then one UPDATE changes every CS course's pass

mark to 55 and records the history in the same statement with
OUTPUT ... INTO: DELETED holds the old row, INSERTED holds the
new row. One statement matters: the change and its history can neve


# 12.2
The archive table communication.AnnouncementArchive is built first.
It keeps the ORIGINAL Id (no IDENTITY) so an archived announcement

can still be traced back, plus ArchivedAtUtc (defaults to now).
Then one statement does both jobs: DELETE ... OUTPUT DELETED.* INTO

the archive. A row ends up either in Announcements or in the archive,
never both and never neither. The filter is
ExpiresAtUtc < DATEADD(MONTH, -6, SYSUTCDATETIME()); 



## Task 13 
File: sql/13_website_sync.sql
The website's catalog is website.CourseCatalog, in its own website
schema because it belongs to the website, not the LMS. CourseId is

the key back to academic.Courses; IsVisible is the "hidden"
switch — a course that is no longer active is hidden (IsVisible = 0)
but never deleted from this table.

The sync itself is a single MERGE statement, with three cases:
New active course (in Courses, not in the catalog) → INSERT.
  A new inactive course is not inserted: it must not appear.

Course already in the catalog, but code, title or credits changed,
  or its active flag changed → UPDATE, including IsVisible = 0 when
  the course was deactivated.
Catalog row whose course no longer exists in Courses → hide it
  (IsVisible = 0), never delete it.
  
OUTPUT $action shows what each run changed, row by row. The
comparison is safe from NULLs: Code, Title, CreditHours and the
active flags are all NOT NULL, so <> behaves as expected.
Test, as the task asks:
Run 1: 5 INSERTs (CS-101, CS-201, MATH-101, ENG-101, DSAI-101),
  all IsVisible = 1.
Test setup: CS-101 is renamed to 'Introduction to Programming
  (Updated)' and CS-201 is deactivated (IsActive = 0) in the real
  Courses table.
Run 2: exactly 2 UPDATEs — the rename and the deactivation.
Run 3: nothing — no OUTPUT rows at all. The catalog is already
  in line, so the sync is a no-op. If run 3 showed changes, the sync
  would not be stable, and that would be a bug.
Warning: the test changes real course data — CS-101 stays renamed and
CS-201 stays inactive afterwards. That is what the task asks to test.
A commented revert block at the end of the file puts both courses back
(run it, then run the MERGE once more to sync the catalog back).