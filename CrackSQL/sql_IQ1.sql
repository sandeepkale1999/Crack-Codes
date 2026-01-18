-- genaral questions and syntax

-- 1 HEIGHEST SALARY 
SELECT MAX(salary) FROM employee 

-- 2 Departmentwise heighest salary 
SELECT MAX(salary) FROM employee 
GROUP BY dept

-- 3 Emoloyees having salaries more thatn average salary
SELECT * FROM employee 
WHERE salary > (SELECT AVG(salary) FROM employee)


-- 4 Second Heighest Salary 
SELECT * 
FROM (
	SELECT *, 
	DENSE_RANK() OVER(ORDER BY SALARY DESC) drnk 
	FROM employee 
	)
WHERE 
	drnk = 2 

-- 5 departmentwise employee count 
SELECT dept, COUNT('emp_id') as emp_count 
FROM employee 
GROUP BY dept 

-- 6 departmentwise Second heighest salary 
SELECT * 
FROM(
	SELECT *, 
	DENSE_RANK() OVER(PARTITION BY dept ORDER BY salary DESC) drnk 
	FROM employee 
	) T 
WHERE 
	T.drnk == 2 

--======================================================================= 

-- 7 enlist duplicate records entire row is duplicated no primary key 
SELECT emp_id, name, dept, salary, COUNT(*) AS freq
FROM employee 
WHERE freq > 1 
-- using ROW NUMBER 
SELECT * 
FROM (
	SELECT *, 
	ROW_NUMBER() OVER(PARTITION BY emp_id, name, dept, salary ORDER BY emp_id) rn 
	FROM employee
	) T 
WHERE T.rn > 1 

-- delete duplicate records entire row duplicated not primary key 
WITH cte AS (
	SELECT *, 
	ROW_NUMBER() OVER(PARTITION BY emp_id, name, dept, salary ORDER BY emp_id) rn 
	FROM employee
)
DELETE cte WHERE rn > 1

--=======================================================================

-- 8 enlist duplicate records primary key is present 
SELECT * FROM (
	SELECT *, 
	ROW_NUMBER() OVER(PARTITION BY name, dept, salary ORDER BY emp_id ) AS RN 
	FROM employee ) 
WHERE RN > 1

-- delete duplicate records primary key is present 
WITH cte AS (
	SELECT *, 
	ROW_NUMBER() OVER(PARTITION by name, dept, salary ORDER BY emp_id) as RN 
	FROM employee
)
DELETE FROM employee WHERE emp_id IN (SELECT emp_id FROM cte WHERE rn > 1 )

--=======================================================================
-- COUNTRY WITH SECOND HEIGHEST CUSTOMER COUNT USING WINDOW FUNCTION 
WITH cte AS(
	SELECT country, COUNT(cutomer_id) as customer_count 
	FROM customers 
	GROUP BY country
)
SELECT country, customer_count 
FROM(
	SELECT *, 
	DENSE_RANK() OVER(ORDER BY salary DESC) AS drnk 
	FROM cte ) t 
WHERE 
	t.drnk == 2 
--=======================================================================

-- SELECT EMPLOYEE AND THEIR MANAGERS 
-- emp_id, emp_name, dept, manager_id, salary 
SELECT e.emp_name, m.emp_name 
FROM employee e
LEFT JOIN employee m
ON m.emp_id = e.manager_id 

--=======================================================================
-- CREATE VIEW  
CREATE VIEW empview AS
	SELECT * FROM employee 
	WHERE SALARY > 15000; 

-- CASE STATEMENT 
SELECT emp_id, name, salary,
	CASE 
		WHEN salary > 80000 THEN 'HEIGH',
		WHEN salary BETWEEN 50000 AND 80000 THEN 'MEDIUM', 
		ELSE 'LOW' 
	END 
FROM employee
--=======================================================================

-- CO RELATED SUBQUERY -- INNER QUERY DEPENDS ON OUTER QUERY 
-- FIND THE EMPLOYEES WHO'S SALARY IS GREATER THAN AVG SALARY FOR THEIR DEPARTMENT 
SELECT name, salary, dept 
FROM employee e1 
WHERE salary > ( 
			SELECT AVG(salary)
			FROM employee e2
			WHERE e1.dept = e2.dept)

		
-- NESTED SUBQUERY -- SUBQUERY INSIDE A SUBQUERY 
-- FIND THE EMPLOYEES EARNING MORE THAN THE LOWEST SALARY IN IT DEPARTMENT
SELECT name, salary 
FROM employee 
WHERE salary > (
	SELECT MIN(salary) FROM employee 
	WHERE dept = 'IT') 



-- NON CO RELATED SUB QUERY -- SUBQUERY DOESN'T ON OUTER QUERY 
-- FIND THE EMPLOYEES WITH ABOVE AVERAGE SALARY
SELECT NAME, SALARY 
FROM EMPLOYEE 
WHERE SALARY > ( 
		SELECT AVG(SALARY) FROM EMPLOYEES;
		);

--=======================================================================
-- CROSS JOIN/CARTESIAN JOIN 
SELECT CAR_NAME, COLOR
FROM CAR_MODEL 
CROSS JOIN COLOR_SCHEME  	

--=======================================================================

-- STORED PROCEDURE 
CREATE PROCEDURE view_employees 
AS 
BEGIN 
	SELECT * FROM employees  
END; 
EXEC view_employees; 

-- WITH INPUT PARAMETERS 
CREATE PROCEDURE view_emp_by_dept 
@dept INT
AS 
BEGIN 
	SELECT * FROM employee 
	WHERE dept = @dept
END;
EXEC view_emp_by_dept @dept = 112


-- WITH INPUT AND OUTPUT PARAMETERS 
CREATE PROCEDURE view_emp_count_by_dept
@dept INT
@emp_count INT OUTPUT 
AS
BEGIN 
	SELECT @emp_count = COUNT(*)
	FROM employee 
	WHERE dept = @dept
END 
DECLARE @emp_count_output
EXEC view_emp_count_by_dept @dept = 112, @emp_count = @emp_count_output; 
PRINT @emp_count_output;

--=======================================================================

-- CREATE CLUSTERED INDEX 
CREATE CLUSTERED INDEX idx_emp_id
ON employees(emp_id)

-- CREATE NON CLUSTERED INDEX 
CREATE NON CLUSTERED INDEX idx_emp_id
ON employees(emp_id)

--=======================================================================