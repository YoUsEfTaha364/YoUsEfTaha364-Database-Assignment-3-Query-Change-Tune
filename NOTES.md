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

