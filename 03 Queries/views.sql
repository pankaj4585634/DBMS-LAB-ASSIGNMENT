-- =====================================================
-- LAB 4: VIEWS
-- Author: [Your Name]
-- Date: 2026-03-30
-- =====================================================

-- Drop if exists
DROP VIEW emp_manager_view;
DROP VIEW dept_summary_view;

-- Q4: Create VIEW for employee and manager names
CREATE OR REPLACE VIEW emp_manager_view AS
SELECT 
    e.empno,
    e.ename as employee_name,
    e.job,
    NVL(m.ename, 'NO MANAGER') as manager_name,
    d.dname as department
FROM EMP e
LEFT JOIN EMP m ON e.mgr = m.empno
JOIN DEPT d ON e.deptno = d.deptno;

-- Query the view
SELECT * FROM emp_manager_view;

-- Bonus: Department summary view
CREATE OR REPLACE VIEW dept_summary_view AS
SELECT 
    d.deptno,
    d.dname,
    d.loc,
    COUNT(e.empno) as employee_count,
    NVL(SUM(e.sal), 0) as total_salary,
    NVL(AVG(e.sal), 0) as avg_salary
FROM DEPT d
LEFT JOIN EMP e ON d.deptno = e.deptno
GROUP BY d.deptno, d.dname, d.loc;

SELECT * FROM dept_summary_view;