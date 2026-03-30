-- =====================================================
-- LAB 4: PACKAGES
-- Author: [Your Name]
-- Date: 2026-03-30
-- Description: Package Specification and Body
-- =====================================================

SET SERVEROUTPUT ON;

-- =====================================================
-- PACKAGE SPECIFICATION
-- =====================================================
CREATE OR REPLACE PACKAGE emp_mgmt_pkg AS
    -- Global constant
    g_version CONSTANT VARCHAR2(10) := '1.0';
    g_min_salary CONSTANT NUMBER := 800;
    
    -- Procedure: Display employee details
    PROCEDURE show_employee(p_empno IN NUMBER);
    
    -- Procedure: Insert new employee
    PROCEDURE add_employee(
        p_empno IN NUMBER,
        p_ename IN VARCHAR2,
        p_job IN VARCHAR2,
        p_mgr IN NUMBER,
        p_sal IN NUMBER,
        p_deptno IN NUMBER,
        p_result OUT VARCHAR2
    );
    
    -- Function: Get department name
    FUNCTION get_department_name(p_deptno IN NUMBER) RETURN VARCHAR2;
    
    -- Function: Calculate total salary of department
    FUNCTION get_dept_total_salary(p_deptno IN NUMBER) RETURN NUMBER;
    
    -- Procedure: Give raise to employee
    PROCEDURE give_raise(
        p_empno IN NUMBER,
        p_percent IN NUMBER,
        p_new_sal OUT NUMBER
    );
    
    -- Function: Get employee count in department
    FUNCTION get_emp_count(p_deptno IN NUMBER) RETURN NUMBER;
    
END emp_mgmt_pkg;
/

-- =====================================================
-- PACKAGE BODY
-- =====================================================
CREATE OR REPLACE PACKAGE BODY emp_mgmt_pkg AS

    -- Private function (not exposed in specification)
    FUNCTION validate_dept(p_deptno IN NUMBER) RETURN BOOLEAN IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM DEPT WHERE deptno = p_deptno;
        RETURN (v_count > 0);
    END validate_dept;

    -- Private function to check if employee exists
    FUNCTION emp_exists(p_empno IN NUMBER) RETURN BOOLEAN IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM EMP WHERE empno = p_empno;
        RETURN (v_count > 0);
    END emp_exists;

    -- Procedure: Show employee details
    PROCEDURE show_employee(p_empno IN NUMBER) IS
        rec EMP%ROWTYPE;
        v_dname DEPT.dname%TYPE;
    BEGIN
        SELECT * INTO rec FROM EMP WHERE empno = p_empno;
        SELECT dname INTO v_dname FROM DEPT WHERE deptno = rec.deptno;
        
        DBMS_OUTPUT.PUT_LINE('==========================');
        DBMS_OUTPUT.PUT_LINE('EMPLOYEE DETAILS');
        DBMS_OUTPUT.PUT_LINE('==========================');
        DBMS_OUTPUT.PUT_LINE('Employee #:  ' || rec.empno);
        DBMS_OUTPUT.PUT_LINE('Name:        ' || rec.ename);
        DBMS_OUTPUT.PUT_LINE('Job:         ' || rec.job);
        DBMS_OUTPUT.PUT_LINE('Manager:     ' || NVL(TO_CHAR(rec.mgr), 'None'));
        DBMS_OUTPUT.PUT_LINE('Hire Date:   ' || TO_CHAR(rec.hiredate, 'DD-MON-YYYY'));
        DBMS_OUTPUT.PUT_LINE('Salary:      $' || rec.sal);
        DBMS_OUTPUT.PUT_LINE('Commission:  $' || NVL(rec.comm, 0));
        DBMS_OUTPUT.PUT_LINE('Department:  ' || rec.deptno || ' (' || v_dname || ')');
        DBMS_OUTPUT.PUT_LINE('==========================');
        
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('ERROR: Employee ' || p_empno || ' not found!');
    END show_employee;

    -- Procedure: Add new employee
    PROCEDURE add_employee(
        p_empno IN NUMBER,
        p_ename IN VARCHAR2,
        p_job IN VARCHAR2,
        p_mgr IN NUMBER,
        p_sal IN NUMBER,
        p_deptno IN NUMBER,
        p_result OUT VARCHAR2
    ) IS
    BEGIN
        -- Validate department
        IF NOT validate_dept(p_deptno) THEN
            p_result := 'ERROR: Invalid department ' || p_deptno;
            RETURN;
        END IF;
        
        -- Validate minimum salary
        IF p_sal < g_min_salary THEN
            p_result := 'ERROR: Salary below minimum $' || g_min_salary;
            RETURN;
        END IF;
        
        -- Insert employee
        INSERT INTO EMP (empno, ename, job, mgr, hiredate, sal, deptno)
        VALUES (p_empno, p_ename, p_job, p_mgr, SYSDATE, p_sal, p_deptno);
        
        p_result := 'SUCCESS: Employee ' || p_ename || ' added with ID ' || p_empno;
        COMMIT;
        
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            p_result := 'ERROR: Employee number ' || p_empno || ' already exists!';
            ROLLBACK;
        WHEN OTHERS THEN
            p_result := 'ERROR: ' || SQLERRM;
            ROLLBACK;
    END add_employee;

    -- Function: Get department name
    FUNCTION get_department_name(p_deptno IN NUMBER) RETURN VARCHAR2 IS
        v_dname DEPT.dname%TYPE;
    BEGIN
        SELECT dname INTO v_dname FROM DEPT WHERE deptno = p_deptno;
        RETURN v_dname;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN 'Unknown Department';
    END get_department_name;

    -- Function: Get total salary of department
    FUNCTION get_dept_total_salary(p_deptno IN NUMBER) RETURN NUMBER IS
        v_total NUMBER;
    BEGIN
        SELECT NVL(SUM(sal), 0) INTO v_total 
        FROM EMP 
        WHERE deptno = p_deptno;
        RETURN v_total;
    END get_dept_total_salary;

    -- Function: Get employee count in department
    FUNCTION get_emp_count(p_deptno IN NUMBER) RETURN NUMBER IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM EMP WHERE deptno = p_deptno;
        RETURN v_count;
    END get_emp_count;

    -- Procedure: Give raise to employee
    PROCEDURE give_raise(
        p_empno IN NUMBER,
        p_percent IN NUMBER,
        p_new_sal OUT NUMBER
    ) IS
        v_current NUMBER;
    BEGIN
        IF NOT emp_exists(p_empno) THEN
            RAISE_APPLICATION_ERROR(-20001, 'Employee does not exist!');
        END IF;
        
        SELECT sal INTO v_current FROM EMP WHERE empno = p_empno;
        
        p_new_sal := ROUND(v_current * (1 + p_percent/100), 2);
        
        UPDATE EMP SET sal = p_new_sal WHERE empno = p_empno;
        COMMIT;
        
        DBMS_OUTPUT.PUT_LINE('Raise Applied:');
        DBMS_OUTPUT.PUT_LINE('  Percentage: ' || p_percent || '%');
        DBMS_OUTPUT.PUT_LINE('  Old Salary: $' || v_current);
        DBMS_OUTPUT.PUT_LINE('  New Salary: $' || p_new_sal);
        DBMS_OUTPUT.PUT_LINE('  Increase:   $' || (p_new_sal - v_current));
        
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('ERROR in give_raise: ' || SQLERRM);
            p_new_sal := 0;
    END give_raise;

