
  DECLARE @DeptId INT, @CourseId INT, @TermId INT, @RoleId SMALLINT;
  
  
  
  INSERT INTO academic.Departments (Code, Name, IsActive, CreatedAtUtc, IsDeleted)
    VALUES ('DSAI', N'Data Science & Artificial Intelligence', 1, SYSUTCDATETIME(), 0);
    SET @DeptId = SCOPE_IDENTITY();

     INSERT INTO academic.Courses (DepartmentId, Code, Title, Description, CreditHours, PassingScore, IsActive, CreatedAtUtc)
    VALUES (@DeptId, 'DSAI-101', N'Introduction to Data Analysis', N'Introduction to data analysis', 3, 60, 1, SYSUTCDATETIME());
    SET @CourseId = SCOPE_IDENTITY();

    INSERT INTO delivery.AcademicTerms (AcademicYear, TermCode, Name, StartDate, EndDate, RegistrationStartDate, RegistrationEndDate, Status)
    VALUES (2027, '2027-3', N'Summer 2027', '2027-06-15', '2027-08-31', '2027-05-01', '2027-06-10', 1);
    SET @TermId = SCOPE_IDENTITY();

    
    INSERT INTO communication.Announcements (SectionId, Title, Body, PublishedAtUtc, ExpiresAtUtc, CreatedByUserId, CreatedAtUtc, UpdatedAtUtc, Status)
    VALUES (NULL, N'Summer 2027 registration opens 1 May', N'Summer 2027 registration opens on 1 May 2027. Registration closes on 10 June 2027.', '2027-05-01', '2027-06-10', NULL, SYSUTCDATETIME(), SYSUTCDATETIME(), 1);


     INSERT INTO [identity].Roles (Code, Name, Description, IsSystem, IsDeleted)
    VALUES ('TA', N'Teaching Assistant', N'Assists instructors with teaching and grading', 0, 0);
    SET @RoleId = SCOPE_IDENTITY();


