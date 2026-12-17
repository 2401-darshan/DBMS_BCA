--- CREATE Table
CREATE TABLE Employee (
    EID INT,
    EName VARCHAR(100),
    Gender VARCHAR(10),
    JoiningDate DATETIME,
    Salary DECIMAL(8,2),
    City VARCHAR(100)
);

--- INSERT Data
INSERT INTO Employee VALUES
(1, 'Nick', 'Male', '2013-01-01', 4000, 'London'),
(2, 'Julian', 'Female', '2014-10-01', 3000, 'New York'),
(3, 'Roy', 'Male', '2016-06-01', 3500, 'London'),
(4, 'Tom', 'Male', NULL, 4500, 'London'),
(5, 'Jerry', 'Male', '2013-02-01', 2800, 'Sydney'),
(6, 'Philip', 'Male', '2015-01-01', 7000, 'New York'),
(7, 'Sara', 'Female', '2017-08-01', 4800, 'Sydney'),
(8, 'Emily', 'Female', '2015-01-01', 5500, 'New York'),
(9, 'Michael', 'Male', NULL, 6500, 'London'),
(10, 'John', 'Male', '2015-01-01', 8800, 'London');

--- 1. Update the salary of an employee to 4500 whose EID is 1.
UPDATE Employee
SET Salary = 4500
WHERE EID = 1;

--- 2. Increase the salary of all employees working in the city of London by 7%.
UPDATE Employee
SET Salary = Salary * 1.07
WHERE City = 'London';

--- 3. Add a new column Department of type VARCHAR(50) to the Employee table.
ALTER TABLE Employee
ADD Department VARCHAR(50);

--- 4. Delete the employee record of the employee whose name is 'Tom'.
DELETE FROM Employee
WHERE EName = 'Tom';

--- 5. Modify the Salary column to support 10 digits, including 2 decimal places.
ALTER TABLE Employee
ALTER COLUMN Salary DECIMAL(10,2);

--- 6. Add new columns, Email VARCHAR(100) and PhoneNumber VARCHAR(15), to store employee emails and phone numbers.
ALTER TABLE Employee
ADD Email VARCHAR(100),
    PhoneNumber VARCHAR(15);

--- 7. Rename the Salary column to MonthlySalary.
EXEC sp_rename 'Employee.Salary', 'MonthlySalary', 'COLUMN';

--- 8. Remove the PhoneNumber column from the Employee table.
ALTER TABLE Employee
DROP COLUMN PhoneNumber;

--- 9. Rename the Employee table to EmpMaster.
EXEC sp_rename 'Employee', 'EmpMaster';

--- 10. Add a CHECK constraint named ck_MonthlySalary to the EmpMaster table to ensure that MonthlySalary is always greater than 0. Test the constraint by attempting to update an employee's salary to -100 and observe the resulting error.
ALTER TABLE EmpMaster
ADD CONSTRAINT ck_MonthlySalary CHECK (MonthlySalary > 0);

UPDATE EmpMaster
SET MonthlySalary = -100
WHERE EID = 1;

--- 11. Create a backup table named EmpMaster_Backup using the SELECT INTO statement to copy all records from the EmpMaster table. Then, remove all records from the EmpMaster_Backup table using the TRUNCATE command. Finally, verify that the EmpMaster table still contains its original data.
SELECT *
INTO EmpMaster_Backup
FROM EmpMaster;

TRUNCATE TABLE EmpMaster_Backup;

SELECT * FROM EmpMaster;

--- 12. Drop the EmpMaster table from the database.
DROP TABLE EmpMaster;