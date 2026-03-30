-- =====================================================
-- LAB 4: SUBQUERIES
-- Author: [Your Name]
-- Date: 2026-03-30
-- =====================================================

-- Q1: Employees earning more than their managers
SELECT e.ename, e.sal as emp_salary, m.sal as mgr_salary
FROM EMP e
JOIN EMP m ON e.mgr = m.empno
WHERE e.sal > m.sal;

-- Q2: Employees with highest salary in their department
SELECT ename, deptno, sal
FROM EMP
WHERE (deptno, sal) IN (
    SELECT deptno, MAX(sal)
    FROM EMP
    GROUP BY deptno
);

-- Q3: Employees at same location (same department location)
SELECT DISTINCT e1.ename as employee1, e2.ename as employee2, d.loc
FROM EMP