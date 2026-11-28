DECLARE @SummerTermId INT = (SELECT Id FROM delivery.AcademicTerms WHERE TermCode = '2027-3');


DECLARE @SourceTermId INT = (
    SELECT TOP 1 Id
    FROM delivery.AcademicTerms
    WHERE Id <> @SummerTermId
    ORDER BY StartDate DESC
);

INSERT INTO delivery.Sections (CourseId, TermId, SectionCode, Capacity, Location, CreatedAtUtc, DeliveryMode, Status)
SELECT
    CourseId,
    @SummerTermId,
    SectionCode,
    Capacity,
    Location,
    SYSUTCDATETIME(),
    DeliveryMode,
    Status
FROM delivery.Sections AS s
WHERE s.TermId = @SourceTermId
  AND NOT EXISTS (
      SELECT 1
      FROM delivery.Sections AS d
      WHERE d.TermId = @SummerTermId
        AND d.CourseId = s.CourseId
        AND d.SectionCode = s.SectionCode
  );
GO