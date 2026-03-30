-- =====================================================
-- LAB 4: EXCEPTION HANDLING
-- Author: [Your Name]
-- Date: 2026-03-30
-- Description: Predefined and User-defined exceptions
-- =====================================================

SET SERVEROUTPUT ON SIZE 100000;

-- =====================================================
-- Program 1: NO_DATA_FOUND Exception
-- =====================================================
DECLARE
    v_ename EMP.ename%TYPE;
    v_empno EMP.empno%TYPE := 9999; -- Non-existent employee
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== TEST 1: NO_DATA_FOUND ===');
    
    SELECT ename INTO v_ename 
    FROM EMP 
    WHERE empno = v_empno;
    
    DBMS_OUTPUT.PUT_LINE('Employee: ' || v_ename);
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('EXCEPTION CAUGHT: NO_DATA_FOUND');
        DBMS_OUTPUT.PUT_LINE('Employee ' || v_empno || ' does not exist!');
        DBMS_OUTPUT.PUT_LINE('SQLCODE: ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE('SQLERRM: ' || SQLERRM);
END;
/

-- =====================================================
-- Program 2: ZERO_DIVIDE Exception
-- =====================================================
DECLARE
    v_num1 NUMBER := 100;
    v_num2 NUMBER := 0;
    v_result NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== TEST 2: ZERO_DIVIDE ===');
    
    v_result := v_num1 / v_num2;
    DBMS_OUTPUT.PUT_LINE('Result: ' || v_result);
    
EXCEPTION
    WHEN ZERO_DIVIDE THEN
        DBMS_OUTPUT.PUT_LINE('EXCEPTION CAUGHT: ZERO_DIVIDE');
        DBMS_OUTPUT.PUT_LINE('Cannot divide by zero!');
        DBMS_OUTPUT.PUT_LINE('SQLCODE: ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE('SQLERRM: ' || SQLERRM);
END;
/

-- =====================================================
-- Program 3: User-defined Exception
-- =====================================================
DECLARE
    v_sal EMP.sal%TYPE;
    v_empno EMP.empno%TYPE := 7839; -- KING
    e_salary_too_high EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_salary_too_high, -20001);
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== TEST 3: User-defined Exception ===');
    
    SELECT sal INTO v_sal FROM EMP WHERE empno = v_empno;
    
    DBMS_OUTPUT.PUT_LINE('Current salary: ' || v_sal);
    
    IF v_sal > 10000 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Salary exceeds maximum limit of $10,000!');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Salary is within acceptable limit');
    END IF;
        
EXCEPTION
    WHEN e_salary_too_high THEN
        DBMS_OUTPUT.PUT_LINE('EXCEPTION CAUGHT: User-defined e_salary_too_high');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('EXCEPTION CAUGHT: OTHERS');
        DBMS_OUTPUT.PUT_LINE('SQLCODE: ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE('SQLERRM: ' || SQLERRM);
END;
/

-- =====================================================
-- Program 4: Complete Exception Handling Demo
-- =====================================================
DECLARE
    v_empno EMP.empno%TYPE := &Enter_Employee_Number;
    v_ename EMP.ename%TYPE;
    v_sal EMP.sal%TYPE;
    v_deptno EMP.deptno%TYPE;
    e_invalid_dept EXCEPTION;
    e_negative_salary EXCEPTION;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== TEST 4: Complete Exception Demo ===');
    DBMS_OUTPUT.PUT_LINE('Input Employee Number: ' || v_empno);
    
    -- Attempt to fetch employee
    SELECT ename, sal, deptno INTO v_ename, v_sal, v_deptno
    FROM EMP WHERE empno = v_empno;
    
    DBMS_OUTPUT.PUT_LINE('Found Employee: ' || v_ename);
    DBMS_OUTPUT.PUT_LINE('Salary: $' || v_sal);
    DBMS_OUTPUT.PUT_LINE('Department: ' || v_deptno);
    
    -- Check for negative salary
    IF v_sal < 0 THEN
        RAISE e_negative_salary;
    END IF;
    
    -- Check valid department
    IF v_deptno NOT IN (10, 20, 30, 40) THEN
        RAISE e_invalid_dept;
    END IF;
    
    -- Simulate zero divide if salary is 0
    IF v_sal = 0 THEN
        v_sal := 100 / 0;
    END IF;
    
    DBMS_OUTPUT.PUT_LINE('All validations passed successfully!');
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('❌ EXCEPTION: Employee not found in database!');
        
    WHEN ZERO_DIVIDE THEN
        DBMS_OUTPUT.PUT_LINE('❌ EXCEPTION: Division by zero attempted!');
        
    WHEN e_negative_salary THEN
        DBMS_OUTPUT.PUT_LINE('❌ EXCEPTION: Negative salary detected!');
        
    WHEN e_invalid_dept THEN
        DBMS_OUTPUT.PUT_LINE('❌ EXCEPTION: Invalid department number!');
        
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('❌ EXCEPTION: Unexpected error occurred!');
        DBMS_OUTPUT.PUT_LINE('SQLCODE: ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE('SQLERRM: ' || SQLERRM);
END;
/