END emp_mgmt_pkg;
/

-- =====================================================
-- TESTING THE PACKAGE
-- =====================================================
DECLARE
    v_result VARCHAR2(100);
    v_new_sal NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('========== PACKAGE TESTS ==========');
    DBMS_OUTPUT.PUT_LINE('Package Version: ' || emp_mgmt_pkg.g_version);
    DBMS_OUTPUT.PUT_LINE('Minimum Salary: $' || emp_mgmt_pkg.g_min_salary);
    DBMS_OUTPUT.PUT_LINE('');
    
    -- Test 1: show_employee
    DBMS_OUTPUT.PUT_LINE('--- Test 1: show_employee ---');
    emp_mgmt_pkg.show_employee(7369);
    
    -- Test 2: get_department_name
    DBMS_OUTPUT.PUT_LINE('--- Test 2: get_department_name ---');
    DBMS_OUTPUT.PUT_LINE('Department 10: ' || emp_mgmt_pkg.get_department_name(10));
    DBMS_OUTPUT.PUT_LINE('Department 20: ' || emp_mgmt_pkg.get_department_name(20));
    
    -- Test 3: get_dept_total_salary
    DBMS_OUTPUT.PUT_LINE('--- Test 3: get_dept_total_salary ---');
    DBMS_OUTPUT.PUT_LINE('Total salary in Dept 20: $' || 
                        emp_mgmt_pkg.get_dept_total_salary(20));
    
    -- Test 4: get_emp_count
    DBMS_OUTPUT.PUT_LINE('--- Test 4: get_emp_count ---');
    DBMS_OUTPUT.PUT_LINE('Employees in Dept 30: ' || 
                        emp_mgmt_pkg.get_emp_count(30));
    
    -- Test 5: give_raise
    DBMS_OUTPUT.PUT_LINE('--- Test 5: give_raise ---');
    emp_mgmt_pkg.give_raise(7369, 10, v_new_sal);
    
    -- Test 6: add_employee (success case)
    DBMS_OUTPUT.PUT_LINE('--- Test 6: add_employee (success) ---');
    emp_mgmt_pkg.add_employee(9001, 'PKG_TEST', 'CLERK', 7698, 1500, 30, v_result);
    DBMS_OUTPUT.PUT_LINE(v_result);
    
    -- Test 7: add_employee (error case - duplicate)
    DBMS_OUTPUT.PUT_LINE('--- Test 7: add_employee (duplicate) ---');
    emp_mgmt_pkg.add_employee(9001, 'DUPLICATE', 'CLERK', 7698, 1500, 30, v_result);
    DBMS_OUTPUT.PUT_LINE(v_result);
    
    -- Test 8: add_employee (error case - invalid dept)
    DBMS_OUTPUT.PUT_LINE('--- Test 8: add_employee (invalid dept) ---');
    emp_mgmt_pkg.add_employee(9002, 'INVALID', 'CLERK', 7698, 1500, 99, v_result);
    DBMS_OUTPUT.PUT_LINE(v_result);
    
    -- Cleanup
    DELETE FROM EMP WHERE empno IN (9001, 9002);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('--- Cleanup completed ---');
    
    DBMS_OUTPUT.PUT_LINE('========== ALL PACKAGE TESTS COMPLETED ==========');
END;
/