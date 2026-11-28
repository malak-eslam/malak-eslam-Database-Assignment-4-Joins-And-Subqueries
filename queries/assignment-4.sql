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