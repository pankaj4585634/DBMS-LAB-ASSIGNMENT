-- =====================================================
-- LAB 4: DML OPERATIONS
-- Author: [Your Name]
-- Date: 2026-03-30
-- =====================================================

-- Q1: Update salary by 15% for employees with >10 years experience
UPDATE EMP 
SET sal = sal * 1.15 
WHERE MONTHS_BETWEEN(SYSDATE, hiredate) / 12 > 10;

SELECT 'Updated salaries for ' || COUNT(*) || ' employees' as result
FROM EMP WHERE MONTHS_BETWEEN(SYSDATE, hiredate) / 12 > 10;

-- Q2: Delete employees with 30+ years of service
-- (Commented out to preserve data - uncomment to execute)
-- DELETE FROM EMP 
-- WHERE MONTHS_BETWEEN(SYSDATE, hiredate) / 12 >= 30;

-- Q3: Manager with maximum employees
SELECT e.ename as manager_name, COUNT(*) as total_employees
FROM EMP e
JOIN EMP m ON e.empno = m.mgr
GROUP BY e.empno, e.ename
HAVING COUNT(*) = (
    SELECT MAX(COUNT(*))
    FROM EMP
    WHERE mgr IS NOT NULL
    GROUP BY mgr
);

COMMIT;