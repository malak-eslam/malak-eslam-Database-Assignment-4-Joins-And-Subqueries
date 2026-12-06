--Task 1
SELECT c.Code , c.Title , d.Name , c.CreditHours , c.Price 
FROM academic.Courses As c
INNER JOIN academic.Departments As d
ON c.DepartmentId = d.Id
WHERE c.IsActive <> 0
ORDER BY   c.Price DESC  , c.Code 

--Task 2
SELECT 
       d.Code As DeptCode , 
	   d.Name As Department ,
	   c.Code As CourseCode , 
	   COALESCE( c.Title , 'No Courses Available') As Course	
FROM academic.Departments As d
LEFT JOIN academic.Courses As c
ON d.Id = c.DepartmentId
ORDER BY Department  , Course

--Task 3
SELECT 
      s.StudentNumber As StudentNo ,
	  CONCAT( u.FirstName , ' ' , u.LastName ) As FullName ,
	  u.Email ,
	  COALESCE (u.PhoneNumber , 'Not Provided' )As Phone ,
	  s.AdmissionDate As Admitted ,
	  DATEDIFF (DAY , s.AdmissionDate , GETUTCDATE()) As 'Days Since Admission',
	  s.CurrentGpa As GPA

FROM [identity].[StudentProfiles] As s
Join [identity].[Users] As u
ON s.UserId = u.Id
ORDER BY  Admitted DESC ,StudentNo


-- Task 4
SELECT 
       c.Code,
	   c.Title As Course,
	   c.CreditHours As 'Credit Hours',
	   c.Price
FROM academic.Courses As c
LEFT JOIN content.CourseModules As m
ON c.Id = m.CourseId
WHERE c.IsActive <> 0 AND
      m.Id IS NULL
ORDER BY 'Credit Hours' DESC , Course


-- Task 5
SELECT 
      s.StudentNumber As StudentNo ,
	  i.InvoiceNumber As Invoice ,
	  i.TotalAmount As Total ,
	  i.PaidAmount As Paid,
	  i.TotalAmount - I.PaidAmount As Remaining ,
	  i.DueAtUtc As 'Due (UTC)',
	  DATEDIFF(Day , GETUTCDATE() , i.DueAtUtc ) As 'Days Until Due'
FROM finance.Invoices As i
JOIN [identity].[StudentProfiles] As s
ON i.StudentId = s.Id
WHERE i.PaidAmount < i.TotalAmount
ORDER BY Remaining  DESC , Invoice 


-- Task 6
SELECT 
      i.InvoiceNumber As Invoice ,
	  i.TotalAmount As 'Invoice Total' ,
	  COALESCE(p.Amount , 00.0 ) As Payment ,
	  p.PaidAtUtc As 'Paid At (UTC)' ,
	  CASE
	      WHEN p.Id IS NOT NULL THEN 'Payment Recorded'
		  ELSE 'No Qualifying Payment'
	  END As Status
FROM finance.Invoices As i
LEFT JOIN finance.Payments As p
ON i.Id = p.InvoiceId
AND p.Amount >= 500 
ORDER BY  Invoice , PaidAtUtc DESC


-- Task 7
SELECT
      c.Title As Course,
	  CONCAT(c.Code , '-' , s.SectionCode)As Section,
	  t.Name As Term,
	  s.Capacity As Seats,
	  DATEDIFF(DAY , t.StartDate , t.EndDate)As [Term Length (days)]
FROM delivery.Sections As s
JOIN academic.Courses As c
ON  s.CourseId = c.Id 
JOIN delivery.AcademicTerms As t
ON  t.Id = s.TermId 
WHERE c.IsActive <> 0
ORDER BY t.StartDate DESC , Section

-- Task 8
SELECT
      sp.StudentNumber As StudentNo ,
	  CONCAT(u.FirstName , ' ' , u.LastName) As FullName ,
	  s.SectionCode As Section ,
	  e.EnrolledAtUtc As [Enrolled At (UTC)] ,
	  e.FinalScore As 'Final Score' ,
	  CASE
		   WHEN e.FinalGrade IS NULL THEN 'Pending'
		   ELSE e.FinalGrade
	   END AS Grade
