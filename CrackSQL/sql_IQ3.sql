-- date 11-14-25
-=====================================================================
-- Find employees having salary greater than dept average salary 
-- solution 1 
SELECT e.* 
FROM employee 
JOIN (
	SELECT dept, AVG(salary) dept_avg_salary)
	FROM employee
	GROUP BY dept
	) t 
ON e.dept = t.dept 
HAVING e.salary > t.dept_avg_salary 
----------------------------------------------------------------------
-- solution 2 
SELECT e1.* 
FROM employee e1 
WHERE e1.salary > (
	SELECT AVG(salary) 
	FROM employee e2 
	WHERE e1.dept = e2.dept)
'''
for each row e1 the inner query computes the average salary of all employees in same department (e1.dept = e2.dept)--
'''
----------------------------------------------------------------------
-- Find employees having salary greater than overall average salary 
SELECT * 
FROM employee 
WHERE salary > (SELECT AVG(salary) FROM employee) 
----------------------------------------------------------------------
-- Find employees having salary greater than dept average salary with dept having at least 3 employees 
SELECT e.* 
FROM employee 
JOIN (
	SELECT dept, AVG(salary) dept_avg_salary 
	FROM employee 
	GROUP BY dept 
	HAVING COUNT(emp_id) > 3
	) t
ON e.dept = t.dept 
WHERE e.salary > t.dept_avg_salary 
	
-=====================================================================
-- deduplication --> row_number 
-- highest salary --> dense_rank 

-- Departmentwise second heighest salary 
SELECT emp_name, salary
FROM (
	SELECT *, 
	DENSE_RANK() OVER(PARTITION BY dept ORDER BY salary DESC) drnk 
	FROM employee
	) t 
WHERE t.drnk = 2 

-=====================================================================

-- enlist duplicates 
WITH CTE AS (
	SELECT *, 
	ROW_NUMBER() OVER(PARTITION BY emp_id, name, dept, salary ORDER BY emp_id) rn 
	FROM employee
	) 
SELECT * FRM CTE 
WHERE rn > 1 

-=====================================================================

-- remove duplicates whole row is duplicated 
WITH CTE AS(
	SELECT *, 
	ROW_NUMBER() OVER(PARTITION BY emp_id, name, dept, salary ORDER BY emp_id) as rn 
	FROM employee
	) 
DELETE FROM CTE WHERE rn > 1 
----------------------------------------------------------------------
-- remove duplicates id's are unique 
WITH CTE AS (
	SELECT *, 
	ROW_NUMBER() OVER(PARTITION BY emp_id, name, dept, salary, ORDER BY emp_id) rn 
	FROM employee 
	) 
DELETE FROM employee 
WHERE emp_id NOT IN (SELECT emp_id FROM CTE WHERE rn > 1) 

-=====================================================================

-- employees and their managers 
SELECT e.emp_name, m.emp_name AS manager_name 
FROM employee e 
LEFT JOIN employee m 
ON m.emp_id = e.manager_id

-- number of employees under each manger 
SELECT manager_id, COUNT(*) as emp_count 
FROM employee 
GROUP BY manager_id

-- manager and their employees 
SELECT m.name as manager_name, e.name as emp_name 
FROM employee m 
LEFT JOIN employee e
ON e.manager_id = m.emp_id 

-- number of employees under each manger 
SELECT m.name as manager_name, COUNT(e.name) AS emp_count
FROM employee e 
LEFT JOIN employee m 
ON e.manager_id = m.emp_id 
GROUP BY e.name 

-- enlist manager ids and their name using self join
SELECT m.manager_id, e.name as manager_name 
FROM (
	SELECT DISTINCT manager_id
	FROM employee 
	WHERE manager_id NOT NULL 
	) m 
JOIN employee e 
ON m.manager_id = e.emp_id

-=====================================================================

-- list the departments where all employees have salary less than 30000 
-- logic MAX(salary) < 30000 
SELECT dept 
FROM employee 
GROUP BY dept 
HAVING MAX(salary) < 30000

-- list the departments where all employees have salary greter than 30000 
-- logic MIN(salary) > 30000 
SELECT dept 
FROM employee 
GROUP BY dept 
HAVING MAX(salary) > 30000

-=====================================================================

-- list the departments having only Male employees 
SELECT dept 
FROM employee 
WHERE gender = 'M' 
AND dept NOT IN (
	SELECT dept FROM employee
	WHERE gender <> 'M')
	
-=====================================================================
-- employee names in each department 
SELECT dept, STRING_AGG(name, ' ') emp_names 
FROM employee 
GROUP BY dept 

