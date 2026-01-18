======================================================================
-- SCD TYPE 0
-- Don't change old records  
Target table = DIM_EMPLOYEE
Staging table = STG_EMPLOYEE

MERGE INTO DIM_EMPLOYEE T
USING STG_EMPLOYEE S 
ON T.emp_id = S.emp_id 
WHEN NOT MATCHED THEN 
	INSERT(emp_id, name, dept, salary) 
	VALUES(S.emp_id, S.name, S.dept, S.salary) 
	
- ======================================================================
-- SCD TYPE 1 
-- Update existing records, Overwrite
MERGE INTO DIM_EMPLOYEE AS T 
USING STG_EMPLOYEE AS S 
ON T.emp_id = S.emp_id 

WHEN MATCHED AND(
	T.name <> S.name 
	OR T.dept <> S.dept 
	OR T.salary <> S.salary 
	) 
THEN
UPDATE SET 
	T.name = S.name, 
	T.dept = S.dept, 
	T.salary = S.salary 
WHEN NOT MATCHED THEN
	INSERT(emp_id, name, dept, salary) 
	VALUES(S.emp_id, S.name, S.dept, S.salary);

- ======================================================================
-- SCD TYPE 2 
-- add new record, retain old record as well 
MERGE INTO DIM_EMPLOYEE T 
USING STG_EMPLOYEE S 
ON T.emp_id = S.emp_id AND T.IS_CURRENT = 'Y' 

WHEN MATCHED AND (
	T.dept <> S.dept 
	OR T.salary <> S.salary 
	OR T.name <> S.name 
	)
THEN 
	-- Expire the old records 
UPDATE SET
	T.end_date = CURRENT_DATE - 1, 
	T.is_current = 'N'
WHEN NOT MATCHED -- BY TARGET THEN optional clause by default it's target
-- insert new record (either first time or after update) 
	INSERT(emp_id, name, dept, salary, start_date, end_date, is_current) 
	VALUES(s.emp_id, s.name, s.dept, s.salary, CURRENT_DATE, '9999-12-31','Y') 
	
- ======================================================================
-- SCD TYPE 3 
-- Keep partial history
-- adds one extra column current and previous 
MERGE INTO DIM_EMPLOYEE AS t 
USING STG_EMPLOYEE AS s 
ON t.emp_id = s.emp_id 
WHEN MATCHED AND (
	t.salary_current <> s.salary 
	)
THEN 
UPDATE SET 
	t.salary_previous = t.salary_current, 
	t.salary_current = s.salary 
WHEN NOT MATCHED THEN 
	INSERT(emp_id, name, dept, salary_current, salary_previous)
	VALUES(s.emp_id, s.name, s.dept, s.salary, NULL)
	
- ======================================================================