FROM delivery.Enrollments As e
JOIN [identity].[StudentProfiles] AS sp
ON e.StudentId = sp.Id
JOIN [identity].[Users] As u
ON sp.UserId = u.Id
JOIN delivery.Sections As s
ON e.SectionId = s.Id
ORDER BY e.FinalScore DESC , StudentNo
 

 -- Task 9
 SELECT
       c.Title AS Course ,
	   m.Title AS Module ,
	   l.Title AS Lesson ,
	   COALESCE(l.EstimatedMinutes , 0 ) AS Minutes ,
	   CASE
	       WHEN m.Title IS NULL THEN 'Module Missing' 
		   WHEN l.Title IS NULL THEN 'Lesson Missing'
		   WHEN l.IsPublished = 0 THEN 'Draft'
		   ELSE 'Ready'
	   END AS Status
 FROM academic.Courses AS c
 LEFT JOIN content.CourseModules AS m
 ON c.Id = m.CourseId
 LEFT JOIN content.Lessons AS l
 ON m.Id = l.ModuleId
 ORDER BY Course , m.SortOrder , l.SortOrder


 -- Task 10
 SELECT 
        I.EmployeeNumber AS EmployeeNo ,
		CONCAT(U.FirstName , ' ' , U.LastName) AS Instructor ,
		I.AcademicTitle AS Title ,
		C.Title AS Course ,
		S.SectionCode AS Section ,
		DATEDIFF(MONTH , I.HireDate , GETUTCDATE()) AS [Months of Service] ,
       CASE
		    WHEN SI.IsPrimary = 0 THEN 'Supporting Instructor' 
			ELSE 'Lead Instructor'
       END AS Responsibility

 FROM [identity].[InstructorProfiles] AS I
 JOIN [identity].[Users] AS U
 ON I.UserId = U.Id
 JOIN delivery.SectionInstructors AS SI
 ON I.Id = SI.InstructorId
 JOIN delivery.Sections AS S
 ON SI.SectionId = S.Id
 JOIN academic.Courses AS C
 ON S.CourseId = C.Id
 ORDER BY  I.HireDate , Instructor


 -- Task 11
 SELECT
       sp.StudentNumber AS StudentNo ,
	   CONCAT(u.FirstName , ' ' , u.LastName) AS Name ,
	   c.Code ,
	   c.Title AS Course ,
	   s.SectionCode AS Section ,
	   c.PassingScore AS [Pass Mark],
	   e.FinalScore AS Score  ,
	   e.FinalScore - c.PassingScore AS Difference ,
	   Case
	        WHEN e.FinalScore >= c.PassingScore THEN 'Passed' 
		    WHEN e.FinalScore < c.PassingScore THEN 'Failed' 
			ELSE 'Pending'
	   END AS Result

 FROM delivery.Enrollments AS e
 JOIN delivery.Sections AS s
 ON e.SectionId =  s.Id
 JOIN academic.Courses AS c
 ON s.CourseId = c.Id
 JOIN [identity].[StudentProfiles] AS sp
 ON e.StudentId = sp.Id
 JOIN [identity].[Users] AS u
 ON sp.UserId = u.Id
 ORDER BY Course , Score DESC


 -- Task 12
 SELECT
        C.Title AS Course ,
		S.SectionCode AS Section ,
		S.Capacity ,
	    COUNT(CASE WHEN ES.CountsTowardCapacity = 1 THEN E.Id END) AS [Seats Taken] ,
		S.Capacity - COUNT(CASE WHEN ES.CountsTowardCapacity = 1 THEN E.Id END) AS [Seats Left],
	    CAST(
              COUNT(CASE WHEN ES.CountsTowardCapacity = 1 THEN E.Id END) * 100.0
              / NULLIF(S.Capacity, 0)
              AS DECIMAL(10,2)
            ) AS [Occupancy %] FROM delivery.Sections AS S

 JOIN academic.Courses As C
    ON S.CourseId = C.Id

 LEFT JOIN delivery.Enrollments AS E
    ON S.Id = E.SectionId

 LEFT JOIN ref.EnrollmentStatuses AS ES
     ON E.EnrollmentStatusId = ES.Id

 WHERE C.IsActive = 1
 GROUP BY 
          C.Title, 
		  S.SectionCode, 
		  S.Capacity

 HAVING COUNT(CASE WHEN ES.CountsTowardCapacity = 1 THEN E.Id END) >= 20

 ORDER BY [Occupancy %] DESC , Course 


 -- Task 13
 SELECT 
        c.Code AS Code ,
		c.Title AS Course ,
		COUNT(CASE WHEN e.FinalScore IS NOT NULL THEN e.Id END ) AS Graded ,
		MAX(e.FinalScore) AS Highest ,
		MIN(e.FinalScore) AS Lowest  ,
		AVG(e.FinalScore) AS Average ,
		COUNT(CASE WHEN e.FinalScore >= c.PassingScore THEN e.FinalScore END) AS Passed ,
	    COUNT(CASE WHEN e.FinalScore < c.PassingScore THEN e.FinalScore END) AS Failed 

 FROM academic.Courses AS c
 JOIN delivery.Sections AS s
     ON c.Id = s.CourseId

 JOIN delivery.Enrollments AS e
     ON s.Id = e.SectionId
WHERE c.IsActive = 1
GROUP BY 
         c.Code ,
		 c.Title

HAVING 
      COUNT(CASE WHEN e.FinalScore IS NOT NULL THEN e.Id END ) >= 10
	  AND
	  AVG(e.FinalScore) >= 85
ORDER BY Average DESC , Code


