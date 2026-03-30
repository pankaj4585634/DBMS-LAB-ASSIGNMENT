-- =====================================================
-- LAB 4: FUNCTIONS
-- Author: [Your Name]
-- Date: 2026-03-30
-- Description: PL/SQL functions with parameters
-- =====================================================

SET SERVEROUTPUT ON;

-- =====================================================
-- Function 1: Calculate Annual Salary
-- =====================================================
CREATE OR REPLACE FUNCTION calc_annual_salary(p_empno IN NUMBER)
RETURN NUMBER IS
    v_monthly_sal EMP.sal%TYPE;
    v_annual NUMBER;
BEGIN
    SELECT NVL(sal, 0) INTO v_monthly_sal
    FROM EMP WHERE empno = p_empno;
    
    v_annual := v_monthly_sal * 12;
    RETURN v_annual;
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
    WHEN OTHERS THEN
        RETURN -1;
END;
/

-- =====================================================
-- Function 2: Calculate Bonus (Simple Arithmetic)
-- =====================================================
CREATE OR REPLACE FUNCTION calc_bonus(
    p_sal IN NUMBER, 
    p_bonus_percent IN NUMBER DEFAULT 10
) RETURN NUMBER IS
BEGIN
    IF p_sal IS NULL OR p_sal <= 0 THEN
        RETURN 0;
    END IF;
    RETURN ROUND(p_sal * (p_bonus_percent / 100), 2);
END;
/

-- =====================================================
-- Function 3: Get Employee Experience in Years
-- =====================================================
CREATE OR REPLACE FUNCTION get_experience_years(p_empno IN NUMBER)
RETURN NUMBER IS
    v_hiredate EMP.hiredate%TYPE;
    v_years NUMBER;
BEGIN
    SELECT hiredate INTO v_hiredate 
    FROM EMP WHERE empno = p_empno;
    
    v_years := TRUNC(MONTHS_BETWEEN(SYSDATE, v_hiredate) / 12);
    RETURN v_years;
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN -1;
END;
/

-- =====================================================
-- Function 4: Check if Employee Exists (Boolean)
-- =====================================================
CREATE OR REPLACE FUNCTION emp_exists(p_empno IN NUMBER)
RETURN BOOLEAN IS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM EMP WHERE empno = p_empno;
    RETURN (v_count > 0);
END;
/

-- =====================================================
-- Function 5: Get Employee Full Details as String
-- =====================================================
CREATE OR REPLACE FUNCTION get_emp_info(p_empno IN NUMBER)
RETURN VARCHAR2 IS
    v_info VARCHAR2(200);
BEGIN
    SELECT ename || ' works as ' || job || ' in ' || d.dname
    INTO v_info
    FROM EMP e
    JOIN DEPT d ON e.deptno = d.deptno
    WHERE e.empno = p_empno;
    
    RETURN v_info;
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'Employee not found';
END;
/

-- =====================================================
-- Test All Functions
-- =====================================================
DECLARE
    v_test_emp NUMBER := 7369;
    v_exists BOOLEAN;
BEGIN
    DBMS_OUTPUT.PUT_LINE('========== FUNCTION TESTS ==========');
    
    -- Test 1: Annual Salary
    DBMS_OUTPUT.PUT_LINE('1. Annual Salary for emp ' || v_test_emp || ': $' || 
                        calc_annual_salary(v_test_emp));
    
    -- Test 2: Bonus calculation
    DBMS_OUTPUT.PUT_LINE('2. Bonus (10%) on $3000: $' || calc_bonus(3000));
    DBMS_OUTPUT.PUT_LINE('   Bonus (15%) on $3000: $' || calc_bonus(3000, 15));
    DBMS_OUTPUT.PUT_LINE('   Bonus (default) on $5000: $' || calc_bonus(5000));
    
    -- Test 3: Experience
    DBMS_OUTPUT.PUT_LINE('3. Experience for emp ' || v_test_emp || ': ' || 
                        get_experience_years(v_test_emp) || ' years');
    
    -- Test 4: Exists check
    v_exists := emp_exists(v_test_emp);
    IF v_exists THEN
        DBMS_OUTPUT.PUT_LINE('4. Employee ' || v_test_emp || ' exists: YES');
    ELSE
        DBMS_OUTPUT.PUT_LINE('4. Employee ' || v_test_emp || ' exists: NO');
    END IF;
    
    -- Test non-existent employee
    IF NOT emp_exists(9999) THEN
        DBMS_OUTPUT.PUT_LINE('   Employee 9999 exists: NO (Correct!)');
    END IF;
    
    -- Test 5: Employee info
    DBMS_OUTPUT.PUT_LINE('5. Info: ' || get_emp_info(7788));
    
    DBMS_OUTPUT.PUT_LINE('========== ALL TESTS COMPLETED ==========');
END;
/

-- =====================================================
-- SQL Queries using functions
-- =====================================================
SELECT 'Using functions in SQL queries:' as title FROM DUAL;

SELECT 
    empno,
    ename,
    sal,
    calc_annual_salary(empno) as annual_sal,
    calc_bonus(sal, 10) as bonus_10pct,
    get_experience_years(empno) as years_of_service,
    get_emp_info(empno) as employee_info
FROM EMP
WHERE ROWNUM <= 5;