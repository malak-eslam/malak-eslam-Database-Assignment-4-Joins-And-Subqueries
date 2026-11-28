--Task 1
SELECT c.Code , c.Title , d.Name , c.CreditHours , c.Price 
FROM academic.Courses As c
INNER JOIN academic.Departments As d
ON c.DepartmentId = d.Id
WHERE c.IsActive <> 0
ORDER BY   c.Price DESC  , c.Code 