-- Task 14
SELECT 
       YEAR(E.EnrolledAtUtc) AS Year ,
	   MONTH(E.EnrolledAtUtc) AS #Month ,
	   DATENAME(MONTH , E.EnrolledAtUtc) AS Month , 
	   COUNT(E.Id) AS Enrollments ,
	   COUNT(DISTINCT P.Id) AS Students,
	   COUNT(DISTINCT C.Id) AS Courses

FROM delivery.Enrollments AS E
JOIN delivery.Sections AS S
     ON E.SectionId = S.Id

JOIN academic.Courses AS C
     ON S.CourseId = C.Id

JOIN [identity].[StudentProfiles] AS P
    ON E.StudentId = P.Id

WHERE E.EnrolledAtUtc >= DATEFROMPARTS(YEAR(GETUTCDATE()), 1, 1)
  AND E.EnrolledAtUtc < DATEFROMPARTS(YEAR(GETUTCDATE()) + 1, 1, 1)

GROUP BY  YEAR(E.EnrolledAtUtc) ,
     	  MONTH(E.EnrolledAtUtc)  ,
		  DATENAME(MONTH , E.EnrolledAtUtc) 

HAVING COUNT(E.Id) >= 20 

ORDER BY Year , #Month 


-- Task 15
SELECT 
      Code ,
	  Title ,
	  Price 

FROM academic.Courses

WHERE Price > ( 
	            SELECT AVG(Price)
				FROM academic.Courses
	            WHERE IsActive = 1				 
			  )
	 AND IsActive = 1
	 
ORDER BY Price DESC , Code



-- Task 16
SELECT 
         Code,
		 Title AS Course ,
		 CreditHours ,
		 Price

FROM academic.Courses
WHERE CreditHours IN (
				        SELECT DISTINCT TOP (2)CreditHours 
				        FROM academic.Courses
						WHERE IsActive = 1
				        ORDER BY CreditHours DESC
				      ) 
  AND IsActive = 1
ORDER BY CreditHours DESC , Price DESC , Code 


-- Task 17
SELECT 
         Code,
		 Title AS Course ,
		 CreditHours ,
		 Price

FROM academic.Courses
WHERE IsActive = 1
     AND Price = (
				   SELECT MAX(Price) 
				   FROM academic.Courses
			       WHERE IsActive = 1
				   AND Price  < 
				                (
								   SELECT MAX(Price) 
				                   FROM academic.Courses
			                       WHERE IsActive = 1
								
								)
				  ) 
ORDER BY CreditHours DESC , Course 


-- Task 18
SELECT
       D.Name AS Department ,
	   C1.Code AS Code ,
	   C1.Title AS Course ,
	   C1.Price AS Price

FROM academic.Courses AS C1
JOIN academic.Departments AS D
ON C1.DepartmentId = D.Id 
WHERE C1.IsActive = 1
 AND NOT EXISTS(
                 SELECT 1
				 FROM academic.Courses AS C2
				 WHERE C2.IsActive = 1
				    AND C2.DepartmentId = C1.DepartmentId 
					AND C2.Price > C1.Price
				)

ORDER BY Department	, Course , Code
 
 
 -- Task 19 
 SELECT 
          D.Name AS Department,
          COUNT(*) AS 'Graded Courses',
          AVG(CourseAverages.CourseAverage) AS 'Department Average'
		 
 FROM (
    SELECT
        C.DepartmentId,
        AVG(E.FinalScore) AS CourseAverage
    FROM academic.Courses AS C
     JOIN delivery.Sections AS S
        ON S.CourseId = C.Id

     JOIN delivery.Enrollments AS E
        ON E.SectionId = S.Id

    WHERE E.FinalScore IS NOT NULL
    GROUP BY C.DepartmentId, C.Id
) AS CourseAverages

 JOIN academic.Departments AS D
    ON D.Id = CourseAverages.DepartmentId

GROUP BY D.Id, D.Name

ORDER BY 'Department Average' DESC, Department 


-- Task 20

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- Developer A
SELECT DISTINCT
              s.Id,
              s.StudentNumber
FROM [identity].[StudentProfiles] AS s
INNER JOIN delivery.Enrollments AS e
ON e.StudentId = s.Id
ORDER BY s.StudentNumber, s.Id;

-- Developer B
SELECT
 s.Id,
 s.StudentNumber
FROM [identity].[StudentProfiles] AS s
WHERE EXISTS
(
SELECT 1
FROM delivery.Enrollments AS e
WHERE e.StudentId = s.Id
)
ORDER BY s.StudentNumber, s.Id;


---------------
SELECT DISTINCT s.Id, s.StudentNumber
FROM [identity].[StudentProfiles] AS s
INNER JOIN delivery.Enrollments AS e
    ON e.StudentId = s.Id

EXCEPT

SELECT s.Id, s.StudentNumber
FROM [identity].[StudentProfiles] AS s
WHERE EXISTS
(
    SELECT 1
    FROM delivery.Enrollments AS e
    WHERE e.StudentId = s.Id
);

-------------------