SELECT dept, GROUP_CONCAT(name) emp_names 
FROM employees 
GROUP BY dept 

-=====================================================================

--11/19/25

-- Retrieve second heighest salary of an employee 
SELECT MAX(salary) 
FROM employee 
WHERE salary < (SELECT MAX(salary) FROM employee) 

-==========================================================

-- get common records from two tables 
SELECT * 
FROM table1 
INTERSECT 
SELECT * 
FROM table2 

-==========================================================

-- retrive top 10 last 10 records from table 
SELECT * 
FROM employee 
ORDER BY emp_id DESC 
LIMIT 10 

-==========================================================

-- department with heighest employees 
SELECT dept, COUNT(dept_id) AS dept_count
FROM employees
GROUP BY dept_id 
ORDER BY COUNT(dept_id) DESC 
LIMIT 1 

-==========================================================

-- update salary of all employees by 10% 
UPDATE employees 
SET salary = salary * 1.1 

-==========================================================

-- fetch first and last record from a table 
(SELECT * FROM employee ORDER BY emp_id LIMIT 1) 
UNION ALL 
(SELECT * FROM employee ORDER BY emp_id DESC LIMIT 1) 

-==========================================================

-- how to update salaries of employees based on their dept 
UPDATE employees 
SET salary = CASE   
	WHEN dept_id = 101 THEN salary * 1.1 
	WHEN dept_id = 102 THEN salary * 1.05 
ELSE salary 
END

-==========================================================

-- find employees whose salary is greatet than their managers's 
SELECT e.emp_id, e.name 
FROM employee e 
JOIN employee m 
ON e.manager_id = m.emp_id 
WHERE e.salary > m.salary 

-==========================================================

-- employees who belong to depts with less than 3 employees 
SELECT * FROM employee 
WHERE dept_id IN (
	SELECT dept_id 
	FROM employees 
	GROUP BY dept_id 
	HAVING COUNT(*) < 3
	) 
	
-==========================================================

-- list all managers who have more than 5 subordinates 
SELECT * 
FROM employees 
WHERE emp_id IN ( 
	SELECT manager_id 
	FROM employees 
	GROUP BY manager_id 
	HAVING COUNT(*) > 5 
	); 
	
-==========================================================

-- average salary of top 5 heighest paid employees in each dept 
SELECT dept_id, AVG(salary) 
FROM (
	SELECT dept_id, salary, 
	DENSE_RANK() OVER(PARTITION BY dept_id, ORDER BY salary DESC) AS rnk 
	FROM employees) as t 
WHERE t.rnk <= 5 
GROUP BY dept_id;

-==========================================================


 
--1. second heighest salary 
SELECT MAX(salary) SecondHeighSalary 
FROM employees 
WHERE salary < (
	SELECT MAX(salary) 
	FROM employee 
	);

-=============================================================

--2 find duplicate records in table 
SELECT emp_id, name, dept, salary, COUNT(*) AS FREQ
FROM employees 
GROUP BY emp_id, name, dept, salary
HAVING COUNT(*) > 1 

-=============================================================

-- running total of salaries by dept 
SELECT emp_id, name, dept, salary, 
SUM(salary) OVER(PARTITION BY dept_id ORDER BY dept_id) running_total 
FROM employees;

-=============================================================

-- missing id's gaps in numbers 
SELECT id+1 AS missing_id 
FROM employees 
WHERE id+1 NOT IN (SELECT id FROM employees) 
ORDER BY missing_id 

SELECT id + 1 AS missing_id
FROM employees
WHERE (id + 1) NOT IN (SELECT id FROM employees)
ORDER BY missing_id;
 
-=============================================================

-- calculate the difference between current row and previous row's salary (lag function) 
SELECT name, salary 
	salary - LAG(salary) OVER(ORDER BY id) AS salary_diff 
FROM employees 

-=============================================================

-- employees who have same salary as their managers 
SELECT e.name, e.salary  
FROM employees e 
JOIN employees m 
ON e.manager_id = m.emp_id 
WHERE e.salary = m.salary 

-=============================================================

-- running total of sales per customer, ordered by sale date 
SELECT customer_id, sale_date, amount, 
SUM(amount) OVER(PARTITION BY customer_id ORDER BY sale_date) AS running_total 
FROM sales;

-=============================================================

-- concatenate employee names in each dept 
SELECT dept_id, STRING_AGG(name, ',') AS emp_names 
FROM employees 
GROUP BY dept_id 

SELECT dept_id, GROUP_CONCAT(name) AS emp_names 
FROM employees 
GROUP BY dept_id 

-=============================================================


